# Downtime Record

## Object purpose and business justification

`Downtime_Record__c` records a planned or unplanned interval when a machine is unavailable for production. Each record is associated with a Work Order so downtime can be traced to the maintenance activity addressing it. Duration, production loss, and affected units provide operational and financial impact details.

## Object configuration

| Property | Value |
| --- | --- |
| Label | Downtime Record |
| Plural label | Downtime Records |
| API name | `Downtime_Record__c` |
| Record name | Downtime Record Number |
| Record name type | Auto Number |
| Display format | `DT-{00000}` |

## Field data dictionary

| Label | API name | Type and configuration | Purpose |
| --- | --- | --- | --- |
| Downtime ID | `Downtime_ID__c` | Text(50), Unique, External ID | Identifier used by external systems. |
| Work Order | `Work_Order__c` | Required Lookup to `Work_Order__c`, Restrict delete | Connects the downtime record to its work order. |
| Downtime Type | `Downtime_Type__c` | Picklist: Planned, Unplanned | Distinguishes planned downtime from unexpected downtime. |
| Downtime Reason | `Downtime_Reason__c` | Picklist: Machine Breakdown, Preventive Maintenance, Electrical Failure, Mechanical Failure, Overheating, Operator Issue, Other | Captures the primary cause. |
| Start Time | `Start_Time__c` | Required DateTime | Records when downtime begins. |
| End Time | `End_Time__c` | Optional DateTime | Records when downtime ends; blank means it is ongoing. |
| Downtime Duration Hours | `Downtime_Duration_Hours__c` | Formula(Number), precision 18, scale 2 | Calculates elapsed downtime in hours. |
| Production Loss | `Production_Loss__c` | Currency(16,2) | Records financial production loss. |
| Affected Units | `Affected_Units__c` | Number(16,0) | Records the number of affected production units. |
| Description | `Description__c` | Long Text Area(32,768), 3 visible lines | Describes the incident and its impact. |
| Status | `Status__c` | Picklist: Ongoing, Completed, Cancelled | Tracks the downtime record’s current state. |

## Relationship

Each Downtime Record has one required Lookup to `Work_Order__c`, while a Work Order can have multiple Downtime Records. The Restrict delete behavior prevents deleting a Work Order while downtime records reference it. The referenced `Work_Order__c` object exists in the DX project.

`Work_Order__c` is itself a Master-Detail child of `Maintenance_Request__c`. Deleting a Maintenance Request cascades to its Work Orders. Because this object’s Work Order lookup uses Restrict, existing Downtime Records can block deletion of a referenced Work Order and may therefore prevent that parent cascade from completing. Confirm this retention behavior against the org before deleting requests or work orders.

## Formula explanation

`Downtime_Duration_Hours__c` returns zero if Start Time is blank. Otherwise, it subtracts Start Time from End Time and converts elapsed days to hours by multiplying by 24. When End Time is blank, it uses `NOW()`, so the formula reflects the current duration for ongoing downtime and changes as time passes.

## Validation rule

**Rule:** `Prevent_Invalid_Downtime_Dates`

The rule fires only when both Start Time and End Time are populated and End Time is earlier than Start Time. It displays the error, “Downtime End Time cannot be earlier than Start Time.”, on the End Time field. This permits an ongoing record with no End Time.
