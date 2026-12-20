# Maintenance Plan

## Object purpose and business justification

`Maintenance_Plan__c` defines recurring maintenance activities for a specific machine. It records the activity type, recurrence frequency, effective and upcoming dates, estimated time and cost, and procedures. This supports consistent preventive maintenance scheduling and helps identify overdue work.

## Object configuration

| Property | Value |
| --- | --- |
| Label | Maintenance Plan |
| Plural label | Maintenance Plans |
| API name | `Maintenance_Plan__c` |
| Record name | Maintenance Plan Number |
| Record name type | Auto Number |
| Display format | `MP-{00000}` |

## Field data dictionary

| Label | API name | Type and configuration | Purpose |
| --- | --- | --- | --- |
| Maintenance Plan ID | `Maintenance_Plan_ID__c` | Text(50), Unique, External ID | External system identifier for the plan. |
| Machine | `Machine__c` | Required Lookup to `Machine__c`, Restrict delete | Identifies the machine covered by the plan. |
| Plan Type | `Plan_Type__c` | Picklist: Preventive Maintenance, Inspection, Lubrication, Calibration | Identifies the planned maintenance activity. |
| Frequency | `Frequency__c` | Picklist: Daily, Weekly, Monthly, Quarterly, Half-Yearly, Yearly | Defines how often maintenance should recur. |
| Start Date | `Start_Date__c` | Required Date | Date when the plan becomes effective. |
| Last Maintenance Date | `Last_Maintenance_Date__c` | Date | Date maintenance was most recently performed. |
| Next Maintenance Date | `Next_Maintenance_Date__c` | Required Date | Schedules the next maintenance activity. |
| Estimated Duration Hours | `Estimated_Duration_Hours__c` | Number(8,2) | Estimated time required for maintenance. |
| Estimated Cost | `Estimated_Cost__c` | Currency(16,2) | Estimated maintenance expense. |
| Status | `Status__c` | Picklist: Active, Paused, Completed, Cancelled | Tracks the plan lifecycle. |
| Instructions | `Instructions__c` | Long Text Area(32,768), 3 visible lines | Stores procedures and maintenance instructions. |
| Days Until Next Maintenance | `Days_Until_Next_Maintenance__c` | Formula(Number), scale 0 | Calculates days until the next scheduled date. Negative values indicate overdue maintenance. |

## Relationship

Each Maintenance Plan has one required Lookup to `Machine__c`; a Machine can have multiple Maintenance Plans. The Restrict delete behavior prevents deleting a Machine while plans reference it. No relationship to Work Order or Maintenance Request is defined.

## Formula explanation

`Days_Until_Next_Maintenance__c` returns zero when Next Maintenance Date is blank. Otherwise, it subtracts today’s date from the next maintenance date. Positive values mean days remain; zero means the date is today; negative values mean the plan is overdue. The field is a formula, so Salesforce calculates the value rather than storing a manually entered number.

## Validation rule

**Rule:** `Prevent_Next_Maintenance_Before_Start`

The rule prevents saving when both dates are populated and Next Maintenance Date is earlier than Start Date. Its error message is “Next Maintenance Date cannot be earlier than the Maintenance Plan Start Date.” and appears on Next Maintenance Date.
