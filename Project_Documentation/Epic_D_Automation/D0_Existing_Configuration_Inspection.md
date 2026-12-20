# D0 – Epic D Metadata and Org Inspection

Project: Intelligent Real-Time Predictive Maintenance & Production Downtime Management System  
Target org: `MaintenanceOrg`  
Scope: local source inspection for nine objects, with prior read-only org inspection findings reused where noted.

## Object and field inventory

### Production Line (`Production_Line__c`)

Plural: Production Lines. Record name: Production Line Name (Text). Local sharing model: `Private`.

| Field API name | Label | Type / size | Required | Constraints / values / relationship / formula |
|---|---|---|---|---|
| `Department__c` | Department | Picklist | true | Values: Assembly, Packaging, Welding, Quality Inspection, Processing, Other |
| `Description__c` | Description | LongTextArea(500) | false |  |
| `Installation_Date__c` | Installation Date | Date | false |  |
| `Line_Code__c` | Line Code | Text(30) | true | Unique; External ID |
| `Location__c` | Location | Text(100) | false |  |
| `Status__c` | Status | Picklist | true | Values: Operational, Under Maintenance, Inactive; Default: Operational |

### Machine (`Machine__c`)

Plural: Machines. Record name: Machine Name (Text). Local sharing model: `Private`.

| Field API name | Label | Type / size | Required | Constraints / values / relationship / formula |
|---|---|---|---|---|
| `Installation_Date__c` | Installation Date | Date | false |  |
| `Last_Maintenance_Date__c` | Last Maintenance Date | Date | false |  |
| `Machine_Code__c` | Machine Code | Text(30) | true | Unique; External ID |
| `Machine_Type__c` | Machine Type | Picklist | true | Values: CNC, Conveyor, Robotic Arm, Hydraulic Press, Pump, Other |
| `Manufacturer__c` | Manufacturer | Text(100) | false |  |
| `Model_Number__c` | Model Number | Text(50) | false |  |
| `Operating_Hours__c` | Operating Hours | Number(12,2) | false | Default: 0 |
| `Production_Line__c` | Production Line | Lookup | false | Target: Production_Line__c |
| `Status__c` | Status | Picklist | true | Values: Operational, Under Maintenance, Stopped, Retired; Default: Operational |

### Sensor Reading (`Sensor_Reading__c`)

Plural: Sensor Readings. Record name: Sensor Reading Number (AutoNumber). Local sharing model: `Private`.

| Field API name | Label | Type / size | Required | Constraints / values / relationship / formula |
|---|---|---|---|---|
| `Data_Source__c` | Data Source | Picklist | false | Values: IoT Device, API, Manual Entry, Test Data |
| `Machine__c` | Machine | Lookup | true | Target: Machine__c |
| `Maximum_Threshold__c` | Maximum Threshold | Number(16,2) | true |  |
| `Minimum_Threshold__c` | Minimum Threshold | Number(16,2) | true |  |
| `Reading_ID__c` | Reading ID | Text(50) | false | Unique; External ID |
| `Reading_Timestamp__c` | Reading Timestamp | DateTime | true |  |
| `Sensor_Status__c` | Sensor Status | Text | false | Formula: IF(OR(ISBLANK(Minimum_Threshold__c), ISBLANK(Maximum_Threshold__c)), "Threshold Not Set", IF(OR(Sensor_Value__c < Minimum_Threshold__c, Sensor_Value__c > Maximum_Threshold__c), "Abnormal", "Normal")) |
| `Sensor_Type__c` | Sensor Type | Picklist | false | Values: Temperature, Vibration, Pressure, Humidity, Speed |
| `Sensor_Value__c` | Sensor Value | Number(16,2) | true |  |
| `Unit__c` | Unit | Picklist | false | Values: Celsius, mm/s, PSI, Percentage, RPM |

### Maintenance Alert (`Maintenance_Alert__c`)

Plural: Maintenance Alerts. Record name: Alert Number (AutoNumber). Local sharing model: `Private`.

