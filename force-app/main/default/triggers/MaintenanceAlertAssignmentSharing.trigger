trigger MaintenanceAlertAssignmentSharing on Maintenance_Alert__c (after update) {
    Set<Id> alertIds = new Set<Id>();
    for (Maintenance_Alert__c alertRecord : Trigger.new) {
        Maintenance_Alert__c oldAlert = Trigger.oldMap.get(alertRecord.Id);
        if (alertRecord.Sensor_Reading__c != oldAlert.Sensor_Reading__c) alertIds.add(alertRecord.Id);
    }
    TechnicianAssignmentSharingService.synchronizeForAlerts(alertIds);
}
