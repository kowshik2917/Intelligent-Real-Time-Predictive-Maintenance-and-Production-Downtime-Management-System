# Maintenance Alert Import Field Analysis

**Project:** Intelligent Real-Time Predictive Maintenance & Production Downtime Management System  
**Salesforce object:** Maintenance Alert  
**Object API name:** Maintenance_Alert__c  
**Object description:** Records maintenance alerts raised for machines and sensor readings.

## Metadata inspected

- force-app/main/default/objects/Maintenance_Alert__c/Maintenance_Alert__c.object-meta.xml
- All 12 field metadata files in force-app/main/default/objects/Maintenance_Alert__c/fields/
- force-app/main/default/objects/Machine__c/Machine__c.object-meta.xml
- force-app/main/default/objects/Machine__c/fields/Machine_Code__c.field-meta.xml
- force-app/main/default/objects/Sensor_Reading__c/Sensor_Reading__c.object-meta.xml
- force-app/main/default/objects/Sensor_Reading__c/fields/Reading_ID__c.field-meta.xml

The object XML configures Name as an Auto Number with display format MA-{00000}. The table includes that record-name field and all 12 custom field metadata files.

## Complete field inventory

| Field Label | API Name | Data Type | Required? | Allowed Values / Notes |
| ----------- | -------- | --------- | --------- | ---------------------- |
| Alert Number | Name | Auto Number | Yes (generated) | Record name; format MA-{00000}. Salesforce generates it; omit it from insert CSVs. |
| Acknowledged By | Acknowledged_By__c | Lookup to User | No | Optional Lookup to standard Salesforce User. No delete constraint is specified in this field XML. |
| Acknowledged Date | Acknowledged_Date__c | DateTime | No | Optional date/time when the alert was acknowledged. |
| Alert Age Hours | Alert_Age_Hours__c | Formula (Number) | Calculated | Precision 18, scale 2. Formula: IF(ISBLANK(Detected_Date__c), 0, (NOW() - Detected_Date__c) * 24). Read-only; omit from insert CSV. |
| Alert ID | Alert_ID__c | Text(50) | No | Unique and External ID. Required is not set, so it is optional. |
| Alert Status | Alert_Status__c | Picklist | No | Restricted values: New; Acknowledged; Under Investigation; Resolved; Closed. No default. |
| Alert Type | Alert_Type__c | Picklist | No | Restricted values: High Temperature; Excessive Vibration; Low Pressure; High Pressure; Abnormal Speed; Other. No default. |
| Description | Description__c | Long Text Area(32768) | No | Visible lines: 3. |
| Detected Date | Detected_Date__c | DateTime | Yes | Detection timestamp; populate for every record. |
| Machine | Machine__c | Lookup to Machine__c | Yes | Required Lookup. Delete constraint: Restrict. |
| Resolution Notes | Resolution_Notes__c | Long Text Area(32768) | No | Visible lines: 3. |
| Sensor Reading | Sensor_Reading__c | Lookup to Sensor_Reading__c | No | Optional Lookup. Delete constraint: SetNull. |
| Severity | Severity__c | Picklist | No | Restricted values: Low; Medium; High; Critical. No default. |

## Relationships

All three relationship fields are Lookups; there are no Master-Detail fields on Maintenance_Alert__c.

- Machine__c is a required Lookup to Machine__c. Its Restrict delete constraint prevents deleting a referenced Machine while alerts refer to it.
- Sensor_Reading__c is an optional Lookup to Sensor_Reading__c. SetNull means an alert can remain if the referenced reading is deleted, with the lookup cleared.
- Acknowledged_By__c is an optional Lookup to the standard User object. The local field XML does not specify a deleteConstraint.

For CSV imports, Machine__c must resolve to an existing Machine record because it is required. The direct lookup form uses the existing Salesforce Machine record ID in the Machine__c column. Machine_Code__c is marked Unique and External ID in the related Machine metadata; Bulk API relationship matching can instead use the header Machine__r.Machine_Code__c with that external ID value.

Sensor_Reading__c may be left blank. To link an existing reading, use its Salesforce record ID in the Sensor_Reading__c column. Reading_ID__c is marked Unique and External ID in the related Sensor Reading metadata; Bulk API relationship matching can instead use Sensor_Reading__r.Reading_ID__c with that external ID value. Salesforce documents the RelationshipName.IndexedFieldName header syntax for Bulk API relationships. [Salesforce relationship fields in CSV headers](https://developer.salesforce.com/docs/platform/api-asynch/guide/datafiles-csv-rel-field-header-row.html)

Acknowledged_By__c may be left blank. If populated, use the ID of an existing Salesforce User record.

## Picklists and defaults

Alert_Status__c, Alert_Type__c, and Severity__c each use restricted picklist values. Every value entry in their local metadata has default=false, so the metadata defines no default value for these fields. Use only the exact values listed in the field table.

## Formula and read-only fields

Alert_Age_Hours__c is a formula field returning Number with precision 18 and scale 2. Its exact formula from the local XML is:

    IF(ISBLANK(Detected_Date__c), 0, (NOW() - Detected_Date__c) * 24)

It calculates elapsed hours from Detected_Date__c using NOW(), so the value changes over time. It is calculated by Salesforce and must not be supplied in an insert CSV. Name is also system-generated as Auto Number.

## Date/time and CSV considerations

- Detected_Date__c is required DateTime; Acknowledged_Date__c is optional DateTime. No Date-only field is defined on this object.
- For Bulk API 2.0, use a timezone-qualified timestamp such as 2026-12-16T10:30:00.000Z or 2026-12-16T10:30:00.000+05:30. Salesforce's documented formats are yyyy-MM-ddTHH:mm:ss.SSSZ or yyyy-MM-ddTHH:mm:ss.SSS+/-HH:mm. [Salesforce Bulk API 2.0 date/time formats](https://developer.salesforce.com/docs/platform/api-asynch/guide/valid-date-format-in-records-2-0.html)
- Include Machine__c and Detected_Date__c for every new alert. Name is generated; Alert_Age_Hours__c is calculated.
- Supply picklist values exactly as defined. No defaults are configured for the three picklists.
- Alert_ID__c is optional but, when supplied, must be unique.
- Quote CSV values correctly when they contain commas, line breaks, or double quotes. Use UTF-8 without BOM for Bulk API CSV files.
- Formula and Auto Number fields should not be provided as writable import values.

## Information not verifiable from local metadata

Local metadata establishes the relationship targets, field settings, and supported Machine and Sensor Reading external ID fields. It does not establish which Machine, Sensor Reading, or User records currently exist in MaintenanceOrg, their Salesforce IDs, or the importing user's field permissions. Resolve relationship IDs or external ID values from the target org before preparing actual import rows. No org query or record import was performed for this analysis.

No fields, picklist values, defaults, or relationships beyond the inspected project metadata are included.