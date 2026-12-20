# Epic A Complete Entity Relationship Diagram

The diagram below is derived from the nine custom object XML definitions and their field metadata. The entity aliases show each object label and its exact Salesforce API name. The referenced standard `User` object is shown because three actual Lookup fields target it; it is not a tenth custom object.

[Mermaid source](Epic_A_Complete_ERD.mmd) | [Relationship inventory](Epic_A_Relationship_Inventory.md) | [Validation report](Epic_A_ERD_Validation_Report.md)

```mermaid
erDiagram
    direction TB

    %% Core asset and sensor relationships
    Production_Line__c |o..o{ Machine__c : "Lookup optional: Machine__c.Production_Line__c"
    Machine__c ||..o{ Sensor_Reading__c : "Lookup required: Sensor_Reading__c.Machine__c; Restrict"
    Machine__c ||..o{ Maintenance_Alert__c : "Lookup required: Maintenance_Alert__c.Machine__c; Restrict"
    Sensor_Reading__c |o..o{ Maintenance_Alert__c : "Lookup optional: Maintenance_Alert__c.Sensor_Reading__c; SetNull"
    Machine__c ||..o{ Maintenance_Request__c : "Lookup required: Maintenance_Request__c.Machine__c; Restrict"
    Maintenance_Alert__c |o..o{ Maintenance_Request__c : "Lookup optional: Maintenance_Request__c.Maintenance_Alert__c; SetNull"

    %% Request, technician, and work execution relationships
    User |o..o{ Maintenance_Alert__c : "Lookup optional: Maintenance_Alert__c.Acknowledged_By__c"
    User |o..o{ Maintenance_Request__c : "Lookup optional: Maintenance_Request__c.Requested_By__c"
    Maintenance_Request__c ||--o{ Work_Order__c : "Master-Detail required: Work_Order__c.Maintenance_Request__c; cascade"
    Machine__c ||..o{ Work_Order__c : "Lookup required: Work_Order__c.Machine__c; Restrict"
    Technician__c |o..o{ Work_Order__c : "Lookup optional: Work_Order__c.Technician__c; SetNull"
    User |o..o{ Technician__c : "Lookup optional: Technician__c.Salesforce_User__c"

    %% Downtime and recurring maintenance
    Work_Order__c ||..o{ Downtime_Record__c : "Lookup required: Downtime_Record__c.Work_Order__c; Restrict"
    Machine__c ||..o{ Maintenance_Plan__c : "Lookup required: Maintenance_Plan__c.Machine__c; Restrict"

    Production_Line__c["Production Line | Production_Line__c"] {
        string Id PK "Implicit Salesforce record ID"
        string Name "Record name: Production Line Name; Text(80)"
        string Line_Code__c UK "Line Code; Text(30); required; External ID"
        string Description__c "Description; LongTextArea(500)"
        string Location__c "Location; Text(100)"
        string Department__c "Department; required picklist: Assembly, Packaging, Welding, Quality Inspection, Processing, Other"
        string Status__c "Status; required picklist: Operational, Under Maintenance, Inactive"
        date Installation_Date__c "Installation Date"
    }

    Machine__c["Machine | Machine__c"] {
        string Id PK "Implicit Salesforce record ID"
        string Name "Record name: Machine Name; Text(80)"
        string Machine_Code__c UK "Machine Code; Text(30); required; External ID"
        string Machine_Type__c "Machine Type; required picklist: CNC, Conveyor, Robotic Arm, Hydraulic Press, Pump, Other"
        string Production_Line__c FK "Production Line; optional Lookup; delete behavior omitted (default SetNull)"
        string Manufacturer__c "Manufacturer; Text(100)"
        string Model_Number__c "Model Number; Text(50)"
        date Installation_Date__c "Installation Date"
        string Status__c "Status; required picklist: Operational, Under Maintenance, Stopped, Retired"
        decimal Operating_Hours__c "Operating Hours; Number(12,2); default 0"
        date Last_Maintenance_Date__c "Last Maintenance Date"
    }

    Sensor_Reading__c["Sensor Reading | Sensor_Reading__c"] {
        string Id PK "Implicit Salesforce record ID"
        string Name "Record name: Sensor Reading Number; Auto Number SR-{00000}"
        string Reading_ID__c UK "Reading ID; Text(50); External ID; not required"
        string Machine__c FK "Machine; required Lookup; Restrict"
        string Sensor_Type__c "Sensor Type; picklist: Temperature, Vibration, Pressure, Humidity, Speed"
        decimal Sensor_Value__c "Sensor Value; required Number(16,2)"
        string Unit__c "Unit; picklist: Celsius, mm/s, PSI, Percentage, RPM"
        datetime Reading_Timestamp__c "Reading Timestamp; required"
        decimal Minimum_Threshold__c "Minimum Threshold; required Number(16,2)"
        decimal Maximum_Threshold__c "Maximum Threshold; required Number(16,2)"
        string Data_Source__c "Data Source; picklist: IoT Device, API, Manual Entry, Test Data"
        string Sensor_Status__c "Sensor Status; Formula(Text)"
    }

    Maintenance_Alert__c["Maintenance Alert | Maintenance_Alert__c"] {
        string Id PK "Implicit Salesforce record ID"
        string Name "Record name: Alert Number; Auto Number MA-{00000}"
        string Alert_ID__c UK "Alert ID; Text(50); External ID"
        string Machine__c FK "Machine; required Lookup; Restrict"
        string Sensor_Reading__c FK "Sensor Reading; optional Lookup; SetNull"
        string Alert_Type__c "Alert Type; picklist: High Temperature, Excessive Vibration, Low Pressure, High Pressure, Abnormal Speed, Other"
        string Severity__c "Severity; picklist: Low, Medium, High, Critical"
        string Description__c "Description; LongTextArea(32768)"
        datetime Detected_Date__c "Detected Date; required"
        string Alert_Status__c "Alert Status; picklist: New, Acknowledged, Under Investigation, Resolved, Closed"
        string Acknowledged_By__c FK "Acknowledged By; optional Lookup(User)"
        datetime Acknowledged_Date__c "Acknowledged Date"
        string Resolution_Notes__c "Resolution Notes; LongTextArea(32768)"
        decimal Alert_Age_Hours__c "Alert Age Hours; Formula(Number,18,2)"
    }

    Maintenance_Request__c["Maintenance Request | Maintenance_Request__c"] {
        string Id PK "Implicit Salesforce record ID"
        string Name "Record name: Request Number; Auto Number MR-{00000}"
        string Request_ID__c UK "Request ID; Text(50); External ID"
        string Machine__c FK "Machine; required Lookup; Restrict"
        string Maintenance_Alert__c FK "Maintenance Alert; optional Lookup; SetNull"
        string Request_Type__c "Request Type; picklist: Corrective Maintenance, Preventive Maintenance, Inspection, Emergency Maintenance"
        string Priority__c "Priority; picklist: Low, Medium, High, Critical"
        string Status__c "Status; picklist: New, Submitted, Approved, Rejected, In Progress, Completed, Cancelled"
        datetime Request_Date__c "Request Date; required"
        date Required_By_Date__c "Required By Date"
        string Requested_By__c FK "Requested By; optional Lookup(User)"
        string Problem_Description__c "Problem Description; LongTextArea(32768)"
        string Failure_Category__c "Failure Category; picklist: Mechanical, Electrical, Hydraulic, Thermal, Software, Other"
        decimal Estimated_Cost__c "Estimated Cost; Currency(16,2)"
        datetime Completed_Date__c "Completed Date"
        string Resolution_Notes__c "Resolution Notes; LongTextArea(32768)"
    }

    Technician__c["Technician | Technician__c"] {
        string Id PK "Implicit Salesforce record ID"
        string Name "Record name: Technician Number; Auto Number TECH-{00000}"
        string Technician_ID__c UK "Technician ID; Text(50); External ID"
        string Technician_Name__c "Technician Name; required Text(100)"
        string Email__c "Email"
        string Phone__c "Phone"
        string Specialization__c "Specialization; picklist: Mechanical, Electrical, Hydraulic, Instrumentation, Software, General Maintenance"
        string Skills__c "Skills; LongTextArea(32768)"
        int Experience_Years__c "Experience Years; Number(3,0)"
        string Availability_Status__c "Availability Status; picklist: Available, Assigned, On Leave, Unavailable"
        string Employment_Type__c "Employment Type; picklist: Full-Time, Part-Time, Contract"
        string Certification__c "Certification; Text(255)"
        boolean Active__c "Active; Checkbox; default true"
        string Salesforce_User__c FK "Salesforce User; optional Lookup(User)"
    }

    Work_Order__c["Work Order | Work_Order__c"] {
        string Id PK "Implicit Salesforce record ID"
        string Name "Record name: Work Order Number; Auto Number WO-{00000}"
        string Work_Order_ID__c UK "Work Order ID; Text(50); External ID"
        string Maintenance_Request__c FK "Maintenance Request; required Master-Detail; parent delete cascades"
        string Machine__c FK "Machine; required Lookup; Restrict"
        string Technician__c FK "Technician; optional Lookup; SetNull"
        string Work_Type__c "Work Type; picklist: Preventive, Corrective, Emergency, Inspection"
        string Status__c "Status; picklist: Draft, Scheduled, In Progress, On Hold, Completed, Cancelled"
        string Priority__c "Priority; picklist: Low, Medium, High, Critical"
        datetime Scheduled_Start__c "Scheduled Start"
        datetime Scheduled_End__c "Scheduled End"
        datetime Actual_Start__c "Actual Start"
        datetime Actual_End__c "Actual End"
        decimal Estimated_Cost__c "Estimated Cost; Currency(16,2)"
        decimal Actual_Cost__c "Actual Cost; Currency(16,2)"
        string Work_Description__c "Work Description; LongTextArea(32768)"
        string Work_Performed__c "Work Performed; LongTextArea(32768)"
        string Completion_Notes__c "Completion Notes; LongTextArea(32768)"
        decimal Actual_Duration_Hours__c "Actual Duration Hours; Formula(Number,18,2)"
    }

    Downtime_Record__c["Downtime Record | Downtime_Record__c"] {
        string Id PK "Implicit Salesforce record ID"
        string Name "Record name: Downtime Record Number; Auto Number DT-{00000}"
        string Downtime_ID__c UK "Downtime ID; Text(50); External ID"
        string Work_Order__c FK "Work Order; required Lookup; Restrict"
        string Downtime_Type__c "Downtime Type; picklist: Planned, Unplanned"
        string Downtime_Reason__c "Downtime Reason; picklist: Machine Breakdown, Preventive Maintenance, Electrical Failure, Mechanical Failure, Overheating, Operator Issue, Other"
        datetime Start_Time__c "Start Time; required"
        datetime End_Time__c "End Time"
        decimal Downtime_Duration_Hours__c "Downtime Duration Hours; Formula(Number,18,2)"
        decimal Production_Loss__c "Production Loss; Currency(16,2)"
        int Affected_Units__c "Affected Units; Number(16,0)"
        string Description__c "Description; LongTextArea(32768)"
        string Status__c "Status; picklist: Ongoing, Completed, Cancelled"
    }

    Maintenance_Plan__c["Maintenance Plan | Maintenance_Plan__c"] {
        string Id PK "Implicit Salesforce record ID"
        string Name "Record name: Maintenance Plan Number; Auto Number MP-{00000}"
        string Maintenance_Plan_ID__c UK "Maintenance Plan ID; Text(50); External ID"
        string Machine__c FK "Machine; required Lookup; Restrict"
        string Plan_Type__c "Plan Type; picklist: Preventive Maintenance, Inspection, Lubrication, Calibration"
        string Frequency__c "Frequency; picklist: Daily, Weekly, Monthly, Quarterly, Half-Yearly, Yearly"
        date Start_Date__c "Start Date; required"
        date Last_Maintenance_Date__c "Last Maintenance Date"
        date Next_Maintenance_Date__c "Next Maintenance Date; required"
        decimal Estimated_Duration_Hours__c "Estimated Duration Hours; Number(8,2)"
        decimal Estimated_Cost__c "Estimated Cost; Currency(16,2)"
        string Status__c "Status; picklist: Active, Paused, Completed, Cancelled"
        string Instructions__c "Instructions; LongTextArea(32768)"
        int Days_Until_Next_Maintenance__c "Days Until Next Maintenance; Formula(Number,18,0)"
    }

    User["User | Standard Salesforce object"] {
        string Id PK "Standard Salesforce record ID; target is declared as referenceTo User"
    }
```

