@IsTest
private class ManufacturingValidationRuleTest {
    @IsTest
    static void sensorThresholdRuleAllowsValidAndRejectsInvalidValues() {
        Machine__c machine = makeMachine('MACH-VAL-SENSOR');
        Sensor_Reading__c validReading = new Sensor_Reading__c(
            Machine__c = machine.Id,
            Reading_ID__c = 'VAL-SRD-001',
            Sensor_Value__c = 50,
            Minimum_Threshold__c = 20,
            Maximum_Threshold__c = 80,
            Reading_Timestamp__c = Datetime.now()
        );

        Test.startTest();
        insert validReading;
        Database.SaveResult invalidResult = Database.insert(new Sensor_Reading__c(
            Machine__c = machine.Id,
            Reading_ID__c = 'VAL-SRD-002',
            Sensor_Value__c = 50,
            Minimum_Threshold__c = 81,
            Maximum_Threshold__c = 80,
            Reading_Timestamp__c = Datetime.now()
        ), false);
        Test.stopTest();

        System.assertEquals(true, validReading.Id != null, 'Minimum equal to or below maximum should save.');
        assertRejected(invalidResult, 'Minimum threshold cannot be greater than maximum threshold.');
    }

    @IsTest
    static void scheduledWorkDateRuleAllowsOrderedDatesAndRejectsReversedDates() {
        Machine__c machine = makeMachine('MACH-VAL-SCHEDULE');
        Maintenance_Request__c requestRecord = makeRequest(machine.Id);
        Datetime startTime = Datetime.newInstanceGmt(2026, 1, 10, 10, 0, 0);
        Work_Order__c validOrder = makeWorkOrderRecord(machine.Id, requestRecord.Id);
        validOrder.Scheduled_Start__c = startTime;
        validOrder.Scheduled_End__c = startTime;

        Test.startTest();
        insert validOrder;
        Work_Order__c invalidOrder = makeWorkOrderRecord(machine.Id, requestRecord.Id);
        invalidOrder.Scheduled_Start__c = startTime;
        invalidOrder.Scheduled_End__c = startTime.addMinutes(-1);
        Database.SaveResult invalidResult = Database.insert(invalidOrder, false);
        Test.stopTest();

        System.assertNotEquals(null, validOrder.Id);
        assertRejected(invalidResult, 'Scheduled End must be later than or equal to Scheduled Start.');
    }

    @IsTest
    static void statusTransitionRuleAcceptsScheduledAndRejectsDirectProgress() {
        Machine__c machine = makeMachine('MACH-VAL-STATUS');
        Maintenance_Request__c requestRecord = makeRequest(machine.Id);
        Work_Order__c validOrder = makeWorkOrder(machine.Id, requestRecord.Id);
        Work_Order__c invalidOrder = makeWorkOrder(machine.Id, requestRecord.Id);

        Test.startTest();
        update new Work_Order__c(Id = validOrder.Id, Status__c = 'Scheduled');
        Database.SaveResult invalidResult = Database.update(
            new Work_Order__c(Id = invalidOrder.Id, Status__c = 'In Progress'),
            false
        );
        Test.stopTest();

        System.assertEquals('Scheduled', [SELECT Status__c FROM Work_Order__c WHERE Id = :validOrder.Id].Status__c);
        assertRejected(invalidResult,
            'Use an allowed Work Order status transition. Completed and Cancelled Work Orders are terminal.');
    }

    @IsTest
    static void actualWorkDateRuleAllowsOrderedDatesAndRejectsReversedDates() {
        Machine__c machine = makeMachine('MACH-VAL-ACTUAL');
        Maintenance_Request__c requestRecord = makeRequest(machine.Id);
        Datetime startTime = Datetime.newInstanceGmt(2026, 1, 10, 10, 0, 0);
        Work_Order__c validOrder = makeWorkOrderRecord(machine.Id, requestRecord.Id);
        validOrder.Actual_Start__c = startTime;
        validOrder.Actual_End__c = startTime.addMinutes(1);

        Test.startTest();
        insert validOrder;
        Work_Order__c invalidOrder = makeWorkOrderRecord(machine.Id, requestRecord.Id);
        invalidOrder.Actual_Start__c = startTime;
        invalidOrder.Actual_End__c = startTime.addMinutes(-1);
        Database.SaveResult invalidResult = Database.insert(invalidOrder, false);
        Test.stopTest();

        System.assertNotEquals(null, validOrder.Id);
        assertRejected(invalidResult, 'Actual End must be later than or equal to Actual Start.');
    }

