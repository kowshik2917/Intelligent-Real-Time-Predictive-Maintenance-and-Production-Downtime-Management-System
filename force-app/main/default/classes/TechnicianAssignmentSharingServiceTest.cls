@IsTest
private class TechnicianAssignmentSharingServiceTest {
    @TestSetup
    static void setupUsers() {
        Id roleId = [SELECT Id FROM UserRole WHERE DeveloperName = 'Maintenance_Technician' LIMIT 1].Id;
        Id profileId = [SELECT Id FROM Profile WHERE Name = 'Standard Platform User' LIMIT 1].Id;
        User targetUser = new User(
            Alias = 'assigned', Email = 'assigned@example.invalid', EmailEncodingKey = 'UTF-8',
            LastName = 'Assignment Technician', LanguageLocaleKey = 'en_US', LocaleSidKey = 'en_US',
            ProfileId = profileId, TimeZoneSidKey = 'Asia/Kolkata', UserRoleId = roleId,
            Username = 'assigned-' + System.now().getTime() + '@example.invalid'
        );
        insert targetUser;
        PermissionSet technicianAccess = [
            SELECT Id FROM PermissionSet WHERE Name = 'Maintenance_Technician_Access' LIMIT 1
        ];
        insert new PermissionSetAssignment(AssigneeId = targetUser.Id, PermissionSetId = technicianAccess.Id);
    }

    @IsTest
    static void activeAssignmentSharesContextAndCompletionRevokesIt() {
        User assignedUser = [SELECT Id FROM User WHERE Alias = 'assigned' LIMIT 1];
        Production_Line__c line = makeLine('SHR-LINE-001');
        insert line;
        Machine__c machine = makeMachine(line.Id, 'SHR-MACH-001');
        insert machine;
        Technician__c technician = new Technician__c(
            Technician_ID__c = 'SHR-TECH-001', Technician_Name__c = 'Sharing Test Technician',
            Salesforce_User__c = assignedUser.Id, Active__c = true
        );
        Database.SaveResult technicianResult = Database.insert(technician, AccessLevel.SYSTEM_MODE);
        assertSuccess(technicianResult);
        Sensor_Reading__c reading = new Sensor_Reading__c(
            Machine__c = machine.Id, Reading_ID__c = 'SHR-SRD-001', Sensor_Type__c = 'Temperature',
            Sensor_Value__c = 90, Minimum_Threshold__c = 0, Maximum_Threshold__c = 80,
            Reading_Timestamp__c = System.now(), Unit__c = 'Celsius', Data_Source__c = 'Test Data'
        );
        insert reading;
        Maintenance_Alert__c alert = new Maintenance_Alert__c(
            Alert_ID__c = 'SHR-ALT-001', Machine__c = machine.Id, Sensor_Reading__c = reading.Id,
            Alert_Type__c = 'High Temperature', Severity__c = 'Low',
            Detected_Date__c = System.now(), Alert_Status__c = 'New'
        );
        insert alert;
        Maintenance_Request__c requestRecord = makeRequest(machine.Id, alert.Id, 'SHR-REQ-001');
        insert requestRecord;
        Maintenance_Plan__c plan = new Maintenance_Plan__c(
            Maintenance_Plan_ID__c = 'SHR-PLAN-001', Machine__c = machine.Id,
            Plan_Type__c = 'Inspection', Frequency__c = 'Monthly',
            Start_Date__c = Date.today(), Next_Maintenance_Date__c = Date.today().addDays(30),
            Status__c = 'Active'
        );

        Test.startTest();
        Work_Order__c workOrder = makeWorkOrder(machine.Id, requestRecord.Id, technician.Id, 'In Progress');
        Database.insert(workOrder, AccessLevel.SYSTEM_MODE);
        insert plan;
        Downtime_Record__c downtime = new Downtime_Record__c(
            Work_Order__c = workOrder.Id, Downtime_Type__c = 'Unplanned',
            Start_Time__c = System.now(), Status__c = 'Ongoing'
        );
        insert downtime;
        assertEffectiveAccess(assignedUser.Id, requestRecord.Id, true, true);
        System.assertEquals(1, [SELECT COUNT() FROM Maintenance_Request__Share
            WHERE ParentId = :requestRecord.Id AND UserOrGroupId = :assignedUser.Id
            AND RowCause = 'Technician_Assignment__c']);

        workOrder.Status__c = 'Completed';
        workOrder.Completion_Notes__c = 'Completed the assigned maintenance task.';
        Database.update(workOrder, AccessLevel.SYSTEM_MODE);
        assertEffectiveAccess(assignedUser.Id, requestRecord.Id, false, false);
        System.assertEquals(0, [SELECT COUNT() FROM Maintenance_Request__Share
            WHERE ParentId = :requestRecord.Id AND UserOrGroupId = :assignedUser.Id
            AND RowCause = 'Technician_Assignment__c']);
        Test.stopTest();
    }