## Legend

- `Id PK` is Salesforce's implicit platform record identifier. It is not a custom field defined in the local field XML.
- `Name` is the record-name field configured by each object's `<nameField>` metadata. Its comment identifies Text or Auto Number settings and format.
- `FK` marks a relationship field. `UK` marks a field whose XML has `unique=true`; External ID status and field constraints are noted in its comment.
- Dashed lines represent non-identifying Lookup relationships. Solid lines represent the identifying Master-Detail relationship. Relationship labels include the child field API name and type.
- At a parent end, `||` means each child requires exactly one parent; `|o` means the child may have zero or one parent. At a child end, `o{` means a parent may have zero or more children.
- Every edge is one-to-many based on a field declared on the child object. Required/optional describes each child record's parent field, not whether the parent has children.
- Explicit lookup deletion settings are shown as Restrict or SetNull. Where `deleteConstraint` is absent in XML, the diagram and inventory identify the Salesforce default SetNull behavior. [Salesforce CustomField Metadata API reference](https://developer.salesforce.com/docs/platform/api-metadata/references/meta-types/metadata-customfield.html)

## Relationship overview

- A Machine can be associated with a Production Line through the optional `Machine__c.Production_Line__c` Lookup. A Machine can also have many Sensor Readings, Maintenance Alerts, Maintenance Requests, Work Orders, and Maintenance Plans through their declared Machine fields.
- A Maintenance Alert can optionally reference a Sensor Reading. A Maintenance Request can optionally reference a Maintenance Alert and must reference a Machine.
- A Work Order must belong to one Maintenance Request through the only Master-Detail relationship found. It also has a separate required Machine Lookup and an optional Technician Lookup. A Downtime Record must reference one Work Order.
- Maintenance Alert acknowledgments, Maintenance Request submissions, and Technician profiles can optionally reference User through `Acknowledged_By__c`, `Requested_By__c`, and `Salesforce_User__c` respectively.
- There is no direct Technician relationship on Maintenance Request. `Requested_By__c` points to User, not Technician.

## Formula fields

The formula fields identified in metadata are:

| Object and field | Return type | Formula from field metadata |
| --- | --- | --- |
| `Sensor_Reading__c.Sensor_Status__c` | Text | `IF(OR(ISBLANK(Minimum_Threshold__c), ISBLANK(Maximum_Threshold__c)), "Threshold Not Set", IF(OR(Sensor_Value__c < Minimum_Threshold__c, Sensor_Value__c > Maximum_Threshold__c), "Abnormal", "Normal"))` |
| `Maintenance_Alert__c.Alert_Age_Hours__c` | Number(18,2) | `IF(ISBLANK(Detected_Date__c), 0, (NOW() - Detected_Date__c) * 24)` |
| `Work_Order__c.Actual_Duration_Hours__c` | Number(18,2) | `IF(OR(ISBLANK(Actual_Start__c), ISBLANK(Actual_End__c)), 0, (Actual_End__c - Actual_Start__c) * 24)` |
| `Downtime_Record__c.Downtime_Duration_Hours__c` | Number(18,2) | `IF(ISBLANK(Start_Time__c), 0, (IF(ISBLANK(End_Time__c), NOW(), End_Time__c) - Start_Time__c) * 24)` |
| `Maintenance_Plan__c.Days_Until_Next_Maintenance__c` | Number(18,0) | `IF(ISBLANK(Next_Maintenance_Date__c), 0, Next_Maintenance_Date__c - TODAY())` |

## Data consistency note

`Work_Order__c` has both a required Machine Lookup and a Master-Detail to Maintenance Request. Maintenance Request also has a required Machine Lookup. The metadata does not enforce that the Work Order's Machine matches its parent's Machine, so records could reference different machines unless an additional validation mechanism is added later.

The Maintenance Request to Work Order Master-Detail relationship also means deleting a Maintenance Request cascades to its Work Orders, as declared by Master-Detail semantics. No relationship type has been inferred or changed for this ERD.