    @IsTest
    static void downtimeDateRuleAllowsOpenAndOrderedRecordsAndRejectsReversedDates() {
        Machine__c machine = makeMachine('MACH-VAL-DOWN');
        Maintenance_Request__c requestRecord = makeRequest(machine.Id);
        Work_Order__c workOrder = makeWorkOrder(machine.Id, requestRecord.Id);
        Datetime startTime = Datetime.newInstanceGmt(2026, 1, 10, 10, 0, 0);
        Downtime_Record__c openRecord = new Downtime_Record__c(
            Work_Order__c = workOrder.Id,
            Start_Time__c = startTime,
            Downtime_Type__c = 'Unplanned'
        );
        Downtime_Record__c validRecord = new Downtime_Record__c(
            Work_Order__c = workOrder.Id,
            Start_Time__c = startTime,
            End_Time__c = startTime,
            Downtime_Type__c = 'Planned'
        );

        Test.startTest();
        insert new List<Downtime_Record__c>{ openRecord, validRecord };
        Downtime_Record__c invalidRecord = new Downtime_Record__c(
            Work_Order__c = workOrder.Id,
            Start_Time__c = startTime,
            End_Time__c = startTime.addMinutes(-1),
            Downtime_Type__c = 'Unplanned'
        );
        Database.SaveResult invalidResult = Database.insert(invalidRecord, false);
        Test.stopTest();

        System.assertNotEquals(null, openRecord.Id, 'An ongoing record may have no end time.');
        System.assertNotEquals(null, validRecord.Id, 'Equal start and end times are permitted by the rule.');
        assertRejected(invalidResult, 'Downtime End Time cannot be earlier than Start Time.');
    }

    @IsTest
    static void maintenancePlanDateRuleAllowsOrderedDatesAndRejectsEarlierNextDate() {
        Machine__c machine = makeMachine('MACH-VAL-PLAN');
        Date startDate = Date.newInstance(2026, 1, 10);
        Maintenance_Plan__c validPlan = makeMaintenancePlan(machine.Id, startDate, startDate);
        Maintenance_Plan__c invalidPlan = makeMaintenancePlan(machine.Id, startDate, startDate.addDays(-1));

        Test.startTest();
        insert validPlan;
        Database.SaveResult invalidResult = Database.insert(invalidPlan, false);
        Test.stopTest();

        System.assertNotEquals(null, validPlan.Id);
        assertRejected(invalidResult, 'Next Maintenance Date cannot be earlier than the Maintenance Plan Start Date.');
    }

    private static void assertRejected(Database.SaveResult result, String expectedMessage) {
        System.assertEquals(false, result.isSuccess(), 'The invalid record should be rejected.');
        System.assert(result.getErrors().size() > 0, 'A validation error should be returned.');
        System.assert(
            result.getErrors()[0].getMessage().contains(expectedMessage),
            'Expected error containing "' + expectedMessage + '", got: ' + result.getErrors()[0].getMessage()
        );
    }

    private static Machine__c makeMachine(String machineCode) {
        Machine__c machine = new Machine__c(
            Name = 'Validation Test Machine',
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

    private static Work_Order__c makeWorkOrderRecord(Id machineId, Id requestId) {
        return new Work_Order__c(
            Maintenance_Request__c = requestId,
            Machine__c = machineId,
            Status__c = 'Draft',
            Work_Type__c = 'Corrective',
            Priority__c = 'High'
        );
    }

    private static Work_Order__c makeWorkOrder(Id machineId, Id requestId) {
        Work_Order__c workOrder = makeWorkOrderRecord(machineId, requestId);
        insert workOrder;
        return workOrder;
    }

    private static Maintenance_Plan__c makeMaintenancePlan(Id machineId, Date startDate, Date nextDate) {
        return new Maintenance_Plan__c(
            Machine__c = machineId,
            Start_Date__c = startDate,
            Next_Maintenance_Date__c = nextDate,
            Plan_Type__c = 'Preventive Maintenance',
            Frequency__c = 'Monthly',
            Status__c = 'Active'
        );
    }
}