| Field API name | Label | Type / size | Required | Constraints / values / relationship / formula |
|---|---|---|---|---|
| `Acknowledged_By__c` | Acknowledged By | Lookup | false | Target: User |
| `Acknowledged_Date__c` | Acknowledged Date | DateTime | false |  |
| `Alert_Age_Hours__c` | Alert Age Hours | Number(18,2) | false | Formula: IF(ISBLANK(Detected_Date__c), 0, (NOW() - Detected_Date__c) * 24) |
| `Alert_ID__c` | Alert ID | Text(50) | false | Unique; External ID |
| `Alert_Status__c` | Alert Status | Picklist | false | Values: New, Acknowledged, Under Investigation, Resolved, Closed |
| `Alert_Type__c` | Alert Type | Picklist | false | Values: High Temperature, Excessive Vibration, Low Pressure, High Pressure, Abnormal Speed, Other |
| `Description__c` | Description | LongTextArea(32768) | false |  |
| `Detected_Date__c` | Detected Date | DateTime | true |  |
| `Machine__c` | Machine | Lookup | true | Target: Machine__c |
| `Resolution_Notes__c` | Resolution Notes | LongTextArea(32768) | false |  |
| `Sensor_Reading__c` | Sensor Reading | Lookup | false | Target: Sensor_Reading__c |
| `Severity__c` | Severity | Picklist | false | Values: Low, Medium, High, Critical |

### Maintenance Request (`Maintenance_Request__c`)

Plural: Maintenance Requests. Record name: Request Number (AutoNumber). Local sharing model: `Private`.

| Field API name | Label | Type / size | Required | Constraints / values / relationship / formula |
|---|---|---|---|---|
| `Completed_Date__c` | Completed Date | DateTime | false |  |
| `Estimated_Cost__c` | Estimated Cost | Currency(16,2) | false |  |
| `Failure_Category__c` | Failure Category | Picklist | false | Values: Mechanical, Electrical, Hydraulic, Thermal, Software, Other |
| `Machine__c` | Machine | Lookup | true | Target: Machine__c |
| `Maintenance_Alert__c` | Maintenance Alert | Lookup | false | Target: Maintenance_Alert__c |
| `Priority__c` | Priority | Picklist | false | Values: Low, Medium, High, Critical |
| `Problem_Description__c` | Problem Description | LongTextArea(32768) | false |  |
| `Request_Date__c` | Request Date | DateTime | true |  |
| `Request_ID__c` | Request ID | Text(50) | false | Unique; External ID |
| `Request_Type__c` | Request Type | Picklist | false | Values: Corrective Maintenance, Preventive Maintenance, Inspection, Emergency Maintenance |
| `Requested_By__c` | Requested By | Lookup | false | Target: User |
| `Required_By_Date__c` | Required By Date | Date | false |  |
| `Resolution_Notes__c` | Resolution Notes | LongTextArea(32768) | false |  |
| `Status__c` | Status | Picklist | false | Values: New, Submitted, Approved, Rejected, In Progress, Completed, Cancelled |

### Technician (`Technician__c`)

Plural: Technicians. Record name: Technician Number (AutoNumber). Local sharing model: `Private`.

| Field API name | Label | Type / size | Required | Constraints / values / relationship / formula |
|---|---|---|---|---|
| `Active__c` | Active | Checkbox | false | Default: true |
| `Availability_Status__c` | Availability Status | Picklist | false | Values: Available, Assigned, On Leave, Unavailable |
| `Certification__c` | Certification | Text(255) | false |  |
| `Email__c` | Email | Email | false |  |
| `Employment_Type__c` | Employment Type | Picklist | false | Values: Full-Time, Part-Time, Contract |
| `Experience_Years__c` | Experience Years | Number(3,0) | false |  |
| `Phone__c` | Phone | Phone | false |  |
| `Salesforce_User__c` | Salesforce User | Lookup | false | Target: User |
| `Skills__c` | Skills | LongTextArea(32768) | false |  |
| `Specialization__c` | Specialization | Picklist | false | Values: Mechanical, Electrical, Hydraulic, Instrumentation, Software, General Maintenance |
| `Technician_ID__c` | Technician ID | Text(50) | false | Unique; External ID |
| `Technician_Name__c` | Technician Name | Text(100) | true |  |

### Work Order (`Work_Order__c`)

Plural: Work Orders. Record name: Work Order Number (AutoNumber). Local sharing model: `ControlledByParent`.

