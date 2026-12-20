# Sensor Reading Import Field Analysis

**Project:** Intelligent Real-Time Predictive Maintenance & Production Downtime Management System  
**Salesforce object:** Sensor Reading  
**Object API name:** Sensor_Reading__c  
**Object description:** Stores timestamped measurements collected from production machine sensors.

## Metadata inspected

- force-app/main/default/objects/Sensor_Reading__c/Sensor_Reading__c.object-meta.xml
- All ten field metadata files in force-app/main/default/objects/Sensor_Reading__c/fields/
- force-app/main/default/objects/Machine__c/Machine__c.object-meta.xml
- force-app/main/default/objects/Machine__c/fields/Machine_Code__c.field-meta.xml
- force-app/main/default/objects/Machine__c/fields/Production_Line__c.field-meta.xml

The object XML configures Name as an Auto Number with format SR-{00000}. The ten field files listed below cover every other field in the object.

## Complete Sensor Reading field inventory

| Field Label | API Name | Data Type | Required? | Allowed Values / Notes |
| ----------- | -------- | --------- | --------- | ---------------------- |
| Sensor Reading Number | Name | Auto Number | Yes (generated) | Record name; format SR-{00000}. Salesforce generates it; do not supply it in an insert CSV. |
| Data Source | Data_Source__c | Picklist | No | Restricted values: IoT Device; API; Manual Entry; Test Data. No default. |
| Machine | Machine__c | Lookup to Machine__c | Yes | Required Lookup; delete constraint Restrict. Link to an existing Machine record. |
| Maximum Threshold | Maximum_Threshold__c | Number(16,2) | Yes | Precision 16, scale 2. |
| Minimum Threshold | Minimum_Threshold__c | Number(16,2) | Yes | Precision 16, scale 2. |
| Reading ID | Reading_ID__c | Text(50) | No | Unique and External ID; optional because required is not set. |
| Reading Timestamp | Reading_Timestamp__c | DateTime | Yes | Use a timestamp with timezone, for example 2026-12-16T10:30:00.000Z. |
| Sensor Status | Sensor_Status__c | Formula (Text) | Calculated | Read-only formula result; do not include as an insert value. Formula: IF(OR(ISBLANK(Minimum_Threshold__c), ISBLANK(Maximum_Threshold__c)), "Threshold Not Set", IF(OR(Sensor_Value__c < Minimum_Threshold__c, Sensor_Value__c > Maximum_Threshold__c), "Abnormal", "Normal")) |
| Sensor Type | Sensor_Type__c | Picklist | No | Restricted values: Temperature; Vibration; Pressure; Humidity; Speed. No default. |
| Sensor Value | Sensor_Value__c | Number(16,2) | Yes | Precision 16, scale 2. |
| Unit | Unit__c | Picklist | No | Restricted values: Celsius; mm/s; PSI; Percentage; RPM. No default. |

## Required fields

For record creation, provide Machine__c, Maximum_Threshold__c, Minimum_Threshold__c, Reading_Timestamp__c, and Sensor_Value__c. Name is also required as the record name, but Salesforce generates it using the configured Auto Number format.

The other ordinary fields are optional: Data_Source__c, Reading_ID__c, Sensor_Type__c, and Unit__c. Sensor_Status__c is formula-calculated and is not a writable import field.

## Picklist values and defaults

The metadata marks the three picklists as restricted. Their allowed values are listed exactly in the field table. Every value entry has default=false, so no default value is configured for Data_Source__c, Sensor_Type__c, or Unit__c.

## Machine relationship and CSV linking

Sensor_Reading__c.Machine__c is a required Lookup to Machine__c. Its metadata specifies deleteConstraint Restrict, so a Machine cannot be deleted while related Sensor Reading records exist. The relationship metadata names the child relationship Sensor_Readings.

For a CSV insert, use the Machine__c field with the Salesforce record ID of the existing parent Machine in the same org. Use the exact header Machine__c; do not place a Machine name or Machine Code into that ID column.

The Machine object metadata identifies Machine_Code__c as a unique External ID. For a Bulk API CSV relationship reference, the alternative header is Machine__r.Machine_Code__c, with the matching Machine_Code__c value in each row. Salesforce's Bulk API documentation describes relationship headers as RelationshipName.IndexedFieldName and specifies the __r form for custom relationship fields. [Salesforce relationship fields in CSV headers](https://developer.salesforce.com/docs/platform/api-asynch/guide/datafiles-csv-rel-field-header-row.html)

## Dates, numbers, and CSV handling

- Reading_Timestamp__c is the only date/time field in this object; no Date-only fields are defined.
- For Bulk API 2.0, format DateTime values as yyyy-MM-ddTHH:mm:ss.SSSZ or yyyy-MM-ddTHH:mm:ss.SSS+/-HH:mm. For example: 2026-12-16T10:30:00.000Z. Salesforce specifies yyyy-MM-dd for Date fields, but there are no Date fields here. [Salesforce Bulk API 2.0 date and time formats](https://developer.salesforce.com/docs/platform/api-asynch/guide/valid-date-format-in-records-2-0.html)
- Sensor_Value__c, Minimum_Threshold__c, and Maximum_Threshold__c each have precision 16 and scale 2. Use decimal numbers with no thousands separators.
- Use comma-separated CSV with headers matching the field API names. Keep the required fields populated and use only the restricted picklist values. Salesforce documents that Bulk API CSV values must follow its strict quoting and date rules. [Salesforce CSV import guidance](https://help.salesforce.com/s/articleView?id=000313396&language=en_US&type=1)
- Reading_ID__c is not required, but if supplied it must remain unique because the metadata marks it unique and as an External ID.
- Omit Name and Sensor_Status__c from an insert CSV; the former is generated, and the latter is computed.

## Information not verifiable from local metadata

Local metadata confirms the Machine relationship target and the Machine_Code__c uniqueness / External ID configuration. It does not contain Salesforce record IDs or establish which Machine records currently exist in MaintenanceOrg. Before creating import rows, obtain the actual Machine IDs or confirm each Machine Code in the target org. No org query or record import was performed for this report.

No additional fields, values, defaults, or relationships have been inferred.