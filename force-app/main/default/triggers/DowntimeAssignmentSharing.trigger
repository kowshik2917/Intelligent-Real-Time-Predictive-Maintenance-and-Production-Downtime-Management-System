trigger DowntimeAssignmentSharing on Downtime_Record__c (after insert, after update, after delete, after undelete) {
    Set<Id> workOrderIds = new Set<Id>();
    if (Trigger.isDelete) {
        for (Downtime_Record__c downtime : Trigger.old) workOrderIds.add(downtime.Work_Order__c);
    } else if (Trigger.isUpdate) {
        for (Downtime_Record__c downtime : Trigger.new) {
            Downtime_Record__c oldDowntime = Trigger.oldMap.get(downtime.Id);
            if (downtime.Work_Order__c != oldDowntime.Work_Order__c) {
                workOrderIds.add(downtime.Work_Order__c);
                workOrderIds.add(oldDowntime.Work_Order__c);
            }
        }
    } else {
        for (Downtime_Record__c downtime : Trigger.new) workOrderIds.add(downtime.Work_Order__c);
    }
    TechnicianAssignmentSharingService.synchronizeForWorkOrders(workOrderIds);
}
