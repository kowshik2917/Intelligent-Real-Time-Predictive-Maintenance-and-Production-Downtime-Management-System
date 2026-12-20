# Machine Import Field Analysis

**Project:** Intelligent Real-Time Predictive Maintenance & Production Downtime Management System  
**Salesforce object:** Machine  
**Object API name:** Machine__c

## Metadata inspected

- force-app/main/default/objects/Machine__c/Machine__c.object-meta.xml
- All nine field metadata files in force-app/main/default/objects/Machine__c/fields/
- force-app/main/default/objects/Production_Line__c/Production_Line__c.object-meta.xml
- force-app/main/default/objects/Production_Line__c/fields/Line_Code__c.field-meta.xml

The object metadata defines the record-name field Name as Text(80). The table includes this field in addition to all nine separate Machine field metadata files.

## Machine fields

| Field Label | API Name | Data Type | Required? | Allowed Values / Notes |
| ----------- | -------- | --------- | --------- | ---------------------- |
| Machine Name | Name | Text(80) | Yes (record name) | Record name field configured in object metadata. |
| Machine Code | Machine_Code__c | Text(30) | Yes | Unique and External ID. Must be unique per Machine record. |
| Machine Type | Machine_Type__c | Picklist | Yes | Restricted values: CNC; Conveyor; Robotic Arm; Hydraulic Press; Pump; Other. No default is configured. |
| Production Line | Production_Line__c | Lookup to Production_Line__c | No | Optional lookup. deleteConstraint is not specified in the field XML. |
| Manufacturer | Manufacturer__c | Text(100) | No | Optional. |
| Model Number | Model_Number__c | Text(50) | No | Optional. |
| Installation Date | Installation_Date__c | Date | No | Optional. Use ISO format such as YYYY-MM-DD in CSV. |
| Operating Hours | Operating_Hours__c | Number(12,2) | No | Default is 0. Use a numeric value with up to two decimal places; avoid thousands separators. |
| Last Maintenance Date | Last_Maintenance_Date__c | Date | No | Optional. Use ISO format such as YYYY-MM-DD in CSV. |
| Status | Status__c | Picklist | Yes | Restricted values: Operational; Under Maintenance; Stopped; Retired. Default: Operational. |

## Required and optional fields

Required fields from the metadata are Name, Machine_Code__c, Machine_Type__c, and Status__c. Name is the record name field; the other three fields contain required=true.

The remaining fields are optional: Production_Line__c, Manufacturer__c, Model_Number__c, Installation_Date__c, Operating_Hours__c, and Last_Maintenance_Date__c.

## Production Line relationship and CSV linking

Machine__c.Production_Line__c is a **Lookup** to Production_Line__c; it is not Master-Detail and is not required. Its field metadata names the child relationship Machines. The lookup can be left blank for a Machine that is not assigned to a line.

To link an imported Machine to an existing Production Line, populate the lookup with a value that resolves to the parent record:

1. **Salesforce record ID:** Export/query the Production Line Id values from the same org and map the Machine CSV’s Production_Line__c column to those IDs. This is the most direct option for a straightforward CSV import.
2. **External ID matching:** The existing Production Line metadata marks Line_Code__c as both Unique and External ID. For a Bulk API CSV relationship reference, use the relationship column header Production_Line__r.Line_Code__c and put the parent’s Line Code (for example, PL-001) in the row. In Salesforce Data Loader, map the Production Line relationship using Line_Code__c as the parent External ID. Salesforce documents the RelationshipName.IndexedFieldName CSV header convention for Bulk API and external-ID parent matching in Data Loader. [Salesforce Bulk API relationship CSV format](https://developer.salesforce.com/docs/platform/api-asynch/guide/datafiles-csv-rel-field-header-row.html) · [Salesforce Data Loader external-ID relationship import](https://help.salesforce.com/s/articleView?id=How-do-I-use-an-External-ID-to-import-related-records&language=en_US&type=1)

Do not place a Production Line name or PL-001 under a plain Production_Line__c lookup-ID column unless the import tool is explicitly configured to resolve that value as the parent External ID. The lookup field API name is Production_Line__c; Production_Line__r.Line_Code__c is the relationship-by-external-ID form for Bulk API CSV.

## CSV import handling notes

- Use the exact API-name headers shown in the field table. For the parent External ID method, use the relationship header described above.
- Supply all required Machine fields. Machine_Code__c must not duplicate an existing value because the metadata marks it unique.
- Machine_Type__c accepts only the listed restricted values and has no configured default.
- Status__c accepts only the listed restricted values. It defaults to Operational, but supplying a valid value explicitly makes the import data clear.
- Operating_Hours__c defaults to 0 when omitted; if supplied, use a numeric value with no thousands separator.
- Format date values as YYYY-MM-DD.
- A Machine does not have to link to a Production Line because the lookup is optional. When linking, ensure the parent record exists in the same target org and that its ID or External ID value matches exactly.

## Verification limits

The metadata confirms the field definitions and that Production Line Line_Code__c is a unique External ID. It does not contain Salesforce record IDs or prove that the five Production Line records are present in MaintenanceOrg; this report did not query the org. Confirm the imported parent records and their IDs or Line Codes in MaintenanceOrg before loading Machines.

No fields or picklist values beyond those in the inspected project metadata are included.
