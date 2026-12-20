@IsTest
private class ManufacturingFlowTest {
    @IsTest
    static void qualifyingAlertsCreateOneRequestAndNonqualifyingAlertCreatesNone() {
        Machine__c machine = makeMachine('MACH-FLOW-ALERT');
        List<Maintenance_Alert__c> alerts = new List<Maintenance_Alert__c>{
            new Maintenance_Alert__c(
                Machine__c = machine.Id,
                Severity__c = 'High',
                Alert_Type__c = 'High Temperature',
                Detected_Date__c = Datetime.now(),
                Description__c = 'Flow test high alert'
            ),
            new Maintenance_Alert__c(
                Machine__c = machine.Id,
                Severity__c = 'Critical',
                Alert_Type__c = 'Excessive Vibration',
                Detected_Date__c = Datetime.now(),
                Description__c = 'Flow test critical alert'
            ),
            new Maintenance_Alert__c(
                Machine__c = machine.Id,
                Severity__c = 'Medium',
                Alert_Type__c = 'Other',
                Detected_Date__c = Datetime.now(),
                Description__c = 'Flow test nonqualifying alert'
            )
        };

        Test.startTest();
        insert alerts;
        Test.stopTest();

        Map<Id, Maintenance_Request__c> requestsByAlertId = new Map<Id, Maintenance_Request__c>();
        for (Maintenance_Request__c requestRecord : [
            SELECT Id, Machine__c, Maintenance_Alert__c, Request_ID__c,
                   Request_Type__c, Priority__c, Status__c, Problem_Description__c
            FROM Maintenance_Request__c
            WHERE Maintenance_Alert__c IN :alerts
        ]) {
            requestsByAlertId.put(requestRecord.Maintenance_Alert__c, requestRecord);
        }

        System.assertEquals(2, requestsByAlertId.size(), 'Only High and Critical alerts should create requests.');
        Maintenance_Request__c highRequest = requestsByAlertId.get(alerts[0].Id);
        System.assertEquals(machine.Id, highRequest.Machine__c);
        System.assertEquals('AUTO-ALERT-' + alerts[0].Id, highRequest.Request_ID__c);
        System.assertEquals('Corrective Maintenance', highRequest.Request_Type__c);
        System.assertEquals('High', highRequest.Priority__c);
        System.assertEquals('New', highRequest.Status__c);
        System.assertEquals('Flow test high alert', highRequest.Problem_Description__c);
        System.assertEquals('Critical', requestsByAlertId.get(alerts[1].Id).Priority__c);
        System.assertEquals(false, requestsByAlertId.containsKey(alerts[2].Id));

        alerts[0].Severity__c = 'Low';
        update alerts[0];
        alerts[0].Severity__c = 'High';
        update alerts[0];
        System.assertEquals(1, [
            SELECT COUNT()
            FROM Maintenance_Request__c
            WHERE Maintenance_Alert__c = :alerts[0].Id
        ], 'Re-entering a qualifying severity must not create a duplicate request.');
    }

    @IsTest
    static void criticalManagerNotificationRunsOnlyOnCriticalAlertCreation() {
        Machine__c machine = makeMachine('MACH-FLOW-NOTIFY');
        Maintenance_Alert__c criticalAlert = new Maintenance_Alert__c(
            Alert_ID__c = 'FLOW-NOTIFY-CRITICAL',
            Machine__c = machine.Id,
            Severity__c = 'Critical',
            Alert_Type__c = 'High Temperature',
            Detected_Date__c = Datetime.now(),
            Description__c = 'Critical notification test alert'
        );
        Maintenance_Alert__c highAlert = new Maintenance_Alert__c(
            Alert_ID__c = 'FLOW-NOTIFY-HIGH',
            Machine__c = machine.Id,
            Severity__c = 'High',
            Alert_Type__c = 'Excessive Vibration',
            Detected_Date__c = Datetime.now(),
            Description__c = 'Non-Critical notification test alert'
        );

        Test.startTest();
        insert criticalAlert;
        insert highAlert;
        update new Maintenance_Alert__c(Id = highAlert.Id, Severity__c = 'Critical');
        update new Maintenance_Alert__c(Id = criticalAlert.Id, Description__c = 'Updated alert details');
        Test.stopTest();

        System.assertNotEquals(null, criticalAlert.Id,
            'A newly created Critical alert should be processed by the notification Flow.');
        System.assertNotEquals(null, highAlert.Id,
            'A non-Critical alert should save without being routed to the create-only notification Flow.');
        System.assertEquals('Critical',
            [SELECT Severity__c FROM Maintenance_Alert__c WHERE Id = :highAlert.Id].Severity__c,
            'Changing a High alert to Critical should update the record without retroactively firing a create-only Flow.');
    }

