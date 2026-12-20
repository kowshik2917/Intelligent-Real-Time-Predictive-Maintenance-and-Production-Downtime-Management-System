trigger MaintenanceRequestAssignmentSharing on Maintenance_Request__c (after insert, after update, after delete, after undelete) {
    Set<Id> requestIds = new Set<Id>();
    if (Trigger.isDelete) {
        for (Maintenance_Request__c requestRecord : Trigger.old) requestIds.add(requestRecord.Id);
    } else if (Trigger.isUpdate) {
        for (Maintenance_Request__c requestRecord : Trigger.new) {
            Maintenance_Request__c oldRequest = Trigger.oldMap.get(requestRecord.Id);
            if (requestRecord.Machine__c != oldRequest.Machine__c
                || requestRecord.Maintenance_Alert__c != oldRequest.Maintenance_Alert__c) {
                requestIds.add(requestRecord.Id);
            }
        }
    } else {
        for (Maintenance_Request__c requestRecord : Trigger.new) requestIds.add(requestRecord.Id);
    }
    TechnicianAssignmentSharingService.synchronizeForRequests(requestIds);
}