    @IsTest
    static void bulkAssignmentsAndRemappingAreReconciled() {
        User assignedUser = [SELECT Id FROM User WHERE Alias = 'assigned' LIMIT 1];
        Production_Line__c line = makeLine('SHR-LINE-002');
        insert line;
        Machine__c machine = makeMachine(line.Id, 'SHR-MACH-002');
        insert machine;
        Technician__c technician = new Technician__c(
            Technician_ID__c = 'SHR-TECH-002', Technician_Name__c = 'Bulk Technician',
            Salesforce_User__c = assignedUser.Id, Active__c = true
        );
        assertSuccess(Database.insert(technician, AccessLevel.SYSTEM_MODE));
        List<Maintenance_Request__c> requests = new List<Maintenance_Request__c>();
        for (Integer i = 0; i < 4; i++) {
            requests.add(makeRequest(machine.Id, null, 'SHR-REQ-B' + i));
        }
        insert requests;
        List<Work_Order__c> orders = new List<Work_Order__c>();
        for (Maintenance_Request__c requestRecord : requests) {
            orders.add(makeWorkOrder(machine.Id, requestRecord.Id, technician.Id, 'In Progress'));
        }
        Test.startTest();
        insert orders;
        update new Technician__c(Id = technician.Id, Active__c = false);
        Test.stopTest();
        for (Maintenance_Request__c requestRecord : requests) {
            assertEffectiveAccess(assignedUser.Id, requestRecord.Id, false, false);
        }
    }

