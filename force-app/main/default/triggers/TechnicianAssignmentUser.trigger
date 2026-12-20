trigger TechnicianAssignmentUser on Technician__c (after update, after delete) {
    Set<Id> technicianIds = new Set<Id>();
    Set<Id> previouslyMappedUserIds = new Set<Id>();
    if (Trigger.isDelete) {
        for (Technician__c oldTechnician : Trigger.old) {
            technicianIds.add(oldTechnician.Id);
            if (oldTechnician.Salesforce_User__c != null) {
                previouslyMappedUserIds.add(oldTechnician.Salesforce_User__c);
            }
        }
    } else {
        for (Technician__c technician : Trigger.new) {
            Technician__c oldTechnician = Trigger.oldMap.get(technician.Id);
            if (technician.Salesforce_User__c != oldTechnician.Salesforce_User__c
                || technician.Active__c != oldTechnician.Active__c) {
                technicianIds.add(technician.Id);
                if (oldTechnician.Salesforce_User__c != null) {
                    previouslyMappedUserIds.add(oldTechnician.Salesforce_User__c);
                }
            }
        }
    }
    if (!technicianIds.isEmpty()) {
        TechnicianAssignmentSharingService.synchronize(technicianIds, previouslyMappedUserIds);
    }
}
