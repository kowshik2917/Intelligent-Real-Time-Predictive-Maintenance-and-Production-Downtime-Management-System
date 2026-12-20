@IsTest
private class PMConsoleControllerTest {
    @IsTest
    static void returnsEmptyStatesWithoutRecords() {
        Test.startTest();
        PredictiveMaintenanceConsoleController.DashboardSummary summary =
            PredictiveMaintenanceConsoleController.getDashboardSummary();
        List<PredictiveMaintenanceConsoleController.MachineView> machines =
            PredictiveMaintenanceConsoleController.getMachines();
        List<PredictiveMaintenanceConsoleController.AlertView> alerts =
            PredictiveMaintenanceConsoleController.getAlerts();
        List<PredictiveMaintenanceConsoleController.WorkOrderView> workOrders =
            PredictiveMaintenanceConsoleController.getWorkOrders();
        Test.stopTest();

        System.assertEquals(0, summary.machineCount);
        System.assertEquals(0, summary.activeAlertCount);
        System.assertEquals(0, summary.openRequestCount);
        System.assertEquals(0, summary.openWorkOrderCount);
        System.assertEquals(0, summary.ongoingDowntimeCount);
        System.assertEquals(0, machines.size());
        System.assertEquals(0, alerts.size());
        System.assertEquals(0, workOrders.size());
        System.assertNotEquals(null, summary.recentActivity);
    }

    @IsTest
    static void returnsActualManufacturingRecordsAndRelationships() {
        Production_Line__c line = new Production_Line__c(
            Name = 'Console Test Line',
            Department__c = 'Assembly',
            Line_Code__c = 'CONSOLE-LINE-01',
            Status__c = 'Operational'
        );
        insert line;

        Machine__c machine = new Machine__c(
            Name = 'Console Test Machine',
            Machine_Code__c = 'CONSOLE-MACHINE-01',
            Machine_Type__c = 'CNC',
            Production_Line__c = line.Id,
            Status__c = 'Operational',
            Operating_Hours__c = 10
        );
        insert machine;

        Technician__c technician = new Technician__c(
            Technician_Name__c = 'Console Test Technician',
            Technician_ID__c = 'CONSOLE-TECH-01',
            Active__c = true
        );
        insert technician;

        Sensor_Reading__c reading = new Sensor_Reading__c(
            Reading_ID__c = 'CONSOLE-SENSOR-01',
            Machine__c = machine.Id,
            Sensor_Type__c = 'Temperature',
            Sensor_Value__c = 72.5,
            Unit__c = 'Celsius',
            Minimum_Threshold__c = 20,
            Maximum_Threshold__c = 85,
            Reading_Timestamp__c = System.now(),
            Data_Source__c = 'Test Data'
        );
        insert reading;

        Maintenance_Alert__c alert = new Maintenance_Alert__c(
            Alert_ID__c = 'CONSOLE-ALERT-01',
            Machine__c = machine.Id,
            Sensor_Reading__c = reading.Id,
            Alert_Type__c = 'High Temperature',
            Severity__c = 'Low',
            Alert_Status__c = 'New',
            Detected_Date__c = System.now(),
            Description__c = 'Console controller test alert'
        );
        insert alert;

        Maintenance_Request__c request = new Maintenance_Request__c(
            Request_ID__c = 'CONSOLE-REQUEST-01',
            Machine__c = machine.Id,
            Maintenance_Alert__c = alert.Id,
            Request_Type__c = 'Corrective Maintenance',
            Priority__c = 'Low',
            Status__c = 'New',
            Request_Date__c = System.now()
        );
        insert request;

        Work_Order__c workOrder = new Work_Order__c(
            Work_Order_ID__c = 'CONSOLE-WO-01',
            Maintenance_Request__c = request.Id,
            Machine__c = machine.Id,
            Technician__c = technician.Id,
            Work_Type__c = 'Inspection',
            Status__c = 'Draft',
            Priority__c = 'Low',
            Work_Description__c = 'Inspect the test machine'
        );
        insert workOrder;

        Maintenance_Plan__c plan = new Maintenance_Plan__c(
            Maintenance_Plan_ID__c = 'CONSOLE-PLAN-01',
            Machine__c = machine.Id,
            Plan_Type__c = 'Inspection',
            Frequency__c = 'Monthly',
            Start_Date__c = Date.today(),
            Next_Maintenance_Date__c = Date.today().addDays(30),
            Status__c = 'Active'
        );
        insert plan;

        Downtime_Record__c downtime = new Downtime_Record__c(
            Downtime_ID__c = 'CONSOLE-DOWN-01',
            Work_Order__c = workOrder.Id,
            Downtime_Type__c = 'Planned',
            Start_Time__c = System.now().addHours(-1),
            Status__c = 'Ongoing'
        );
        insert downtime;

        Test.startTest();
        PredictiveMaintenanceConsoleController.DashboardSummary summary =
            PredictiveMaintenanceConsoleController.getDashboardSummary();
        List<PredictiveMaintenanceConsoleController.MachineView> machines =
            PredictiveMaintenanceConsoleController.getMachines();
        List<PredictiveMaintenanceConsoleController.AlertView> alerts =
            PredictiveMaintenanceConsoleController.getAlerts();
        List<PredictiveMaintenanceConsoleController.WorkOrderView> workOrders =
            PredictiveMaintenanceConsoleController.getWorkOrders();
        Test.stopTest();

        System.assertEquals(1, summary.machineCount);
        System.assertEquals(1, summary.runningMachineCount);
        System.assertEquals(1, summary.activeAlertCount);
        System.assertEquals(1, summary.openRequestCount);
        System.assertEquals(1, summary.openWorkOrderCount);
        System.assertEquals(1, summary.ongoingDowntimeCount);
        System.assertEquals(1, machines.size());
        System.assertEquals('CONSOLE-MACHINE-01', machines[0].machineCode);
        System.assertEquals('Temperature', machines[0].latestSensorType);
        System.assertEquals(Date.today().addDays(30), machines[0].nextMaintenanceDate);
        System.assertEquals(1, alerts.size());
        System.assertNotEquals(null, alerts[0].requestName);
        System.assertEquals('New', alerts[0].requestStatus);
        System.assertEquals(1, workOrders.size());
        System.assertEquals('Console Test Technician', workOrders[0].technicianName);
        System.assertEquals('Draft', workOrders[0].status);
        System.assertEquals(1, summary.recentActivity.size());
    }
}