    @IsTest
    static void relatedObjectChangesHandleUnassignedRecords() {
        Production_Line__c line = makeLine('SHR-LINE-003');
        insert line;
        Machine__c machine = makeMachine(line.Id, 'SHR-MACH-003');
        insert machine;
        Machine__c otherMachine = makeMachine(line.Id, 'SHR-MACH-004');
        insert otherMachine;
        Maintenance_Request__c requestRecord = makeRequest(machine.Id, null, 'SHR-REQ-003');
        insert requestRecord;
        Maintenance_Alert__c alert = new Maintenance_Alert__c(
            Alert_ID__c = 'SHR-ALT-003', Machine__c = machine.Id,
            Alert_Type__c = 'Other', Severity__c = 'Low', Detected_Date__c = System.now(),
            Alert_Status__c = 'New'
        );
        insert alert;
        Work_Order__c unassignedOrder = makeWorkOrder(machine.Id, requestRecord.Id, null, 'Draft');
        insert unassignedOrder;
        Test.startTest();
        update new Machine__c(Id = machine.Id, Production_Line__c = null);
        update new Machine__c(Id = machine.Id, Production_Line__c = line.Id);
        update new Maintenance_Request__c(Id = requestRecord.Id, Maintenance_Alert__c = alert.Id);
        update new Maintenance_Alert__c(Id = alert.Id, Description__c = 'Updated context');
        Maintenance_Plan__c plan = new Maintenance_Plan__c(
            Maintenance_Plan_ID__c = 'SHR-PLAN-003', Machine__c = machine.Id,
            Plan_Type__c = 'Inspection', Frequency__c = 'Monthly', Start_Date__c = Date.today(),
            Next_Maintenance_Date__c = Date.today().addDays(7), Status__c = 'Active'
        );
        insert plan;
        Downtime_Record__c downtime = new Downtime_Record__c(
            Work_Order__c = unassignedOrder.Id, Downtime_Type__c = 'Planned',
            Start_Time__c = System.now(), Status__c = 'Ongoing'
        );
        insert downtime;
        update new Maintenance_Plan__c(Id = plan.Id, Machine__c = otherMachine.Id);
        update new Maintenance_Plan__c(Id = plan.Id, Machine__c = machine.Id);
        Maintenance_Request__c secondRequest = makeRequest(machine.Id, null, 'SHR-REQ-004');
        insert secondRequest;
        Work_Order__c secondOrder = makeWorkOrder(machine.Id, secondRequest.Id, null, 'Draft');
        insert secondOrder;
        update new Downtime_Record__c(Id = downtime.Id, Work_Order__c = secondOrder.Id);
        update new Downtime_Record__c(Id = downtime.Id, Work_Order__c = unassignedOrder.Id);
        Technician__c inactiveTechnician = new Technician__c(
            Technician_ID__c = 'SHR-TECH-UNASSIGNED',
            Technician_Name__c = 'Unassigned Technician', Active__c = true
        );
        insert inactiveTechnician;
        update new Technician__c(Id = inactiveTechnician.Id, Active__c = false);
        delete downtime;
        undelete downtime;
        delete plan;
        undelete plan;
        delete secondOrder;
        undelete secondOrder;
        Test.stopTest();
        System.assertEquals(1, [SELECT COUNT() FROM Downtime_Record__c WHERE Id = :downtime.Id]);
    }

    private static void assertEffectiveAccess(Id userId, Id recordId, Boolean readExpected, Boolean editExpected) {
        List<UserRecordAccess> results = [
            SELECT RecordId, HasReadAccess, HasEditAccess
            FROM UserRecordAccess WHERE UserId = :userId AND RecordId = :recordId
        ];
        System.assertEquals(1, results.size());
        System.assertEquals(readExpected, results[0].HasReadAccess,
            'Unexpected read access for ' + recordId);
        System.assertEquals(editExpected, results[0].HasEditAccess,
            'Unexpected edit access for ' + recordId);
    }

    private static void assertSuccess(Database.SaveResult result) {
        if (result.isSuccess()) return;
        List<String> messages = new List<String>();
        for (Database.Error errorRecord : result.getErrors()) messages.add(errorRecord.getMessage());
        System.assert(false, String.join(messages, '; '));
    }

    private static Production_Line__c makeLine(String code) {
        return new Production_Line__c(
            Name = 'Assignment Test Line', Line_Code__c = code,
            Department__c = 'Assembly', Status__c = 'Operational'
        );
    }

    private static Machine__c makeMachine(Id lineId, String code) {
        return new Machine__c(
            Name = 'Assignment Test Machine', Machine_Code__c = code,
            Machine_Type__c = 'CNC', Production_Line__c = lineId, Status__c = 'Operational'
        );
    }

    private static Maintenance_Request__c makeRequest(Id machineId, Id alertId, String requestId) {
        return new Maintenance_Request__c(
            Request_ID__c = requestId, Machine__c = machineId, Maintenance_Alert__c = alertId,
            Request_Date__c = System.now(), Request_Type__c = 'Corrective Maintenance',
            Priority__c = 'High', Status__c = 'New'
        );
    }

    private static Work_Order__c makeWorkOrder(Id machineId, Id requestId, Id technicianId, String status) {
        return new Work_Order__c(
            Machine__c = machineId, Maintenance_Request__c = requestId, Technician__c = technicianId,
            Work_Type__c = 'Corrective', Priority__c = 'High', Status__c = status
        );
    }
}
