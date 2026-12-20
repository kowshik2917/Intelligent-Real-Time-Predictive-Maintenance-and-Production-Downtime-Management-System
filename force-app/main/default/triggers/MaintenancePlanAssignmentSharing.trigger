trigger MaintenancePlanAssignmentSharing on Maintenance_Plan__c (after insert, after update, after delete, after undelete) {
    Set<Id> machineIds = new Set<Id>();
    if (Trigger.isDelete) {
        for (Maintenance_Plan__c plan : Trigger.old) machineIds.add(plan.Machine__c);
    } else if (Trigger.isUpdate) {
        for (Maintenance_Plan__c plan : Trigger.new) {
            Maintenance_Plan__c oldPlan = Trigger.oldMap.get(plan.Id);
            if (plan.Machine__c != oldPlan.Machine__c) {
                machineIds.add(plan.Machine__c);
                machineIds.add(oldPlan.Machine__c);
            }
        }
    } else {
        for (Maintenance_Plan__c plan : Trigger.new) machineIds.add(plan.Machine__c);
    }
    TechnicianAssignmentSharingService.synchronizeForMachines(machineIds);
}
