# Epic C Permission Set Implementation Report

Project: Intelligent Real-Time Predictive Maintenance & Production Downtime Management System  
Org inspected: `MaintenanceOrg`  
Scope: three manufacturing Permission Sets for all nine custom objects. This report describes local source metadata only; no deployment or user assignment was performed.

## Combined CRUD matrix

`R` = Read, `C` = Create, `E` = Edit. No Permission Set grants Delete, View All Records, Modify All Records, or View All Fields. Permission Sets are additive and do not revoke permissions from profiles or other assigned sets.

| Object | Maintenance Manager | Maintenance Technician | Production Manager |
|---|---|---|---|
| `Downtime_Record__c` | Read/Create/Edit | Read/Create/Edit | Read/Create/Edit |
| `Machine__c` | Read/Create/Edit | Read | Read/Create/Edit |
| `Maintenance_Alert__c` | Read/Create/Edit | Read/Edit | Read/Edit |
| `Maintenance_Plan__c` | Read/Create/Edit | Read | Read/Create/Edit |
| `Maintenance_Request__c` | Read/Create/Edit | Read/Create/Edit | Read/Edit |
| `Production_Line__c` | Read/Create/Edit | Read | Read/Create/Edit |
| `Sensor_Reading__c` | Read | Read | Read |
| `Technician__c` | Read/Create/Edit | Read | Read |
| `Work_Order__c` | Read/Create/Edit | Read/Edit | Read/Create/Edit |

## Field-Level Security matrix

`R/E` = readable/editable; `R` = readable only; `?` = this set grants no FLS access. `Required*` means the field is schema-required (including Master-Detail): Salesforce does not allow required fields in Permission Set `fieldPermissions`; they are universally visible/editable at the FLS layer, while object CRUD still controls whether the user may create or edit records. The matrix lists all 103 custom field definitions.

