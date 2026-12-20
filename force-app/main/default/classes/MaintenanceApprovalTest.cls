@IsTest
private class MaintenanceApprovalTest {
    @IsTest
    static void highCostRequestCanBeApprovedAndRejected() {
        Machine__c machine = createMachine('MACH-APPROVAL-HIGH');
        Maintenance_Request__c approvedRequest = createRequest(machine.Id, 501, 'High');
        Maintenance_Request__c rejectedRequest = createRequest(machine.Id, 900, 'High');

        Test.startTest();
        Approval.ProcessResult approvalSubmission = submitForApproval(
            approvedRequest.Id,
            'High_Cost_Maintenance_Approval'
        );
        System.assertEquals(true, approvalSubmission.isSuccess(), 'The request over $500 should enter approval.');
        processWorkItem(approvalSubmission.getInstanceId(), 'Approve');

        Approval.ProcessResult rejectionSubmission = submitForApproval(
            rejectedRequest.Id,
            'High_Cost_Maintenance_Approval'
        );
        System.assertEquals(true, rejectionSubmission.isSuccess(), 'The second request should enter approval.');
        processWorkItem(rejectionSubmission.getInstanceId(), 'Reject');
        Test.stopTest();

        Map<Id, Maintenance_Request__c> results = new Map<Id, Maintenance_Request__c>([
            SELECT Id, Status__c
            FROM Maintenance_Request__c
            WHERE Id IN :new Set<Id>{ approvedRequest.Id, rejectedRequest.Id }
        ]);
        System.assertEquals('Approved', results.get(approvedRequest.Id).Status__c);
        System.assertEquals('Rejected', results.get(rejectedRequest.Id).Status__c);
    }

    @IsTest
    static void criticalPriorityRequestCanBeApproved() {
        Machine__c machine = createMachine('MACH-APPROVAL-CRITICAL');
        Maintenance_Request__c requestRecord = createRequest(machine.Id, 100, 'Critical');

        Test.startTest();
        Approval.ProcessResult submission = submitForApproval(
            requestRecord.Id,
            'Critical_Maintenance_Approval'
        );
        System.assertEquals(true, submission.isSuccess(), 'Critical priority should enter its configured process.');
        processWorkItem(submission.getInstanceId(), 'Approve');
        Test.stopTest();

        System.assertEquals(
            'Approved',
            [SELECT Status__c FROM Maintenance_Request__c WHERE Id = :requestRecord.Id].Status__c
        );
    }

    @IsTest
    static void criticalPriorityRequestCanBeRejected() {
        Machine__c machine = createMachine('MACH-APPROVAL-CRITICAL-REJECT');
        Maintenance_Request__c requestRecord = createRequest(machine.Id, 100, 'Critical');

        Test.startTest();
        Approval.ProcessResult submission = submitForApproval(
            requestRecord.Id,
            'Critical_Maintenance_Approval'
        );
        System.assertEquals(true, submission.isSuccess(), 'Critical priority should enter its configured process.');
        processWorkItem(submission.getInstanceId(), 'Reject');
        Test.stopTest();

        System.assertEquals(
            'Rejected',
            [SELECT Status__c FROM Maintenance_Request__c WHERE Id = :requestRecord.Id].Status__c
        );
    }

    private static Approval.ProcessResult submitForApproval(Id recordId, String processName) {
        Approval.ProcessSubmitRequest request = new Approval.ProcessSubmitRequest();
        request.setObjectId(recordId);
        request.setProcessDefinitionNameOrId(processName);
        request.setSkipEntryCriteria(false);
        return Approval.process(request);
    }

    private static void processWorkItem(Id processInstanceId, String action) {
        ProcessInstanceWorkitem workItem = [
            SELECT Id
            FROM ProcessInstanceWorkitem
            WHERE ProcessInstanceId = :processInstanceId
            LIMIT 1
        ];
        Approval.ProcessWorkitemRequest request = new Approval.ProcessWorkitemRequest();
        request.setWorkitemId(workItem.Id);
        request.setAction(action);
        Approval.ProcessResult result = Approval.process(request);
        System.assertEquals(true, result.isSuccess(), 'Approval action should complete: ' + action);
    }

    private static Machine__c createMachine(String code) {
        Machine__c machine = new Machine__c(
            Name = 'Approval Test Machine',
            Machine_Code__c = code,
            Machine_Type__c = 'CNC',
            Status__c = 'Operational'
        );
        insert machine;
        return machine;
    }

    private static Maintenance_Request__c createRequest(Id machineId, Decimal estimatedCost, String priority) {
        Maintenance_Request__c requestRecord = new Maintenance_Request__c(
            Machine__c = machineId,
            Request_Date__c = Datetime.now(),
            Request_Type__c = 'Corrective Maintenance',
            Priority__c = priority,
            Estimated_Cost__c = estimatedCost,
            Status__c = 'New'
        );
        insert requestRecord;
        return requestRecord;
    }
}
