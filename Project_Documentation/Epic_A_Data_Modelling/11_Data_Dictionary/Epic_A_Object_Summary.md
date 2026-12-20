# Epic A Object Summary

Object labels, purposes, record-name settings, and field counts come from the existing Salesforce metadata. Purpose statements for Downtime Record and Maintenance Plan reuse their existing documentation.

| Object Label | Object API Name | Purpose | Record Name | Name Type | Format | Field Files | Documented Fields | Formula Fields | Unique / External ID Fields |
|---|---|---|---|---|---|---:|---:|---|---|
| Production Line | Production_Line__c | Represents a production line used in the manufacturing process. | Production Line Name | Text | — | 6 | 7 | — | Line_Code__c |
| Machine | Machine__c | Represents a machine used in production and maintenance operations. | Machine Name | Text | — | 9 | 10 | — | Machine_Code__c |
| Sensor Reading | Sensor_Reading__c | Stores timestamped measurements collected from production machine sensors. | Sensor Reading Number | Auto Number | SR-{00000} | 10 | 11 | Sensor_Status__c | Reading_ID__c |
| Maintenance Alert | Maintenance_Alert__c | Records maintenance alerts raised for machines and sensor readings. | Alert Number | Auto Number | MA-{00000} | 12 | 13 | Alert_Age_Hours__c | Alert_ID__c |
| Maintenance Request | Maintenance_Request__c | Records maintenance work requests submitted for machines and related alerts. | Request Number | Auto Number | MR-{00000} | 14 | 15 | — | Request_ID__c |
| Technician | Technician__c | Stores technician profiles, skills, experience, availability, and user associations. | Technician Number | Auto Number | TECH-{00000} | 12 | 13 | — | Technician_ID__c |
| Work Order | Work_Order__c | Represents an individual maintenance activity to be performed on a machine. | Work Order Number | Auto Number | WO-{00000} | 17 | 18 | Actual_Duration_Hours__c | Work_Order_ID__c |
| Downtime Record | Downtime_Record__c | Records a planned or unplanned interval when a machine is unavailable for production. Each record is associated with a Work Order so downtime can be traced to the maintenance activity addressing it. Duration, production loss, and affected units provide operational and financial impact details. | Downtime Record Number | Auto Number | DT-{00000} | 11 | 12 | Downtime_Duration_Hours__c | Downtime_ID__c |
| Maintenance Plan | Maintenance_Plan__c | Defines recurring maintenance activities for a specific machine. It records the activity type, recurrence frequency, effective and upcoming dates, estimated time and cost, and procedures. This supports consistent preventive maintenance scheduling and helps identify overdue work. | Maintenance Plan Number | Auto Number | MP-{00000} | 12 | 13 | Days_Until_Next_Maintenance__c | Maintenance_Plan_ID__c |

## Inventory totals

- Objects inspected: 9
- Custom field metadata files: 103
- Documented fields including Name: 112
- Relationship fields: 14
- Formula fields: 5

## Relationship inventory

| Parent object | Child object | Relationship field | Relationship type | Requiredness | Delete constraint in XML |
|---|---|---|---|---|---|
| Production_Line__c | Machine__c | Production_Line__c | Lookup | Optional (required not set) | Not specified in XML |
| Machine__c | Sensor_Reading__c | Machine__c | Lookup | Required | Restrict |
| User | Maintenance_Alert__c | Acknowledged_By__c | Lookup | Optional (required not set) | Not specified in XML |
| Machine__c | Maintenance_Alert__c | Machine__c | Lookup | Required | Restrict |
| Sensor_Reading__c | Maintenance_Alert__c | Sensor_Reading__c | Lookup | Optional (required not set) | SetNull |
| Machine__c | Maintenance_Request__c | Machine__c | Lookup | Required | Restrict |
| Maintenance_Alert__c | Maintenance_Request__c | Maintenance_Alert__c | Lookup | Optional (required not set) | SetNull |
| User | Maintenance_Request__c | Requested_By__c | Lookup | Optional (required not set) | Not specified in XML |
| User | Technician__c | Salesforce_User__c | Lookup | Optional (required not set) | Not specified in XML |
| Machine__c | Work_Order__c | Machine__c | Lookup | Required | Restrict |
| Maintenance_Request__c | Work_Order__c | Maintenance_Request__c | Master-Detail | Required (inherent to Master-Detail) | Not specified in XML |
| Technician__c | Work_Order__c | Technician__c | Lookup | Optional (required not set) | SetNull |
| Work_Order__c | Downtime_Record__c | Work_Order__c | Lookup | Required | Restrict |
| Machine__c | Maintenance_Plan__c | Machine__c | Lookup | Required | Restrict |

An absent deleteConstraint is shown as Not specified in XML. User lookups remain identified as relationships to User. No relationship is inferred from names.

## Missing descriptions and metadata issues

Field descriptions missing from XML:

- Production_Line__c.Name
- Machine__c.Name
- Sensor_Reading__c.Name
- Maintenance_Alert__c.Name
- Maintenance_Request__c.Name
- Technician__c.Name
- Work_Order__c.Name
- Downtime_Record__c.Name
- Maintenance_Plan__c.Name

All nine requested object folders and object metadata files were found. Relationship inventory rows are sourced from Lookup and MasterDetail declarations in field metadata.


## Potential relationship consistency issues

- No direct Technician__c relationship exists on Maintenance_Request__c in the inspected metadata. Requested_By__c references User.
- Work_Order__c independently references Maintenance_Request__c and Machine__c; no metadata-level constraint ensures both identify the same machine.
- Some relationship fields omit deleteConstraint. Their inventory cells say Not specified in XML and do not infer behavior.
