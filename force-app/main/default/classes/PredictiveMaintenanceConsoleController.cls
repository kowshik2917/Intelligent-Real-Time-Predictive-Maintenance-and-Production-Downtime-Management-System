public with sharing class PredictiveMaintenanceConsoleController {
    private static void requireRead(Schema.SObjectType objectType, String label) {
        if (!objectType.getDescribe().isAccessible()) {
            throw new AuraHandledException('You do not have read access to ' + label + '.');
        }
    }

    private static AuraHandledException safeLoadError() {
        return new AuraHandledException(
            'The console could not load this section. Check object and field access, then try again.'
        );
    }

    @AuraEnabled(cacheable=true)
    public static DashboardSummary getDashboardSummary() {
        try {
            requireRead(Machine__c.SObjectType, 'Machines');
            requireRead(Maintenance_Alert__c.SObjectType, 'Maintenance Alerts');
            requireRead(Maintenance_Request__c.SObjectType, 'Maintenance Requests');
            requireRead(Work_Order__c.SObjectType, 'Work Orders');
            requireRead(Downtime_Record__c.SObjectType, 'Downtime Records');

            DashboardSummary result = new DashboardSummary();
            result.machineCount = 0;
            result.runningMachineCount = 0;
            result.maintenanceMachineCount = 0;
            for (AggregateResult row : [
                SELECT Status__c, COUNT(Id) cnt
                FROM Machine__c
                WITH USER_MODE
                GROUP BY Status__c
            ]) {
                Integer countForStatus = (Integer) row.get('cnt');
                result.machineCount += countForStatus;
                if ((String) row.get('Status__c') == 'Operational') {
                    result.runningMachineCount = countForStatus;
                } else if ((String) row.get('Status__c') == 'Under Maintenance') {
                    result.maintenanceMachineCount = countForStatus;
                }
            }

            result.activeAlertCount = [
                SELECT COUNT()
                FROM Maintenance_Alert__c
                WHERE Alert_Status__c NOT IN ('Resolved', 'Closed')
                WITH USER_MODE
            ];
            result.openRequestCount = [
                SELECT COUNT()
                FROM Maintenance_Request__c
                WHERE Status__c NOT IN ('Rejected', 'Completed', 'Cancelled')
                WITH USER_MODE
            ];
            result.openWorkOrderCount = [
                SELECT COUNT()
                FROM Work_Order__c
                WHERE Status__c NOT IN ('Completed', 'Cancelled')
                WITH USER_MODE
            ];

            result.ongoingDowntimeCount = [
                SELECT COUNT()
                FROM Downtime_Record__c
                WHERE Status__c = 'Ongoing'
                WITH USER_MODE
            ];
            AggregateResult downtime = [
                SELECT SUM(Downtime_Duration_Hours__c) totalHours
                FROM Downtime_Record__c
                WITH USER_MODE
            ];
            result.totalDowntimeHours = (Decimal) downtime.get('totalHours');

            requireRead(Work_Order__c.SObjectType, 'Work Orders');
            for (Work_Order__c workOrder : [
                SELECT Id, Name, Status__c, Work_Type__c, LastModifiedDate,
                       Machine__r.Name, Technician__r.Technician_Name__c
                FROM Work_Order__c
                WITH USER_MODE
                ORDER BY LastModifiedDate DESC
                LIMIT 6
            ]) {
                ActivityItem activity = new ActivityItem();
                activity.id = workOrder.Id;
                activity.name = workOrder.Name;
                activity.status = workOrder.Status__c;
                activity.workType = workOrder.Work_Type__c;
                activity.machineName = workOrder.Machine__r == null ? null : workOrder.Machine__r.Name;
                activity.technicianName = workOrder.Technician__r == null
                    ? null : workOrder.Technician__r.Technician_Name__c;
                activity.modifiedAt = workOrder.LastModifiedDate;
                result.recentActivity.add(activity);
            }
            return result;
        } catch (AuraHandledException e) {
            throw e;
        } catch (Exception e) {
            throw safeLoadError();
        }
    }

    @AuraEnabled(cacheable=true)
    public static List<MachineView> getMachines() {
        try {
            requireRead(Machine__c.SObjectType, 'Machines');
            requireRead(Sensor_Reading__c.SObjectType, 'Sensor Readings');
            requireRead(Maintenance_Plan__c.SObjectType, 'Maintenance Plans');
            List<MachineView> result = new List<MachineView>();
            for (Machine__c machine : [
                SELECT Id, Name, Machine_Code__c, Machine_Type__c, Status__c,
                       Production_Line__r.Name, Operating_Hours__c, Last_Maintenance_Date__c,
                       (SELECT Sensor_Type__c, Sensor_Value__c, Unit__c, Sensor_Status__c,
                               Reading_Timestamp__c
                        FROM Sensor_Readings__r
                        ORDER BY Reading_Timestamp__c DESC
                        LIMIT 1),
                       (SELECT Next_Maintenance_Date__c
                        FROM Maintenance_Plans__r
                        WHERE Status__c = 'Active'
                        ORDER BY Next_Maintenance_Date__c ASC
                        LIMIT 1)
                FROM Machine__c
                WITH USER_MODE
                ORDER BY Name
                LIMIT 200
            ]) {
                MachineView view = new MachineView();
                view.id = machine.Id;
                view.name = machine.Name;
                view.recordUrl = '/lightning/r/Machine__c/' + machine.Id + '/view';
                view.machineCode = machine.Machine_Code__c;
                view.machineType = machine.Machine_Type__c;
                view.status = machine.Status__c;
                view.productionLineName = machine.Production_Line__r == null
                    ? null : machine.Production_Line__r.Name;
                view.operatingHours = machine.Operating_Hours__c;
                view.lastMaintenanceDate = machine.Last_Maintenance_Date__c;
                List<Sensor_Reading__c> readings = machine.Sensor_Readings__r;
                if (!readings.isEmpty()) {
                    Sensor_Reading__c reading = readings[0];
                    view.latestSensorType = reading.Sensor_Type__c;
                    view.latestSensorValue = reading.Sensor_Value__c;
                    view.latestSensorUnit = reading.Unit__c;
                    view.latestSensorStatus = reading.Sensor_Status__c;
                    view.latestReadingAt = reading.Reading_Timestamp__c;
                }
                List<Maintenance_Plan__c> plans = machine.Maintenance_Plans__r;
                if (!plans.isEmpty()) {
                    view.nextMaintenanceDate = plans[0].Next_Maintenance_Date__c;
                }
                result.add(view);
            }
            return result;
        } catch (AuraHandledException e) {
            throw e;
        } catch (Exception e) {
            throw safeLoadError();
        }
    }

    @AuraEnabled(cacheable=true)
    public static List<AlertView> getAlerts() {
        try {
            requireRead(Maintenance_Alert__c.SObjectType, 'Maintenance Alerts');
            requireRead(Maintenance_Request__c.SObjectType, 'Maintenance Requests');
            List<Maintenance_Alert__c> alerts = [
                SELECT Id, Name, Alert_ID__c, Alert_Type__c, Severity__c, Alert_Status__c,
                       Description__c, Detected_Date__c, Alert_Age_Hours__c, Machine__r.Name
                FROM Maintenance_Alert__c
                WITH USER_MODE
                ORDER BY Detected_Date__c DESC
                LIMIT 200
            ];
            Set<Id> alertIds = new Map<Id, Maintenance_Alert__c>(alerts).keySet();
            Map<Id, Maintenance_Request__c> requestByAlert = new Map<Id, Maintenance_Request__c>();
            if (!alertIds.isEmpty()) {
                for (Maintenance_Request__c request : [
                    SELECT Id, Name, Status__c, Maintenance_Alert__c
                    FROM Maintenance_Request__c
                    WHERE Maintenance_Alert__c IN :alertIds
                    WITH USER_MODE
                    ORDER BY CreatedDate DESC
                ]) {
                    if (!requestByAlert.containsKey(request.Maintenance_Alert__c)) {
                        requestByAlert.put(request.Maintenance_Alert__c, request);
                    }
                }
            }
            List<AlertView> result = new List<AlertView>();
            for (Maintenance_Alert__c alert : alerts) {
                AlertView view = new AlertView();
                view.id = alert.Id;
                view.name = alert.Name;
                view.recordUrl = '/lightning/r/Maintenance_Alert__c/' + alert.Id + '/view';
                view.alertId = alert.Alert_ID__c;
                view.alertType = alert.Alert_Type__c;
                view.severity = alert.Severity__c;
                view.status = alert.Alert_Status__c;
                view.description = alert.Description__c;
                view.detectedDate = alert.Detected_Date__c;
                view.ageHours = alert.Alert_Age_Hours__c;
                view.machineName = alert.Machine__r == null ? null : alert.Machine__r.Name;
                Maintenance_Request__c request = requestByAlert.get(alert.Id);
                if (request != null) {
                    view.requestName = request.Name;
                    view.requestStatus = request.Status__c;
                    view.requestUrl = '/lightning/r/Maintenance_Request__c/' + request.Id + '/view';
                }
                result.add(view);
            }
            return result;
        } catch (AuraHandledException e) {
            throw e;
        } catch (Exception e) {
            throw safeLoadError();
        }
    }

    @AuraEnabled(cacheable=true)
    public static List<WorkOrderView> getWorkOrders() {
        try {
            requireRead(Work_Order__c.SObjectType, 'Work Orders');
            List<WorkOrderView> result = new List<WorkOrderView>();
            for (Work_Order__c workOrder : [
                SELECT Id, Name, Work_Order_ID__c, Work_Type__c, Status__c, Priority__c,
                       Machine__r.Name, Technician__r.Technician_Name__c,
                       Scheduled_Start__c, Scheduled_End__c, Actual_Start__c, Actual_End__c,
                       Completion_Notes__c, Work_Performed__c
                FROM Work_Order__c
                WITH USER_MODE
                ORDER BY LastModifiedDate DESC
                LIMIT 200
            ]) {
                WorkOrderView view = new WorkOrderView();
                view.id = workOrder.Id;
                view.name = workOrder.Name;
                view.recordUrl = '/lightning/r/Work_Order__c/' + workOrder.Id + '/view';
                view.workOrderId = workOrder.Work_Order_ID__c;
                view.workType = workOrder.Work_Type__c;
                view.status = workOrder.Status__c;
                view.priority = workOrder.Priority__c;
                view.machineName = workOrder.Machine__r == null ? null : workOrder.Machine__r.Name;
                view.technicianName = workOrder.Technician__r == null
                    ? null : workOrder.Technician__r.Technician_Name__c;
                view.scheduledStart = workOrder.Scheduled_Start__c;
                view.scheduledEnd = workOrder.Scheduled_End__c;
                view.actualStart = workOrder.Actual_Start__c;
                view.actualEnd = workOrder.Actual_End__c;
                view.completionNotes = shorten(workOrder.Completion_Notes__c);
                view.workPerformed = shorten(workOrder.Work_Performed__c);
                result.add(view);
            }
            return result;
        } catch (AuraHandledException e) {
            throw e;
        } catch (Exception e) {
            throw safeLoadError();
        }
    }

    private static String shorten(String value) {
        if (String.isBlank(value) || value.length() <= 240) {
            return value;
        }
        return value.substring(0, 237) + '...';
    }

    public class DashboardSummary {
        @AuraEnabled public Integer machineCount { get; set; }
        @AuraEnabled public Integer runningMachineCount { get; set; }
        @AuraEnabled public Integer maintenanceMachineCount { get; set; }
        @AuraEnabled public Integer activeAlertCount { get; set; }
        @AuraEnabled public Integer openRequestCount { get; set; }
        @AuraEnabled public Integer openWorkOrderCount { get; set; }
        @AuraEnabled public Integer ongoingDowntimeCount { get; set; }
        @AuraEnabled public Decimal totalDowntimeHours { get; set; }
        @AuraEnabled public List<ActivityItem> recentActivity { get; set; }
        public DashboardSummary() { recentActivity = new List<ActivityItem>(); }
    }

    public class ActivityItem {
        @AuraEnabled public Id id { get; set; }
        @AuraEnabled public String name { get; set; }
        @AuraEnabled public String status { get; set; }
        @AuraEnabled public String workType { get; set; }
        @AuraEnabled public String machineName { get; set; }
        @AuraEnabled public String technicianName { get; set; }
        @AuraEnabled public Datetime modifiedAt { get; set; }
    }

    public class MachineView {
        @AuraEnabled public Id id { get; set; }
        @AuraEnabled public String recordUrl { get; set; }
        @AuraEnabled public String name { get; set; }
        @AuraEnabled public String machineCode { get; set; }
        @AuraEnabled public String machineType { get; set; }
        @AuraEnabled public String status { get; set; }
        @AuraEnabled public String productionLineName { get; set; }
        @AuraEnabled public Decimal operatingHours { get; set; }
        @AuraEnabled public Date lastMaintenanceDate { get; set; }
        @AuraEnabled public String latestSensorType { get; set; }
        @AuraEnabled public Decimal latestSensorValue { get; set; }
        @AuraEnabled public String latestSensorUnit { get; set; }
        @AuraEnabled public String latestSensorStatus { get; set; }
        @AuraEnabled public Datetime latestReadingAt { get; set; }
        @AuraEnabled public Date nextMaintenanceDate { get; set; }
    }

    public class AlertView {
        @AuraEnabled public Id id { get; set; }
        @AuraEnabled public String recordUrl { get; set; }
        @AuraEnabled public String name { get; set; }
        @AuraEnabled public String alertId { get; set; }
        @AuraEnabled public String alertType { get; set; }
        @AuraEnabled public String severity { get; set; }
        @AuraEnabled public String status { get; set; }
        @AuraEnabled public String description { get; set; }
        @AuraEnabled public Datetime detectedDate { get; set; }
        @AuraEnabled public Decimal ageHours { get; set; }
        @AuraEnabled public String machineName { get; set; }
        @AuraEnabled public String requestName { get; set; }
        @AuraEnabled public String requestStatus { get; set; }
        @AuraEnabled public String requestUrl { get; set; }
    }

    public class WorkOrderView {
        @AuraEnabled public Id id { get; set; }
        @AuraEnabled public String recordUrl { get; set; }
        @AuraEnabled public String name { get; set; }
        @AuraEnabled public String workOrderId { get; set; }
        @AuraEnabled public String workType { get; set; }
        @AuraEnabled public String status { get; set; }
        @AuraEnabled public String priority { get; set; }
        @AuraEnabled public String machineName { get; set; }
        @AuraEnabled public String technicianName { get; set; }
        @AuraEnabled public Datetime scheduledStart { get; set; }
        @AuraEnabled public Datetime scheduledEnd { get; set; }
        @AuraEnabled public Datetime actualStart { get; set; }
        @AuraEnabled public Datetime actualEnd { get; set; }
        @AuraEnabled public String completionNotes { get; set; }
        @AuraEnabled public String workPerformed { get; set; }
    }
}
