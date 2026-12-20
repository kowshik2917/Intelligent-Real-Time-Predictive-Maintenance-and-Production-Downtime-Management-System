# Epic A Relationship Inventory

This inventory is derived from each child object's `fields/*.field-meta.xml`. A relationship is included only when the field XML declares `type` as `Lookup` or `MasterDetail` and supplies a `referenceTo` target.

| Parent object | Child object | Relationship field (on child) | Relationship type | Child parent required? | Delete behavior |
| --- | --- | --- | --- | --- | --- |
| `Production_Line__c` | `Machine__c` | `Machine__c.Production_Line__c` | Lookup | Optional | Not specified in field XML; Salesforce lookup default is SetNull. |
| `Machine__c` | `Sensor_Reading__c` | `Sensor_Reading__c.Machine__c` | Lookup | Required | Restrict (explicit). |
| `Machine__c` | `Maintenance_Alert__c` | `Maintenance_Alert__c.Machine__c` | Lookup | Required | Restrict (explicit). |
| `Sensor_Reading__c` | `Maintenance_Alert__c` | `Maintenance_Alert__c.Sensor_Reading__c` | Lookup | Optional | SetNull (explicit). |
| `Machine__c` | `Maintenance_Request__c` | `Maintenance_Request__c.Machine__c` | Lookup | Required | Restrict (explicit). |
| `Maintenance_Alert__c` | `Maintenance_Request__c` | `Maintenance_Request__c.Maintenance_Alert__c` | Lookup | Optional | SetNull (explicit). |
| `User` (standard) | `Maintenance_Alert__c` | `Maintenance_Alert__c.Acknowledged_By__c` | Lookup | Optional | Not specified in field XML; Salesforce lookup default is SetNull. |
| `User` (standard) | `Maintenance_Request__c` | `Maintenance_Request__c.Requested_By__c` | Lookup | Optional | Not specified in field XML; Salesforce lookup default is SetNull. |
| `Maintenance_Request__c` | `Work_Order__c` | `Work_Order__c.Maintenance_Request__c` | Master-Detail | Required (inherent to Master-Detail) | Cascade when the master is deleted. |
| `Machine__c` | `Work_Order__c` | `Work_Order__c.Machine__c` | Lookup | Required | Restrict (explicit). |
| `Technician__c` | `Work_Order__c` | `Work_Order__c.Technician__c` | Lookup | Optional | SetNull (explicit). |
| `User` (standard) | `Technician__c` | `Technician__c.Salesforce_User__c` | Lookup | Optional | Not specified in field XML; Salesforce lookup default is SetNull. |
| `Work_Order__c` | `Downtime_Record__c` | `Downtime_Record__c.Work_Order__c` | Lookup | Required | Restrict (explicit). |
| `Machine__c` | `Maintenance_Plan__c` | `Maintenance_Plan__c.Machine__c` | Lookup | Required | Restrict (explicit). |

## Cardinality interpretation

- Each child record has exactly one parent for a required Lookup or Master-Detail relationship, and zero or one parent for an optional Lookup.
- Each parent can have zero or more child records; the metadata imposes no minimum child count.
- The Maintenance Request to Work Order relationship is the only Master-Detail relationship found. The Work Order object metadata sets sharing to `ControlledByParent`, consistent with its Master-Detail parent.

For Lookup fields, Salesforce's default delete behavior is SetNull when `deleteConstraint` is omitted. The relationship fields marked SetNull explicitly contain that value; omitted values remain identified as omitted in the inventory. [Salesforce CustomField Metadata API reference](https://developer.salesforce.com/docs/platform/api-metadata/references/meta-types/metadata-customfield.html)
