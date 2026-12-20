trigger MachineAssignmentSharing on Machine__c (after update) {
    Set<Id> machineIds = new Set<Id>();
    for (Machine__c machine : Trigger.new) {
        Machine__c oldMachine = Trigger.oldMap.get(machine.Id);
        if (machine.Production_Line__c != oldMachine.Production_Line__c) machineIds.add(machine.Id);
    }
    TechnicianAssignmentSharingService.synchronizeForMachines(machineIds);
}
