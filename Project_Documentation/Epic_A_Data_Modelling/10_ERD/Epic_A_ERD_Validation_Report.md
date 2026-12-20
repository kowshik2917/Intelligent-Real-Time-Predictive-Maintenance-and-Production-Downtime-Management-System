# Epic A ERD Validation Report

## Inspected custom objects

All nine requested object folders and their object-level XML files exist in `force-app/main/default/objects/`:

1. `Production_Line__c`
2. `Machine__c`
3. `Sensor_Reading__c`
4. `Maintenance_Alert__c`
5. `Maintenance_Request__c`
6. `Technician__c`
7. `Work_Order__c`
8. `Downtime_Record__c`
9. `Maintenance_Plan__c`

Object labels, record-name fields, and all field definitions shown in the ERD were read from their actual XML files. Lookup and Master-Detail relationships were derived only from field XML containing the corresponding `type` and `referenceTo` values. No relationships were inferred from object names.

## Verified requested relationship areas

| Relationship area | Metadata finding |
| --- | --- |
| Production Line → Machine | Present: optional Lookup `Machine__c.Production_Line__c`. |
| Machine → Sensor Reading | Present: required Lookup `Sensor_Reading__c.Machine__c`, Restrict. |
| Machine → Maintenance Alert | Present: required Lookup `Maintenance_Alert__c.Machine__c`, Restrict. |
| Machine → Maintenance Request | Present: required Lookup `Maintenance_Request__c.Machine__c`, Restrict. |
| Technician → Maintenance Request | No direct Technician relationship found. `Maintenance_Request__c.Requested_By__c` references standard `User`, not `Technician__c`. |
| Maintenance Request → Work Order | Present: Master-Detail `Work_Order__c.Maintenance_Request__c`. |
| Machine → Work Order | Present: required Lookup `Work_Order__c.Machine__c`, Restrict. |
| Technician → Work Order | Present: optional Lookup `Work_Order__c.Technician__c`, SetNull. |
| Work Order → Downtime Record | Present: required Lookup `Downtime_Record__c.Work_Order__c`, Restrict. |
| Machine → Maintenance Plan | Present: required Lookup `Maintenance_Plan__c.Machine__c`, Restrict. |

Three additional Lookup fields target the standard `User` object: `Maintenance_Alert__c.Acknowledged_By__c`, `Maintenance_Request__c.Requested_By__c`, and `Technician__c.Salesforce_User__c`. `User` is included in the diagram as a standard referenced object, not as a tenth custom object.

## Formula fields found

- `Sensor_Reading__c.Sensor_Status__c` — Formula returning Text.
- `Maintenance_Alert__c.Alert_Age_Hours__c` — Formula returning Number(18,2).
- `Work_Order__c.Actual_Duration_Hours__c` — Formula returning Number(18,2).
- `Downtime_Record__c.Downtime_Duration_Hours__c` — Formula returning Number(18,2).
- `Maintenance_Plan__c.Days_Until_Next_Maintenance__c` — Formula returning Number(18,0).

The diagram preserves each formula field's exact API name and return type. The formula expressions were read from field XML; the expressions themselves remain in the Salesforce field metadata and are summarized in the companion ERD document.

## Missing metadata and consistency notes

- No requested custom object folder or object XML file is missing.
- The expected Technician-to-Maintenance-Request relationship is absent. This report does not add or infer one.
- `Work_Order__c` has both a required `Machine__c` Lookup and a required Master-Detail to `Maintenance_Request__c`. `Maintenance_Request__c` also has a `Machine__c` Lookup, but no inspected metadata enforces that these two Machine references match. This is a potential data-consistency gap, not a missing relationship declaration.
- Lookup fields with no `deleteConstraint` element are identified as omitted in source; the Salesforce default for Lookup delete behavior is SetNull. Explicit Restrict and SetNull values are shown separately in the inventory.
- Salesforce's standard `Id` is shown as the platform primary key. Each object's `Name` field is separately shown as the record-name field configured in its object XML; it is not treated as a custom `*.field-meta.xml` file.

## Validation performed

- Parsed all nine `*.object-meta.xml` files and every field metadata XML file under the nine object folders.
- Checked object and field API names against their metadata paths and top-level `fullName` elements.
- Checked every Lookup and Master-Detail `referenceTo` target against the nine custom object folders or the standard `User` target.
- Checked relationship type, required/optional status, and explicit or default delete behavior from the actual field XML.
- Confirmed that all relationship edges in the Mermaid ERD correspond to a declared relationship field; no unsupported Technician-to-Maintenance-Request edge is shown.

This is a local metadata inspection. No Salesforce org validation or deployment was run.