| Field API name | Label | Type / size | Required | Constraints / values / relationship / formula |
|---|---|---|---|---|
| `Actual_Cost__c` | Actual Cost | Currency(16,2) | false |  |
| `Actual_Duration_Hours__c` | Actual Duration Hours | Number(18,2) | false | Formula: IF(OR(ISBLANK(Actual_Start__c), ISBLANK(Actual_End__c)), 0, (Actual_End__c - Actual_Start__c) * 24) |
| `Actual_End__c` | Actual End | DateTime | false |  |
| `Actual_Start__c` | Actual Start | DateTime | false |  |
| `Completion_Notes__c` | Completion Notes | LongTextArea(32768) | false |  |
| `Estimated_Cost__c` | Estimated Cost | Currency(16,2) | false |  |
| `Machine__c` | Machine | Lookup | true | Target: Machine__c |
| `Maintenance_Request__c` | Maintenance Request | MasterDetail | false | Target: Maintenance_Request__c |
| `Priority__c` | Priority | Picklist | false | Values: Low, Medium, High, Critical |
| `Scheduled_End__c` | Scheduled End | DateTime | false |  |
| `Scheduled_Start__c` | Scheduled Start | DateTime | false |  |
| `Status__c` | Status | Picklist | false | Values: Draft, Scheduled, In Progress, On Hold, Completed, Cancelled |
| `Technician__c` | Technician | Lookup | false | Target: Technician__c |
| `Work_Description__c` | Work Description | LongTextArea(32768) | false |  |
| `Work_Order_ID__c` | Work Order ID | Text(50) | false | Unique; External ID |
| `Work_Performed__c` | Work Performed | LongTextArea(32768) | false |  |
| `Work_Type__c` | Work Type | Picklist | false | Values: Preventive, Corrective, Emergency, Inspection |

### Downtime Record (`Downtime_Record__c`)

Plural: Downtime Records. Record name: Downtime Record Number (AutoNumber). Local sharing model: `Private`.

| Field API name | Label | Type / size | Required | Constraints / values / relationship / formula |
|---|---|---|---|---|
| `Affected_Units__c` | Affected Units | Number(16,0) | false |  |
| `Description__c` | Description | LongTextArea(32768) | false |  |
| `Downtime_Duration_Hours__c` | Downtime Duration Hours | Number(18,2) | false | Formula: IF(ISBLANK(Start_Time__c), 0, (IF(ISBLANK(End_Time__c), NOW(), End_Time__c) - Start_Time__c) * 24) |
| `Downtime_ID__c` | Downtime ID | Text(50) | false | Unique; External ID |
| `Downtime_Reason__c` | Downtime Reason | Picklist | false | Values: Machine Breakdown, Preventive Maintenance, Electrical Failure, Mechanical Failure, Overheating, Operator Issue, Other |
| `Downtime_Type__c` | Downtime Type | Picklist | false | Values: Planned, Unplanned |
| `End_Time__c` | End Time | DateTime | false |  |
| `Production_Loss__c` | Production Loss | Currency(16,2) | false |  |
| `Start_Time__c` | Start Time | DateTime | true |  |
| `Status__c` | Status | Picklist | false | Values: Ongoing, Completed, Cancelled |
| `Work_Order__c` | Work Order | Lookup | true | Target: Work_Order__c |

### Maintenance Plan (`Maintenance_Plan__c`)

Plural: Maintenance Plans. Record name: Maintenance Plan Number (AutoNumber). Local sharing model: `Private`.

| Field API name | Label | Type / size | Required | Constraints / values / relationship / formula |
|---|---|---|---|---|
| `Days_Until_Next_Maintenance__c` | Days Until Next Maintenance | Number(18,0) | false | Formula: IF(ISBLANK(Next_Maintenance_Date__c), 0, Next_Maintenance_Date__c - TODAY()) |
| `Estimated_Cost__c` | Estimated Cost | Currency(16,2) | false |  |
| `Estimated_Duration_Hours__c` | Estimated Duration Hours | Number(8,2) | false |  |
| `Frequency__c` | Frequency | Picklist | false | Values: Daily, Weekly, Monthly, Quarterly, Half-Yearly, Yearly |
| `Instructions__c` | Instructions | LongTextArea(32768) | false |  |
| `Last_Maintenance_Date__c` | Last Maintenance Date | Date | false |  |
| `Machine__c` | Machine | Lookup | true | Target: Machine__c |
| `Maintenance_Plan_ID__c` | Maintenance Plan ID | Text(50) | false | Unique; External ID |
| `Next_Maintenance_Date__c` | Next Maintenance Date | Date | true |  |
| `Plan_Type__c` | Plan Type | Picklist | false | Values: Preventive Maintenance, Inspection, Lubrication, Calibration |
| `Start_Date__c` | Start Date | Date | true |  |
| `Status__c` | Status | Picklist | false | Values: Active, Paused, Completed, Cancelled |

## Existing validation rules