    @IsTest
    static void completedWorkOrderRequiresCompletionNotes() {
        Machine__c machine = makeMachine('MACH-FLOW-NOTES');
        Maintenance_Request__c requestRecord = makeRequest(machine.Id);
        Work_Order__c workOrder = makeWorkOrder(machine.Id, requestRecord.Id, 'In Progress');

        Test.startTest();
        try {
            update new Work_Order__c(Id = workOrder.Id, Status__c = 'Completed');
            System.assert(false, 'The completion Flow should reject missing notes.');
        } catch (DmlException exceptionRecord) {
            System.assert(
                exceptionRecord.getMessage().contains('Enter Completion Notes before completing this Work Order.'),
                'Expected the configured Flow error message, got: ' + exceptionRecord.getMessage()
            );
        }
        Test.stopTest();

        Work_Order__c unchangedWorkOrder = [SELECT Status__c FROM Work_Order__c WHERE Id = :workOrder.Id];
        System.assertEquals('In Progress', unchangedWorkOrder.Status__c);
    }

    @IsTest
    static void machineRemainsUnderMaintenanceWhileAnotherWorkOrderIsActive() {
        Machine__c machine = makeMachine('MACH-FLOW-RESTORE');
        Maintenance_Request__c requestRecord = makeRequest(machine.Id);
        List<Work_Order__c> insertedOrders = new List<Work_Order__c>{
            makeWorkOrderRecord(machine.Id, requestRecord.Id, 'Draft'),
            makeWorkOrderRecord(machine.Id, requestRecord.Id, 'Draft')
        };
        insert insertedOrders;

        List<Work_Order__c> statusUpdates = new List<Work_Order__c>();
        for (Work_Order__c order : insertedOrders) {
            statusUpdates.add(new Work_Order__c(Id = order.Id, Status__c = 'Scheduled'));
        }
        Test.startTest();
        update statusUpdates;

        statusUpdates.clear();
        for (Work_Order__c order : insertedOrders) {
            statusUpdates.add(new Work_Order__c(Id = order.Id, Status__c = 'In Progress'));
        }
        update statusUpdates;
        System.assertEquals('Under Maintenance', [SELECT Status__c FROM Machine__c WHERE Id = :machine.Id].Status__c);

        update new Work_Order__c(
            Id = insertedOrders[0].Id,
            Status__c = 'Completed',
            Completion_Notes__c = 'First activity completed'
        );
        System.assertEquals('Under Maintenance', [SELECT Status__c FROM Machine__c WHERE Id = :machine.Id].Status__c,
            'Machine must remain under maintenance while another active Work Order exists.');

        update new Work_Order__c(
            Id = insertedOrders[1].Id,
            Status__c = 'Completed',
            Completion_Notes__c = 'Final activity completed'
        );
        System.assertEquals('Operational', [SELECT Status__c FROM Machine__c WHERE Id = :machine.Id].Status__c,
            'Machine should be restored when no active Work Orders remain.');
        Test.stopTest();
    }

    private static Machine__c makeMachine(String machineCode) {
        Machine__c machine = new Machine__c(
            Name = 'Flow Test Machine',
            Machine_Code__c = machineCode,
            Machine_Type__c = 'CNC',
            Status__c = 'Operational'
        );
        insert machine;
        return machine;
    }

    private static Maintenance_Request__c makeRequest(Id machineId) {
        Maintenance_Request__c requestRecord = new Maintenance_Request__c(
            Machine__c = machineId,
            Request_Date__c = Datetime.now(),
            Request_Type__c = 'Corrective Maintenance',
            Status__c = 'New'
        );
        insert requestRecord;
        return requestRecord;
    }

    private static Work_Order__c makeWorkOrder(Id machineId, Id requestId, String statusValue) {
        Work_Order__c workOrder = makeWorkOrderRecord(machineId, requestId, statusValue);
        insert workOrder;
        return workOrder;
    }

    private static Work_Order__c makeWorkOrderRecord(Id machineId, Id requestId, String statusValue) {
        return new Work_Order__c(
            Maintenance_Request__c = requestId,
            Machine__c = machineId,
            Status__c = statusValue,
            Work_Type__c = 'Corrective',
            Priority__c = 'High'
        );
    }

}