| Object | Field Label | API Name | Type / Values | Manager | Technician | Production Manager |
|---|---|---|---|---|---|---|
| `Downtime_Record__c` | Affected Units | `Affected_Units__c` | Number(16,0) | R/E | R/E | R/E |
| `Downtime_Record__c` | Description | `Description__c` | LongTextArea(32768) | R/E | R/E | R/E |
| `Downtime_Record__c` | Downtime Duration Hours | `Downtime_Duration_Hours__c` | Number(18,2) | R | R | R |
| `Downtime_Record__c` | Downtime ID | `Downtime_ID__c` | Text(50) | R | ? | R |
| `Downtime_Record__c` | Downtime Reason | `Downtime_Reason__c` | Picklist | R/E | R/E | R/E |
| `Downtime_Record__c` | Downtime Type | `Downtime_Type__c` | Picklist | R/E | R/E | R/E |
| `Downtime_Record__c` | End Time | `End_Time__c` | DateTime | R/E | R/E | R/E |
| `Downtime_Record__c` | Production Loss | `Production_Loss__c` | Currency(16,2) | R | ? | R/E |
| `Downtime_Record__c` | Start Time | `Start_Time__c` | DateTime | Required* | Required* | Required* |
| `Downtime_Record__c` | Status | `Status__c` | Picklist | R/E | R/E | R/E |
| `Downtime_Record__c` | Work Order | `Work_Order__c` | Lookup | Required* | Required* | Required* |
| `Machine__c` | Installation Date | `Installation_Date__c` | Date | R/E | R | R/E |
| `Machine__c` | Last Maintenance Date | `Last_Maintenance_Date__c` | Date | R/E | R | R/E |
| `Machine__c` | Machine Code | `Machine_Code__c` | Text(30) | Required* | Required* | Required* |
| `Machine__c` | Machine Type | `Machine_Type__c` | Picklist | Required* | Required* | Required* |
| `Machine__c` | Manufacturer | `Manufacturer__c` | Text(100) | R/E | R | R/E |
| `Machine__c` | Model Number | `Model_Number__c` | Text(50) | R/E | R | R/E |
| `Machine__c` | Operating Hours | `Operating_Hours__c` | Number(12,2) | R/E | R | R/E |
| `Machine__c` | Production Line | `Production_Line__c` | Lookup | R/E | R | R/E |
| `Machine__c` | Status | `Status__c` | Picklist | Required* | Required* | Required* |
| `Maintenance_Alert__c` | Acknowledged By | `Acknowledged_By__c` | Lookup | R/E | R/E | R/E |
| `Maintenance_Alert__c` | Acknowledged Date | `Acknowledged_Date__c` | DateTime | R | R/E | R/E |
| `Maintenance_Alert__c` | Alert Age Hours | `Alert_Age_Hours__c` | Number(18,2) | R | R | R |
| `Maintenance_Alert__c` | Alert ID | `Alert_ID__c` | Text(50) | R | R | R |
| `Maintenance_Alert__c` | Alert Status | `Alert_Status__c` | Picklist | R/E | R/E | R/E |
| `Maintenance_Alert__c` | Alert Type | `Alert_Type__c` | Picklist | R/E | R | R |
| `Maintenance_Alert__c` | Description | `Description__c` | LongTextArea(32768) | R/E | R | R |
| `Maintenance_Alert__c` | Detected Date | `Detected_Date__c` | DateTime | Required* | Required* | Required* |
| `Maintenance_Alert__c` | Machine | `Machine__c` | Lookup | Required* | Required* | Required* |
| `Maintenance_Alert__c` | Resolution Notes | `Resolution_Notes__c` | LongTextArea(32768) | R/E | R/E | R/E |
| `Maintenance_Alert__c` | Sensor Reading | `Sensor_Reading__c` | Lookup | R | R | R |
| `Maintenance_Alert__c` | Severity | `Severity__c` | Picklist | R/E | R | R/E |
| `Maintenance_Plan__c` | Days Until Next Maintenance | `Days_Until_Next_Maintenance__c` | Number(18,0) | R | R | R |
| `Maintenance_Plan__c` | Estimated Cost | `Estimated_Cost__c` | Currency(16,2) | R/E | ? | R/E |
| `Maintenance_Plan__c` | Estimated Duration Hours | `Estimated_Duration_Hours__c` | Number(8,2) | R/E | R | R/E |
| `Maintenance_Plan__c` | Frequency | `Frequency__c` | Picklist | R/E | R | R/E |
| `Maintenance_Plan__c` | Instructions | `Instructions__c` | LongTextArea(32768) | R/E | R | R/E |
| `Maintenance_Plan__c` | Last Maintenance Date | `Last_Maintenance_Date__c` | Date | R | R | R/E |
| `Maintenance_Plan__c` | Machine | `Machine__c` | Lookup | Required* | Required* | Required* |
| `Maintenance_Plan__c` | Maintenance Plan ID | `Maintenance_Plan_ID__c` | Text(50) | R | ? | R |
| `Maintenance_Plan__c` | Next Maintenance Date | `Next_Maintenance_Date__c` | Date | Required* | Required* | Required* |
| `Maintenance_Plan__c` | Plan Type | `Plan_Type__c` | Picklist | R/E | R | R/E |
| `Maintenance_Plan__c` | Start Date | `Start_Date__c` | Date | Required* | Required* | Required* |
| `Maintenance_Plan__c` | Status | `Status__c` | Picklist | R/E | R | R/E |
| `Maintenance_Request__c` | Completed Date | `Completed_Date__c` | DateTime | R | R | R/E |
| `Maintenance_Request__c` | Estimated Cost | `Estimated_Cost__c` | Currency(16,2) | R/E | R | R/E |
| `Maintenance_Request__c` | Failure Category | `Failure_Category__c` | Picklist | R/E | R/E | R/E |
| `Maintenance_Request__c` | Machine | `Machine__c` | Lookup | Required* | Required* | Required* |
| `Maintenance_Request__c` | Maintenance Alert | `Maintenance_Alert__c` | Lookup | R/E | R/E | R |
| `Maintenance_Request__c` | Priority | `Priority__c` | Picklist | R/E | R/E | R/E |
| `Maintenance_Request__c` | Problem Description | `Problem_Description__c` | LongTextArea(32768) | R/E | R/E | R |
| `Maintenance_Request__c` | Request Date | `Request_Date__c` | DateTime | Required* | Required* | Required* |
| `Maintenance_Request__c` | Request ID | `Request_ID__c` | Text(50) | R/E | R | R |
| `Maintenance_Request__c` | Request Type | `Request_Type__c` | Picklist | R/E | R/E | R/E |
| `Maintenance_Request__c` | Requested By | `Requested_By__c` | Lookup | R/E | R/E | R |
| `Maintenance_Request__c` | Required By Date | `Required_By_Date__c` | Date | R/E | R/E | R/E |
| `Maintenance_Request__c` | Resolution Notes | `Resolution_Notes__c` | LongTextArea(32768) | R/E | R | R/E |
| `Maintenance_Request__c` | Status | `Status__c` | Picklist | R/E | R | R/E |
| `Production_Line__c` | Department | `Department__c` | Picklist | Required* | Required* | Required* |
| `Production_Line__c` | Description | `Description__c` | LongTextArea(500) | R/E | R | R/E |
| `Production_Line__c` | Installation Date | `Installation_Date__c` | Date | R | R | R/E |
| `Production_Line__c` | Line Code | `Line_Code__c` | Text(30) | Required* | Required* | Required* |
| `Production_Line__c` | Location | `Location__c` | Text(100) | R/E | R | R/E |
| `Production_Line__c` | Status | `Status__c` | Picklist | Required* | Required* | Required* |
| `Sensor_Reading__c` | Data Source | `Data_Source__c` | Picklist | R | R | R |
| `Sensor_Reading__c` | Machine | `Machine__c` | Lookup | Required* | Required* | Required* |
| `Sensor_Reading__c` | Maximum Threshold | `Maximum_Threshold__c` | Number(16,2) | Required* | Required* | Required* |
| `Sensor_Reading__c` | Minimum Threshold | `Minimum_Threshold__c` | Number(16,2) | Required* | Required* | Required* |
| `Sensor_Reading__c` | Reading ID | `Reading_ID__c` | Text(50) | R | R | R |
| `Sensor_Reading__c` | Reading Timestamp | `Reading_Timestamp__c` | DateTime | Required* | Required* | Required* |
| `Sensor_Reading__c` | Sensor Status | `Sensor_Status__c` | Text | R | R | R |
| `Sensor_Reading__c` | Sensor Type | `Sensor_Type__c` | Picklist | R | R | R |
| `Sensor_Reading__c` | Sensor Value | `Sensor_Value__c` | Number(16,2) | Required* | Required* | Required* |
| `Sensor_Reading__c` | Unit | `Unit__c` | Picklist | R | R | R |
| `Technician__c` | Active | `Active__c` | Checkbox | R/E | R | R |
| `Technician__c` | Availability Status | `Availability_Status__c` | Picklist | R/E | R | R |
| `Technician__c` | Certification | `Certification__c` | Text(255) | R/E | ? | R |
| `Technician__c` | Email | `Email__c` | Email | R/E | ? | R |
| `Technician__c` | Employment Type | `Employment_Type__c` | Picklist | R/E | ? | R |
| `Technician__c` | Experience Years | `Experience_Years__c` | Number(3,0) | R/E | R | R |
| `Technician__c` | Phone | `Phone__c` | Phone | R/E | ? | R |
| `Technician__c` | Salesforce User | `Salesforce_User__c` | Lookup | R/E | ? | R |
| `Technician__c` | Skills | `Skills__c` | LongTextArea(32768) | R/E | R | R |
| `Technician__c` | Specialization | `Specialization__c` | Picklist | R/E | R | R |
| `Technician__c` | Technician ID | `Technician_ID__c` | Text(50) | R | ? | R |
| `Technician__c` | Technician Name | `Technician_Name__c` | Text(100) | Required* | Required* | Required* |
| `Work_Order__c` | Actual Cost | `Actual_Cost__c` | Currency(16,2) | R | ? | R |
| `Work_Order__c` | Actual Duration Hours | `Actual_Duration_Hours__c` | Number(18,2) | R | R | R |
| `Work_Order__c` | Actual End | `Actual_End__c` | DateTime | R | R/E | R |
| `Work_Order__c` | Actual Start | `Actual_Start__c` | DateTime | R | R/E | R |
| `Work_Order__c` | Completion Notes | `Completion_Notes__c` | LongTextArea(32768) | R/E | R/E | R |
| `Work_Order__c` | Estimated Cost | `Estimated_Cost__c` | Currency(16,2) | R/E | ? | R/E |
| `Work_Order__c` | Machine | `Machine__c` | Lookup | Required* | Required* | Required* |
| `Work_Order__c` | Maintenance Request | `Maintenance_Request__c` | MasterDetail | Required* | Required* | Required* |
| `Work_Order__c` | Priority | `Priority__c` | Picklist | R/E | R | R/E |
| `Work_Order__c` | Scheduled End | `Scheduled_End__c` | DateTime | R/E | R | R/E |
| `Work_Order__c` | Scheduled Start | `Scheduled_Start__c` | DateTime | R/E | R | R/E |
| `Work_Order__c` | Status | `Status__c` | Picklist | R/E | R/E | R/E |
| `Work_Order__c` | Technician | `Technician__c` | Lookup | R/E | R | R/E |
| `Work_Order__c` | Work Description | `Work_Description__c` | LongTextArea(32768) | R/E | R | R/E |
| `Work_Order__c` | Work Order ID | `Work_Order_ID__c` | Text(50) | R | ? | R |
| `Work_Order__c` | Work Performed | `Work_Performed__c` | LongTextArea(32768) | R/E | R/E | R |
| `Work_Order__c` | Work Type | `Work_Type__c` | Picklist | R/E | R | R/E |

