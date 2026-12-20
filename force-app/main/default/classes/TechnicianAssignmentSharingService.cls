public without sharing class TechnicianAssignmentSharingService {
    private static final String ROW_CAUSE = 'Technician_Assignment__c';
    private static final Set<String> CLOSED_STATUSES = new Set<String>{ 'Completed', 'Cancelled' };
    private class SharingSyncException extends Exception {}

    private class Grant {
        Id recordId;
        Id userId;
        String accessLevel;

        Grant(Id recordId, Id userId, String accessLevel) {
            this.recordId = recordId;
            this.userId = userId;
            this.accessLevel = accessLevel;
        }
    }

    public static void synchronize(Set<Id> technicianIds, Set<Id> previouslyMappedUserIds) {
        Set<Id> technicianIdSet = new Set<Id>();
        if (technicianIds != null) technicianIdSet.addAll(technicianIds);
        Set<Id> affectedUserIds = new Set<Id>();
        if (previouslyMappedUserIds != null) affectedUserIds.addAll(previouslyMappedUserIds);
        if (technicianIdSet.isEmpty() && affectedUserIds.isEmpty()) return;

        Map<Id, Technician__c> technicians = new Map<Id, Technician__c>();
        if (!technicianIdSet.isEmpty()) {
            technicians = new Map<Id, Technician__c>([
                SELECT Id, Salesforce_User__c, Active__c
                FROM Technician__c
                WHERE Id IN :technicianIdSet
                WITH SYSTEM_MODE
            ]);
        }
        for (Technician__c technician : technicians.values()) {
            if (technician.Salesforce_User__c != null) affectedUserIds.add(technician.Salesforce_User__c);
        }
        if (affectedUserIds.isEmpty()) return;

        for (Technician__c technician : [
            SELECT Id, Salesforce_User__c, Active__c
            FROM Technician__c
            WHERE Salesforce_User__c IN :affectedUserIds
            WITH SYSTEM_MODE
        ]) {
            technicians.put(technician.Id, technician);
            technicianIdSet.add(technician.Id);
        }
        for (Technician__c technician : technicians.values()) {
            if (technician.Salesforce_User__c != null) affectedUserIds.add(technician.Salesforce_User__c);
        }

        Set<Id> activeUserIds = new Set<Id>();
        for (User targetUser : [SELECT Id FROM User WHERE Id IN :affectedUserIds AND IsActive = true]) {
            activeUserIds.add(targetUser.Id);
        }

        Map<String, Map<String, Grant>> desiredByShareObject = new Map<String, Map<String, Grant>>();
        Map<Id, Id> activeUserByTechnician = new Map<Id, Id>();
        for (Technician__c technician : technicians.values()) {
            if (technician.Active__c == true && technician.Salesforce_User__c != null
                && activeUserIds.contains(technician.Salesforce_User__c)) {
                activeUserByTechnician.put(technician.Id, technician.Salesforce_User__c);
                addGrant(desiredByShareObject, 'Technician__Share', technician.Id,
                    technician.Salesforce_User__c, 'Read');
            }
        }

        Map<Id, Id> userByWorkOrder = new Map<Id, Id>();
        Map<Id, Set<Id>> usersByMachine = new Map<Id, Set<Id>>();
        Set<Id> workOrderIds = new Set<Id>();
        Set<Id> machineIds = new Set<Id>();
        if (!technicianIdSet.isEmpty() && !activeUserByTechnician.isEmpty()) {
            for (Work_Order__c workOrder : [
                SELECT Id, Technician__c, Machine__c, Maintenance_Request__c,
                       Machine__r.Production_Line__c,
                       Maintenance_Request__r.Machine__c,
                       Maintenance_Request__r.Maintenance_Alert__c,
                       Maintenance_Request__r.Maintenance_Alert__r.Sensor_Reading__c
                FROM Work_Order__c
                WHERE Technician__c IN :technicianIdSet
                  AND (Status__c = null OR Status__c NOT IN :CLOSED_STATUSES)
            ]) {
                Id targetUserId = activeUserByTechnician.get(workOrder.Technician__c);
                if (targetUserId == null) continue;

                workOrderIds.add(workOrder.Id);
                userByWorkOrder.put(workOrder.Id, targetUserId);
                addGrant(desiredByShareObject, 'Maintenance_Request__Share',
                    workOrder.Maintenance_Request__c, targetUserId, 'Edit');
                addMachineContext(desiredByShareObject, usersByMachine, machineIds,
                    workOrder.Machine__c, targetUserId);
                addMachineContext(desiredByShareObject, usersByMachine, machineIds,
                    workOrder.Maintenance_Request__r.Machine__c, targetUserId);
                if (workOrder.Maintenance_Request__r.Maintenance_Alert__c != null) {
                    addGrant(desiredByShareObject, 'Maintenance_Alert__Share',
                        workOrder.Maintenance_Request__r.Maintenance_Alert__c, targetUserId, 'Read');
                }
                if (workOrder.Maintenance_Request__r.Maintenance_Alert__r != null
                    && workOrder.Maintenance_Request__r.Maintenance_Alert__r.Sensor_Reading__c != null) {
                    addGrant(desiredByShareObject, 'Sensor_Reading__Share',
                        workOrder.Maintenance_Request__r.Maintenance_Alert__r.Sensor_Reading__c,
                        targetUserId, 'Read');
                }
            }
        }

        if (!workOrderIds.isEmpty()) {
            for (Downtime_Record__c downtime : [
                SELECT Id, Work_Order__c
                FROM Downtime_Record__c
                WHERE Work_Order__c IN :workOrderIds
            ]) {
                addGrant(desiredByShareObject, 'Downtime_Record__Share', downtime.Id,
                    userByWorkOrder.get(downtime.Work_Order__c), 'Edit');
            }
        }

        if (!machineIds.isEmpty()) {
            for (Machine__c machine : [
                SELECT Id, Production_Line__c
                FROM Machine__c
                WHERE Id IN :machineIds
            ]) {
                Set<Id> targetUsers = usersByMachine.get(machine.Id);
                if (machine.Production_Line__c != null) {
                    for (Id targetUserId : targetUsers) {
                        addGrant(desiredByShareObject, 'Production_Line__Share',
                            machine.Production_Line__c, targetUserId, 'Read');
                    }
                }
            }
            for (Maintenance_Plan__c plan : [
                SELECT Id, Machine__c
                FROM Maintenance_Plan__c
                WHERE Machine__c IN :machineIds
            ]) {
                for (Id targetUserId : usersByMachine.get(plan.Machine__c)) {
                    addGrant(desiredByShareObject, 'Maintenance_Plan__Share', plan.Id,
                        targetUserId, 'Read');
                }
            }
        }

        for (String shareObjectName : new List<String>{
            'Technician__Share', 'Maintenance_Request__Share', 'Machine__Share',
            'Production_Line__Share', 'Sensor_Reading__Share', 'Maintenance_Alert__Share',
            'Maintenance_Plan__Share', 'Downtime_Record__Share'
        }) {
            reconcile(shareObjectName, desiredByShareObject.get(shareObjectName), affectedUserIds);
        }
    }

    public static void synchronizeForWorkOrders(Set<Id> workOrderIds) {
        if (workOrderIds == null || workOrderIds.isEmpty()) return;
        Set<Id> technicianIds = new Set<Id>();
        for (Work_Order__c workOrder : [
            SELECT Technician__c FROM Work_Order__c
            WHERE Id IN :workOrderIds AND Technician__c != null
        ]) {
            technicianIds.add(workOrder.Technician__c);
        }
        synchronize(technicianIds, new Set<Id>());
    }

    public static void synchronizeForRequests(Set<Id> requestIds) {
        if (requestIds == null || requestIds.isEmpty()) return;
        Set<Id> workOrderIds = new Set<Id>();
        for (Work_Order__c workOrder : [
            SELECT Id FROM Work_Order__c WHERE Maintenance_Request__c IN :requestIds
        ]) workOrderIds.add(workOrder.Id);
        synchronizeForWorkOrders(workOrderIds);
    }

    public static void synchronizeForMachines(Set<Id> machineIds) {
        if (machineIds == null || machineIds.isEmpty()) return;
        Set<Id> technicianIds = new Set<Id>();
        for (Work_Order__c workOrder : [
            SELECT Technician__c
            FROM Work_Order__c
            WHERE Technician__c != null
              AND (Machine__c IN :machineIds OR Maintenance_Request__r.Machine__c IN :machineIds)
        ]) technicianIds.add(workOrder.Technician__c);
        synchronize(technicianIds, new Set<Id>());
    }

    public static void synchronizeForAlerts(Set<Id> alertIds) {
        if (alertIds == null || alertIds.isEmpty()) return;
        Set<Id> requestIds = new Set<Id>();
        for (Maintenance_Request__c requestRecord : [
            SELECT Id FROM Maintenance_Request__c WHERE Maintenance_Alert__c IN :alertIds
        ]) requestIds.add(requestRecord.Id);
        synchronizeForRequests(requestIds);
    }

    public static void synchronizeAllAssignments() {
        Set<Id> technicianIds = new Set<Id>();
        for (Work_Order__c workOrder : [
            SELECT Technician__c
            FROM Work_Order__c
            WHERE Technician__c != null
        ]) {
            technicianIds.add(workOrder.Technician__c);
        }
        for (Technician__c technician : [
            SELECT Id FROM Technician__c WHERE Salesforce_User__c != null
        ]) {
            technicianIds.add(technician.Id);
        }
        synchronize(technicianIds, new Set<Id>());
    }

    private static void addMachineContext(
        Map<String, Map<String, Grant>> desiredByShareObject,
        Map<Id, Set<Id>> usersByMachine,
        Set<Id> machineIds,
        Id machineId,
        Id targetUserId
    ) {
        if (machineId == null || targetUserId == null) return;
        machineIds.add(machineId);
        if (!usersByMachine.containsKey(machineId)) usersByMachine.put(machineId, new Set<Id>());
        usersByMachine.get(machineId).add(targetUserId);
        addGrant(desiredByShareObject, 'Machine__Share', machineId, targetUserId, 'Read');
    }

    private static void addGrant(
        Map<String, Map<String, Grant>> desiredByShareObject,
        String shareObjectName,
        Id recordId,
        Id targetUserId,
        String accessLevel
    ) {
        if (recordId == null || targetUserId == null) return;
        if (!desiredByShareObject.containsKey(shareObjectName)) {
            desiredByShareObject.put(shareObjectName, new Map<String, Grant>());
        }
        String pairKey = String.valueOf(recordId) + ':' + String.valueOf(targetUserId);
        desiredByShareObject.get(shareObjectName).put(pairKey,
            new Grant(recordId, targetUserId, accessLevel));
    }

    private static void reconcile(
        String shareObjectName,
        Map<String, Grant> desired,
        Set<Id> affectedUserIds
    ) {
        if (desired == null) desired = new Map<String, Grant>();
        String queryText = 'SELECT Id, ParentId, UserOrGroupId, AccessLevel FROM ' + shareObjectName
            + ' WHERE RowCause = \'Technician_Assignment__c\' AND UserOrGroupId IN :affectedUserIds';
        Map<String, SObject> existingByPair = new Map<String, SObject>();
        for (SObject existingShare : Database.query(queryText)) {
            String pairKey = String.valueOf(existingShare.get('ParentId')) + ':'
                + String.valueOf(existingShare.get('UserOrGroupId'));
            existingByPair.put(pairKey, existingShare);
        }

        List<SObject> toInsert = new List<SObject>();
        List<SObject> toUpdate = new List<SObject>();
        List<SObject> toDelete = new List<SObject>();
        Schema.SObjectType shareType = Schema.getGlobalDescribe().get(shareObjectName);
        for (String pairKey : desired.keySet()) {
            Grant grant = desired.get(pairKey);
            SObject existingShare = existingByPair.remove(pairKey);
            if (existingShare == null) {
                SObject newShare = shareType.newSObject();
                newShare.put('ParentId', grant.recordId);
                newShare.put('UserOrGroupId', grant.userId);
                newShare.put('AccessLevel', grant.accessLevel);
                newShare.put('RowCause', ROW_CAUSE);
                toInsert.add(newShare);
            } else if ((String)existingShare.get('AccessLevel') != grant.accessLevel) {
                existingShare.put('AccessLevel', grant.accessLevel);
                toUpdate.add(existingShare);
            }
        }
        toDelete.addAll(existingByPair.values());
        if (!toInsert.isEmpty()) {
            Database.SaveResult[] results = Database.insert(toInsert, false);
            List<String> failures = new List<String>();
            for (Database.SaveResult result : results) {
                if (!result.isSuccess()) {
                    for (Database.Error errorRecord : result.getErrors()) {
                        if (!isRedundantBecauseOfDefault(errorRecord)) {
                            failures.add(errorRecord.getMessage());
                        }
                    }
                }
            }
            if (!failures.isEmpty()) throw new SharingSyncException(String.join(failures, '; '));
        }
        if (!toUpdate.isEmpty()) update toUpdate;
        if (!toDelete.isEmpty()) delete toDelete;
    }

    private static Boolean isRedundantBecauseOfDefault(Database.Error errorRecord) {
        String messageText = errorRecord.getMessage().toLowerCase();
        return messageText.contains('trivial share level')
            || (errorRecord.getStatusCode() == StatusCode.FIELD_INTEGRITY_EXCEPTION
                && messageText.contains('default') && messageText.contains('access'));
    }
}