- `Downtime_Record__c.Prevent_Invalid_Downtime_Dates`: `AND(NOT(ISBLANK(Start_Time__c)), NOT(ISBLANK(End_Time__c)), End_Time__c < Start_Time__c)`. Error: Downtime End Time cannot be earlier than Start Time.
- `Maintenance_Plan__c.Prevent_Next_Maintenance_Before_Start`: `AND(NOT(ISBLANK(Start_Date__c)), NOT(ISBLANK(Next_Maintenance_Date__c)), Next_Maintenance_Date__c < Start_Date__c)`. Error: Next Maintenance Date cannot be earlier than the Maintenance Plan Start Date.
- `Sensor_Reading__c.Minimum_Threshold_Cannot_Exceed_Maximum`: `Minimum_Threshold__c > Maximum_Threshold__c`. Error: Minimum threshold cannot be greater than maximum threshold.
- `Work_Order__c.Prevent_Invalid_Actual_Work_Dates`: `AND(NOT(ISBLANK(Actual_Start__c)), NOT(ISBLANK(Actual_End__c)), Actual_End__c < Actual_Start__c)`. Error: Actual End must be later than or equal to Actual Start.
- `Work_Order__c.Prevent_Invalid_Scheduled_Work_Dates`: `AND(NOT(ISBLANK(Scheduled_Start__c)), NOT(ISBLANK(Scheduled_End__c)), Scheduled_End__c < Scheduled_Start__c)`. Error: Scheduled End must be later than or equal to Scheduled Start.
- `Work_Order__c.Prevent_Invalid_WO_Status_Transition`: restricts post-creation status transitions to the documented lifecycle; see D2 for the exact transition matrix.

## Automation and approval inventory

- At initial inspection, no local manufacturing Flow, Apex class, trigger, or Approval Process metadata was present. Epic D subsequently added three draft Flows and two validation rules; no Apex was added.
- Existing Epic C Permission Sets cover the nine manufacturing objects; no Permission Set or Profile changes are in scope.
- Prior org inspection found only unrelated Flows/triggers and no manufacturing automation; this result is reused rather than repeated.
- A read-only metadata listing returned no ApprovalProcess components. It listed one unrelated CustomNotificationType, `enablement_coaching_feedback_ready`; no manufacturing notification type was listed.
- Read-only UserRole query confirmed `Maintenance_Manager`, `Maintenance_Technician`, and `Production_Manager`. A query for active Maintenance Manager users returned zero records, so manager notification/approval routing is not currently staffed.
- The org is single-currency: read-only Connect Organization REST response reports `multiCurrency=false` and `defaultCurrencyIsoCode=USD`.

## Approval and cost field verification

- Org describes confirmed `Maintenance_Request__c.Estimated_Cost__c` and `Work_Order__c.Estimated_Cost__c` as Currency(16,2); `Downtime_Record__c.Production_Loss__c` also exists as a currency field. Maintenance Request Estimated Cost is the relevant field for high-cost request approval.
- `Work_Order__c.Scheduled_Start__c` and `Scheduled_End__c` are DateTime fields. `Downtime_Record__c.Downtime_Type__c` includes Planned and `Downtime_Duration_Hours__c` is calculated, but Downtime Record has no pending-approval status and its duration uses NOW() when End Time is blank.
- The Maintenance Manager role exists, but zero active users are assigned to it. The org has no ApprovalProcess metadata and no manufacturing Custom Notification Type; only an unrelated coaching notification type was listed.

## Relationships

- `Machine__c.Production_Line__c` Lookup → `Production_Line__c`.
- `Sensor_Reading__c.Machine__c` Lookup → `Machine__c`.
- `Maintenance_Alert__c.Machine__c` Lookup → `Machine__c`; `Sensor_Reading__c` optional Lookup → `Sensor_Reading__c`.
- `Maintenance_Request__c.Machine__c` required Lookup → `Machine__c`; `Maintenance_Alert__c` optional Lookup → `Maintenance_Alert__c`.
- `Work_Order__c.Maintenance_Request__c` Master-Detail → `Maintenance_Request__c`; `Machine__c` required Lookup; `Technician__c` optional Lookup.
- `Downtime_Record__c.Work_Order__c` required Lookup → `Work_Order__c`.
- `Maintenance_Plan__c.Machine__c` required Lookup → `Machine__c`.
- `Technician__c.Salesforce_User__c` optional Lookup → `User`.

## Limits

The approval listing is metadata discovery, not a runtime approval test. No business records or automation were executed during inspection. The generated Epic D source is documented separately; no Salesforce metadata was retrieved from the org into the project.