## Tab visibility matrix

All nine object tabs exist in MaintenanceOrg and are set to Visible in all three Permission Sets. Tab visibility does not grant record access.

| Tab | Manager | Technician | Production Manager |
|---|---|---|---|
| `Downtime_Record__c` | Visible | Visible | Visible |
| `Machine__c` | Visible | Visible | Visible |
| `Maintenance_Alert__c` | Visible | Visible | Visible |
| `Maintenance_Plan__c` | Visible | Visible | Visible |
| `Maintenance_Request__c` | Visible | Visible | Visible |
| `Production_Line__c` | Visible | Visible | Visible |
| `Sensor_Reading__c` | Visible | Visible | Visible |
| `Technician__c` | Visible | Visible | Visible |
| `Work_Order__c` | Visible | Visible | Visible |

## Manager missing-field analysis

The retrieved manager set contained 79 valid field grants. The first check-only validation showed why required fields must not be added as FLS entries. Salesforce rejected the required-field grant for `Production_Line__c.Department__c`; the same entry had been included in all three generated sets. Salesforce Metadata API documents that required fields cannot be retrieved or deployed in Permission Set field permissions. All 23 schema-required field entries (including the required Work Order Master-Detail) have therefore been removed. They remain universally visible/editable at the FLS layer, and CRUD permissions continue to govern record operations. [Salesforce PermissionSet Metadata API](https://developer.salesforce.com/docs/platform/api-metadata/references/meta-types/metadata-permissionset.html)

| Previously omitted manager field | Final handling |
|---|---|
| `Downtime_Record__c.Start_Time__c` | Schema-required; omit from Permission Set XML; FLS is universal. |
| `Downtime_Record__c.Work_Order__c` | Schema-required; omit from Permission Set XML; FLS is universal. |
| `Machine__c.Machine_Code__c` | Schema-required; omit from Permission Set XML; FLS is universal. |
| `Machine__c.Machine_Type__c` | Schema-required; omit from Permission Set XML; FLS is universal. |
| `Machine__c.Status__c` | Schema-required; omit from Permission Set XML; FLS is universal. |
| `Maintenance_Alert__c.Detected_Date__c` | Schema-required; omit from Permission Set XML; FLS is universal. |
| `Maintenance_Alert__c.Machine__c` | Schema-required; omit from Permission Set XML; FLS is universal. |
| `Maintenance_Plan__c.Machine__c` | Schema-required; omit from Permission Set XML; FLS is universal. |
| `Maintenance_Plan__c.Next_Maintenance_Date__c` | Schema-required; omit from Permission Set XML; FLS is universal. |
| `Maintenance_Plan__c.Start_Date__c` | Schema-required; omit from Permission Set XML; FLS is universal. |
| `Maintenance_Request__c.Machine__c` | Schema-required; omit from Permission Set XML; FLS is universal. |
| `Maintenance_Request__c.Request_Date__c` | Schema-required; omit from Permission Set XML; FLS is universal. |
| `Production_Line__c.Department__c` | Schema-required; omit from Permission Set XML; FLS is universal. |
| `Production_Line__c.Line_Code__c` | Schema-required; omit from Permission Set XML; FLS is universal. |
| `Production_Line__c.Status__c` | Schema-required; omit from Permission Set XML; FLS is universal. |
| `Sensor_Reading__c.Machine__c` | Schema-required; omit from Permission Set XML; FLS is universal. |
| `Sensor_Reading__c.Maximum_Threshold__c` | Schema-required; omit from Permission Set XML; FLS is universal. |
| `Sensor_Reading__c.Minimum_Threshold__c` | Schema-required; omit from Permission Set XML; FLS is universal. |
| `Sensor_Reading__c.Reading_Timestamp__c` | Schema-required; omit from Permission Set XML; FLS is universal. |
| `Sensor_Reading__c.Sensor_Value__c` | Schema-required; omit from Permission Set XML; FLS is universal. |
| `Technician__c.Technician_Name__c` | Schema-required; omit from Permission Set XML; FLS is universal. |
| `Work_Order__c.Machine__c` | Schema-required; omit from Permission Set XML; FLS is universal. |
| `Work_Order__c.Maintenance_Request__c` | Schema-required; omit from Permission Set XML; FLS is universal. |
| `Maintenance_Request__c.Status__c` | Added as R/E for manager lifecycle oversight. |

Final manager set has 80 FLS entries: the original 79 are preserved, plus `Maintenance_Request__c.Status__c`. It retains its existing CRUD and all nine Visible tab settings. Sensor Reading remains Read-only; its optional fields retain the existing FLS policy.

## Access design notes

- Technician: read-only asset, sensor, plan, and technician directory access; edit alert acknowledgement and resolution fields; create/edit requests and downtime records; edit execution status, actual start/end, work performed, and completion notes on Work Orders. Costs, integration IDs, and selected technician contact fields are not granted.
- Production Manager: manage production lines and machines; read telemetry; triage alerts and requests; schedule/assign Work Orders; manage plans and downtime. Actual Work Order execution fields remain read-only; external identifiers are read-only where not needed to create records.
- Required custom fields are not listed in `fieldPermissions`; their values can be entered where the associated Permission Set grants Create/Edit. The Machine and Production Line `Name` fields are Text but Salesforce describe marks them `permissionable=false`; object CRUD governs their use. Other object Name fields are Auto Number and generated.
- Formula fields are readable and non-editable. Audit/system fields such as CreatedDate, CreatedById, LastModifiedDate, LastModifiedById, and SystemModstamp are not granted for editing.
- Technician `Maintenance_Request__c.Status__c` is read-only to avoid approval/rejection authority. It has no default, and no manufacturing automation sets it; technician-created requests may have a blank Status until a manager updates it.
- Record-level sharing remains separate. Permission Sets alone do not constrain a technician to assigned Work Orders or their own requests; sharing/OWD should be reviewed before assignment.

## Automation inspection

- No local Flows, Apex triggers, or Apex classes exist in project source.
- The org Flow definitions were inspected from a temporary directory outside project source. `deleteflow` targets `department__c`; `Industry_flow` targets Account; `welcome_to_anits` is a screen flow; the Salesforce default report-export flow targets ReportEvent. None targets the nine manufacturing objects.
- Org trigger listing contains `AccountTrigger` and `StudentTrigger`; neither targets the manufacturing objects by name. No trigger source was retrieved into the project.
- Local manufacturing validation rules: `Minimum_Threshold_Cannot_Exceed_Maximum` (Sensor Reading), `Prevent_Invalid_Actual_Work_Dates` (Work Order), `Prevent_Invalid_Downtime_Dates` (Downtime Record), and `Prevent_Next_Maintenance_Before_Start` (Maintenance Plan). They validate values and do not supply missing defaults.

## Files changed

- Updated `force-app/main/default/permissionsets/Maintenance_Manager_Access.permissionset-meta.xml` additively: retained original 79 FLS grants and added manager Status access. No existing CRUD or tab settings changed.
- Created `force-app/main/default/permissionsets/Maintenance_Technician_Access.permissionset-meta.xml`.
- Created `force-app/main/default/permissionsets/Production_Manager_Access.permissionset-meta.xml`.
- Created this report. No object metadata, tabs, profiles, users, org configuration, or unrelated academic application metadata were modified.

## Validation results

- Initial check-only validation failed on `You cannot deploy to a required field: Production_Line__c.Department__c`; required-field FLS entries were removed from all sets.
- Final local XML and cross-reference validation: PASS (all three XML files parse; 9 object permissions and 9 visible tabs each; no duplicate or dangling field references; 23 required fields omitted from fieldPermissions; formula fields remain read-only).
- Final Salesforce CLI check-only validation: PASS, validation ID `0AfjV000007L7gnSAC`; 3 Permission Set components succeeded, 0 errors, 0 tests run with `RunRelevantTests`. The validation was check-only and made no org changes.
- An earlier default test-level validation was blocked by existing unrelated AccountTrigger/StudentTrigger code coverage (both 0%, org minimum 75%). `RunRelevantTests` completed successfully because this PermissionSet-only package has no relevant Apex tests.
