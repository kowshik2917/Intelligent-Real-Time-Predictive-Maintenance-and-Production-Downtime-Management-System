@IsTest
private class PlannedShutdownApprovalTest {
    @IsTest
    static void plannedDowntimeIsAutomaticallySubmitted() {
        Downtime_Record__c plannedRecord = makeDowntime('Planned');

        Test.startTest();
        insert plannedRecord;
        Test.stopTest();

        ProcessInstance approval = [
            SELECT Id, Status, ProcessDefinition.Name
            FROM ProcessInstance
            WHERE TargetObjectId = :plannedRecord.Id
            LIMIT 1
        ];
        System.assertEquals('Pending', approval.Status,
            'A newly created Planned Downtime Record must enter the shutdown approval process.');
        System.assertEquals('Planned Shutdown Approval', approval.ProcessDefinition.Name);
        System.assertEquals(1, [
            SELECT COUNT()
            FROM ProcessInstanceWorkitem
            WHERE ProcessInstanceId = :approval.Id
        ], 'The Maintenance Manager approval step should have a pending work item.');
    }

    @IsTest
    static void unplannedDowntimeIsNotSubmittedAndTransitionToPlannedIsSubmitted() {
        Downtime_Record__c recordToClassify = makeDowntime('Unplanned');

        Test.startTest();
        insert recordToClassify;
        System.assertEquals(0, [
            SELECT COUNT()
            FROM ProcessInstance
            WHERE TargetObjectId = :recordToClassify.Id
        ], 'Unplanned Downtime Records must not be submitted.');

        update new Downtime_Record__c(Id = recordToClassify.Id, Downtime_Type__c = 'Planned');
        Test.stopTest();

        List<ProcessInstance> approvals = [
            SELECT Id, Status, ProcessDefinition.Name
            FROM ProcessInstance
            WHERE TargetObjectId = :recordToClassify.Id
        ];
        System.assertEquals(1, approvals.size(), 'Changing the type to Planned must submit exactly once.');
        System.assertEquals('Pending', approvals[0].Status);
        System.assertEquals('Planned Shutdown Approval', approvals[0].ProcessDefinition.Name);
    }

    private static Downtime_Record__c makeDowntime(String downtimeType) {
        Machine__c machine = new Machine__c(
            Name = 'Planned Shutdown Test Machine',
            Machine_Code__c = 'MACH-SHUT-' + downtimeType,
            Machine_Type__c = 'CNC',
            Status__c = 'Operational'
        );
        insert machine;

        Maintenance_Request__c requestRecord = new Maintenance_Request__c(
            Machine__c = machine.Id,
            Request_Date__c = Datetime.now(),
            Request_Type__c = 'Corrective Maintenance',
            Status__c = 'New'
        );
        insert requestRecord;

        Work_Order__c workOrder = new Work_Order__c(
            Maintenance_Request__c = requestRecord.Id,
            Machine__c = machine.Id,
            Status__c = 'Draft',
            Work_Type__c = 'Corrective',
            Priority__c = 'High'
        );
        insert workOrder;

        return new Downtime_Record__c(
            Work_Order__c = workOrder.Id,
            Downtime_Type__c = downtimeType,
            Start_Time__c = Datetime.now().addDays(3),
            Description__c = 'Test planned machine shutdown request'
        );
    }
}
