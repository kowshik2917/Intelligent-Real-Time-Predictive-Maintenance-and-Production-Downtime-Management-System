trigger WorkOrderTechnicianSharing on Work_Order__c (after insert, after update, after delete, after undelete) {
    Set<Id> technicianIds = new Set<Id>();
    Set<Id> affectedUserIds = new Set<Id>();
    Boolean shouldSynchronize = false;

    if (Trigger.isInsert || Trigger.isUndelete) {
        shouldSynchronize = true;
        for (Work_Order__c workOrder : Trigger.new) {
            if (workOrder.Technician__c != null) technicianIds.add(workOrder.Technician__c);
        }
    } else if (Trigger.isDelete) {
        shouldSynchronize = true;
        for (Work_Order__c workOrder : Trigger.old) {
            if (workOrder.Technician__c != null) technicianIds.add(workOrder.Technician__c);
        }
    } else {
        for (Work_Order__c workOrder : Trigger.new) {
            Work_Order__c oldWorkOrder = Trigger.oldMap.get(workOrder.Id);
            if (workOrder.Technician__c != oldWorkOrder.Technician__c
                || workOrder.Machine__c != oldWorkOrder.Machine__c
                || workOrder.Maintenance_Request__c != oldWorkOrder.Maintenance_Request__c
                || workOrder.Status__c != oldWorkOrder.Status__c) {
                shouldSynchronize = true;
                if (workOrder.Technician__c != null) technicianIds.add(workOrder.Technician__c);
                if (oldWorkOrder.Technician__c != null) technicianIds.add(oldWorkOrder.Technician__c);
            }
        }
    }

    if (shouldSynchronize) {
        TechnicianAssignmentSharingService.synchronize(technicianIds, affectedUserIds);
    }
}
