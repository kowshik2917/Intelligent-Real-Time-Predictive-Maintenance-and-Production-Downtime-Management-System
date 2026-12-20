# Epic A Complete Data Dictionary

Generated from the Salesforce DX object and field XML in this project. Each object section includes its record-name field from object metadata and every field metadata file. Implicit Salesforce system fields such as Id are outside this inventory.

## Metadata interpretation

- Not set in metadata means no default is declared in the inspected XML.
- Not specified in XML means no explicit deleteConstraint element appears; this document preserves that omission rather than inferring behavior.
- Requiredness is based on required=true; Master-Detail fields are inherently required.
- Formula fields show the formula return type and exact expression from metadata.
- Record-name fields are configured in object XML, so no separate field description exists for them.
## Production Line (Production_Line__c)

**Purpose:** Represents a production line used in the manufacturing process.

**Record name:** Name — Production Line Name, Text. **Field metadata files:** 6.

### Production Line Name (Name)

- **Data type:** Text
- **Length:** 80
- **Required:** Required (record name)
- **Default value:** Not set in metadata
- **Unique:** Not configured
- **External ID:** Not configured
- **Description:** Not specified in field metadata; record name is configured in object metadata.

### Department (Department__c)

- **Data type:** Picklist
- **Required:** Required
- **Default value:** Not set in metadata
- **Picklist values:** Assembly; Packaging; Welding; Quality Inspection; Processing; Other
- **Unique:** No (not configured)
- **External ID:** No (not configured)
- **Description:** Department responsible for operating the production line.

### Description (Description__c)

- **Data type:** LongTextArea
- **Length:** 500
- **Required:** Optional (required not set)
- **Default value:** Not set in metadata
- **Unique:** No (not configured)
- **External ID:** No (not configured)
- **Description:** Additional information about the production line.

### Installation Date (Installation_Date__c)

- **Data type:** Date
- **Required:** Optional (required not set)
- **Default value:** Not set in metadata
- **Unique:** No (not configured)
- **External ID:** No (not configured)
- **Description:** Date when the production line was installed.

### Line Code (Line_Code__c)

- **Data type:** Text
- **Length:** 30
- **Required:** Required
- **Default value:** Not set in metadata
- **Unique:** Yes
- **External ID:** Yes
- **Description:** Unique identifier used to identify production lines and integrate with external manufacturing systems.

### Location (Location__c)

- **Data type:** Text
- **Length:** 100
- **Required:** Optional (required not set)
- **Default value:** Not set in metadata
- **Unique:** No (not configured)
- **External ID:** No (not configured)
- **Description:** Physical location of the production line within the factory.

### Status (Status__c)

- **Data type:** Picklist
- **Required:** Required
- **Default value:** Operational
- **Picklist values:** Operational; Under Maintenance; Inactive
- **Unique:** No (not configured)
- **External ID:** No (not configured)
- **Description:** Current operational status of the production line.

## Machine (Machine__c)

**Purpose:** Represents a machine used in production and maintenance operations.

**Record name:** Name — Machine Name, Text. **Field metadata files:** 9.

### Machine Name (Name)

- **Data type:** Text
- **Length:** 80
- **Required:** Required (record name)
- **Default value:** Not set in metadata
- **Unique:** Not configured
- **External ID:** Not configured
- **Description:** Not specified in field metadata; record name is configured in object metadata.

### Installation Date (Installation_Date__c)

- **Data type:** Date
- **Required:** Optional (required not set)
- **Default value:** Not set in metadata
- **Unique:** No (not configured)
- **External ID:** No (not configured)
- **Description:** Date when the machine was installed.

### Last Maintenance Date (Last_Maintenance_Date__c)

- **Data type:** Date
- **Required:** Optional (required not set)
- **Default value:** Not set in metadata
- **Unique:** No (not configured)
- **External ID:** No (not configured)
- **Description:** Date of the machine's most recent maintenance.

### Machine Code (Machine_Code__c)

- **Data type:** Text
- **Length:** 30
- **Required:** Required
- **Default value:** Not set in metadata
- **Unique:** Yes
- **External ID:** Yes
- **Description:** Unique identifier used to identify the machine.

### Machine Type (Machine_Type__c)

- **Data type:** Picklist
- **Required:** Required
- **Default value:** Not set in metadata
- **Picklist values:** CNC; Conveyor; Robotic Arm; Hydraulic Press; Pump; Other
- **Unique:** No (not configured)
- **External ID:** No (not configured)
- **Description:** Category of machine equipment.

### Manufacturer (Manufacturer__c)

- **Data type:** Text
- **Length:** 100
- **Required:** Optional (required not set)
- **Default value:** Not set in metadata
- **Unique:** No (not configured)
- **External ID:** No (not configured)
- **Description:** Company that manufactured the machine.

### Model Number (Model_Number__c)

- **Data type:** Text
- **Length:** 50
- **Required:** Optional (required not set)
- **Default value:** Not set in metadata
- **Unique:** No (not configured)
- **External ID:** No (not configured)
- **Description:** Manufacturer's model or product number for the machine.

### Operating Hours (Operating_Hours__c)

- **Data type:** Number
- **Precision and scale:** 12, 2
- **Required:** Optional (required not set)
- **Default value:** 0
- **Unique:** No (not configured)
- **External ID:** No (not configured)
- **Description:** Total operating hours recorded for the machine.

### Production Line (Production_Line__c)

- **Data type:** Lookup
- **Required:** Optional (required not set)
- **Default value:** Not set in metadata
- **Relationship:** Lookup to Production_Line__c
- **Delete constraint:** Not specified in XML
- **Unique:** No (not configured)
- **External ID:** No (not configured)
- **Description:** Optional production line where this machine is installed.

### Status (Status__c)

- **Data type:** Picklist
- **Required:** Required
- **Default value:** Operational
- **Picklist values:** Operational; Under Maintenance; Stopped; Retired
- **Unique:** No (not configured)
- **External ID:** No (not configured)
- **Description:** Current operating status of the machine.

## Sensor Reading (Sensor_Reading__c)

**Purpose:** Stores timestamped measurements collected from production machine sensors.

**Record name:** Name — Sensor Reading Number, Auto Number; display format SR-{00000}. **Field metadata files:** 10.

### Sensor Reading Number (Name)

- **Data type:** Auto Number
- **Required:** Required (record name)
- **Default value:** Not set in metadata
- **Unique:** Not configured
- **External ID:** Not configured
- **Display format:** SR-{00000}
- **Description:** Not specified in field metadata; record name is configured in object metadata.

### Data Source (Data_Source__c)

- **Data type:** Picklist
- **Required:** Optional (required not set)
- **Default value:** Not set in metadata
- **Picklist values:** IoT Device; API; Manual Entry; Test Data
- **Unique:** No (not configured)
- **External ID:** No (not configured)
- **Description:** Origin from which this sensor reading was received.

### Machine (Machine__c)

- **Data type:** Lookup
- **Required:** Required
- **Default value:** Not set in metadata
- **Relationship:** Lookup to Machine__c
- **Delete constraint:** Restrict
- **Unique:** No (not configured)
- **External ID:** No (not configured)
- **Description:** Machine that produced this sensor reading.

### Maximum Threshold (Maximum_Threshold__c)

- **Data type:** Number
- **Precision and scale:** 16, 2
- **Required:** Required
- **Default value:** Not set in metadata
- **Unique:** No (not configured)
- **External ID:** No (not configured)
- **Description:** Highest acceptable value for this sensor measurement.

### Minimum Threshold (Minimum_Threshold__c)

- **Data type:** Number
- **Precision and scale:** 16, 2
- **Required:** Required
- **Default value:** Not set in metadata
- **Unique:** No (not configured)
- **External ID:** No (not configured)
- **Description:** Lowest acceptable value for this sensor measurement.

### Reading ID (Reading_ID__c)

- **Data type:** Text
- **Length:** 50
- **Required:** Optional (required not set)
- **Default value:** Not set in metadata
- **Unique:** Yes
- **External ID:** Yes
- **Description:** Unique identifier for this sensor reading, suitable for external system integration.

### Reading Timestamp (Reading_Timestamp__c)

- **Data type:** DateTime
- **Required:** Required
- **Default value:** Not set in metadata
- **Unique:** No (not configured)
- **External ID:** No (not configured)
- **Description:** Date and time when the sensor measurement was recorded.

### Sensor Status (Sensor_Status__c)

- **Data type:** Formula (Text)
- **Required:** Optional (required not set)
- **Default value:** Not set in metadata
- **Unique:** No (not configured)
- **External ID:** No (not configured)
- **Formula expression:** IF(OR(ISBLANK(Minimum_Threshold__c), ISBLANK(Maximum_Threshold__c)), "Threshold Not Set", IF(OR(Sensor_Value__c < Minimum_Threshold__c, Sensor_Value__c > Maximum_Threshold__c), "Abnormal", "Normal"))
- **Description:** Indicates whether this measurement is within the configured thresholds.

### Sensor Type (Sensor_Type__c)

- **Data type:** Picklist
- **Required:** Optional (required not set)
- **Default value:** Not set in metadata
- **Picklist values:** Temperature; Vibration; Pressure; Humidity; Speed
- **Unique:** No (not configured)
- **External ID:** No (not configured)
- **Description:** Kind of sensor that captured the reading.

### Sensor Value (Sensor_Value__c)

- **Data type:** Number
- **Precision and scale:** 16, 2
- **Required:** Required
- **Default value:** Not set in metadata
- **Unique:** No (not configured)
- **External ID:** No (not configured)
- **Description:** Numeric measurement reported by the sensor.

### Unit (Unit__c)

- **Data type:** Picklist
- **Required:** Optional (required not set)
- **Default value:** Not set in metadata
- **Picklist values:** Celsius; mm/s; PSI; Percentage; RPM
- **Unique:** No (not configured)
- **External ID:** No (not configured)
- **Description:** Unit used to interpret the sensor value.

## Maintenance Alert (Maintenance_Alert__c)

**Purpose:** Records maintenance alerts raised for machines and sensor readings.

**Record name:** Name — Alert Number, Auto Number; display format MA-{00000}. **Field metadata files:** 12.

### Alert Number (Name)

- **Data type:** Auto Number
- **Required:** Required (record name)
- **Default value:** Not set in metadata
- **Unique:** Not configured
- **External ID:** Not configured
- **Display format:** MA-{00000}
- **Description:** Not specified in field metadata; record name is configured in object metadata.

### Acknowledged By (Acknowledged_By__c)

- **Data type:** Lookup
- **Required:** Optional (required not set)
- **Default value:** Not set in metadata
- **Relationship:** Lookup to User
- **Delete constraint:** Not specified in XML
- **Unique:** No (not configured)
- **External ID:** No (not configured)
- **Description:** User who acknowledged this maintenance alert.

### Acknowledged Date (Acknowledged_Date__c)

- **Data type:** DateTime
- **Required:** Optional (required not set)
- **Default value:** Not set in metadata
- **Unique:** No (not configured)
- **External ID:** No (not configured)
- **Description:** Date and time when this alert was acknowledged.

### Alert Age Hours (Alert_Age_Hours__c)

- **Data type:** Formula (Number)
- **Precision and scale:** 18, 2
- **Required:** Optional (required not set)
- **Default value:** Not set in metadata
- **Unique:** No (not configured)
- **External ID:** No (not configured)
- **Formula expression:** IF(ISBLANK(Detected_Date__c), 0, (NOW() - Detected_Date__c) * 24)
- **Description:** Elapsed hours since the alert was detected, calculated dynamically.

### Alert ID (Alert_ID__c)

- **Data type:** Text
- **Length:** 50
- **Required:** Optional (required not set)
- **Default value:** Not set in metadata
- **Unique:** Yes
- **External ID:** Yes
- **Description:** Unique identifier for this alert, suitable for integrations with external systems.

### Alert Status (Alert_Status__c)

- **Data type:** Picklist
- **Required:** Optional (required not set)
- **Default value:** Not set in metadata
- **Picklist values:** New; Acknowledged; Under Investigation; Resolved; Closed
- **Unique:** No (not configured)
- **External ID:** No (not configured)
- **Description:** Current workflow status of this maintenance alert.

### Alert Type (Alert_Type__c)

- **Data type:** Picklist
- **Required:** Optional (required not set)
- **Default value:** Not set in metadata
- **Picklist values:** High Temperature; Excessive Vibration; Low Pressure; High Pressure; Abnormal Speed; Other
- **Unique:** No (not configured)
- **External ID:** No (not configured)
- **Description:** Classification of the condition that raised the alert.

### Description (Description__c)

- **Data type:** LongTextArea
- **Length:** 32768
- **Required:** Optional (required not set)
- **Default value:** Not set in metadata
- **Unique:** No (not configured)
- **External ID:** No (not configured)
- **Description:** Details about the alert condition and its impact.

### Detected Date (Detected_Date__c)

- **Data type:** DateTime
- **Required:** Required
- **Default value:** Not set in metadata
- **Unique:** No (not configured)
- **External ID:** No (not configured)
- **Description:** Date and time when this alert was detected.

### Machine (Machine__c)

- **Data type:** Lookup
- **Required:** Required
- **Default value:** Not set in metadata
- **Relationship:** Lookup to Machine__c
- **Delete constraint:** Restrict
- **Unique:** No (not configured)
- **External ID:** No (not configured)
- **Description:** Machine associated with this maintenance alert.

### Resolution Notes (Resolution_Notes__c)

- **Data type:** LongTextArea
- **Length:** 32768
- **Required:** Optional (required not set)
- **Default value:** Not set in metadata
- **Unique:** No (not configured)
- **External ID:** No (not configured)
- **Description:** Work performed and notes recorded to resolve this alert.

### Sensor Reading (Sensor_Reading__c)

- **Data type:** Lookup
- **Required:** Optional (required not set)
- **Default value:** Not set in metadata
- **Relationship:** Lookup to Sensor_Reading__c
- **Delete constraint:** SetNull
- **Unique:** No (not configured)
- **External ID:** No (not configured)
- **Description:** Optional sensor reading that triggered or contributed to this alert.

### Severity (Severity__c)

- **Data type:** Picklist
- **Required:** Optional (required not set)
- **Default value:** Not set in metadata
- **Picklist values:** Low; Medium; High; Critical
- **Unique:** No (not configured)
- **External ID:** No (not configured)
- **Description:** Impact level assigned to this maintenance alert.

## Maintenance Request (Maintenance_Request__c)

**Purpose:** Records maintenance work requests submitted for machines and related alerts.

**Record name:** Name — Request Number, Auto Number; display format MR-{00000}. **Field metadata files:** 14.

### Request Number (Name)

- **Data type:** Auto Number
- **Required:** Required (record name)
- **Default value:** Not set in metadata
- **Unique:** Not configured
- **External ID:** Not configured
- **Display format:** MR-{00000}
- **Description:** Not specified in field metadata; record name is configured in object metadata.

### Completed Date (Completed_Date__c)

- **Data type:** DateTime
- **Required:** Optional (required not set)
- **Default value:** Not set in metadata
- **Unique:** No (not configured)
- **External ID:** No (not configured)
- **Description:** Date and time when the requested maintenance was completed.

### Estimated Cost (Estimated_Cost__c)

- **Data type:** Currency
- **Precision and scale:** 16, 2
- **Required:** Optional (required not set)
- **Default value:** Not set in metadata
- **Unique:** No (not configured)
- **External ID:** No (not configured)
- **Description:** Estimated currency cost for completing the requested maintenance.

### Failure Category (Failure_Category__c)

- **Data type:** Picklist
- **Required:** Optional (required not set)
- **Default value:** Not set in metadata
- **Picklist values:** Mechanical; Electrical; Hydraulic; Thermal; Software; Other
- **Unique:** No (not configured)
- **External ID:** No (not configured)
- **Description:** Area or system where the reported failure or issue occurred.

### Machine (Machine__c)

- **Data type:** Lookup
- **Required:** Required
- **Default value:** Not set in metadata
- **Relationship:** Lookup to Machine__c
- **Delete constraint:** Restrict
- **Unique:** No (not configured)
- **External ID:** No (not configured)
- **Description:** Machine for which this maintenance request was submitted.

### Maintenance Alert (Maintenance_Alert__c)

- **Data type:** Lookup
- **Required:** Optional (required not set)
- **Default value:** Not set in metadata
- **Relationship:** Lookup to Maintenance_Alert__c
- **Delete constraint:** SetNull
- **Unique:** No (not configured)
- **External ID:** No (not configured)
- **Description:** Optional maintenance alert associated with this request.

### Priority (Priority__c)

- **Data type:** Picklist
- **Required:** Optional (required not set)
- **Default value:** Not set in metadata
- **Picklist values:** Low; Medium; High; Critical
- **Unique:** No (not configured)
- **External ID:** No (not configured)
- **Description:** Urgency level assigned to the maintenance request.

### Problem Description (Problem_Description__c)

- **Data type:** LongTextArea
- **Length:** 32768
- **Required:** Optional (required not set)
- **Default value:** Not set in metadata
- **Unique:** No (not configured)
- **External ID:** No (not configured)
- **Description:** Description of the problem or maintenance need reported by the requester.

### Request Date (Request_Date__c)

- **Data type:** DateTime
- **Required:** Required
- **Default value:** Not set in metadata
- **Unique:** No (not configured)
- **External ID:** No (not configured)
- **Description:** Date and time when the maintenance request was submitted.

### Request ID (Request_ID__c)

- **Data type:** Text
- **Length:** 50
- **Required:** Optional (required not set)
- **Default value:** Not set in metadata
- **Unique:** Yes
- **External ID:** Yes
- **Description:** Unique request identifier for tracking and integration with external systems.

### Request Type (Request_Type__c)

- **Data type:** Picklist
- **Required:** Optional (required not set)
- **Default value:** Not set in metadata
- **Picklist values:** Corrective Maintenance; Preventive Maintenance; Inspection; Emergency Maintenance
- **Unique:** No (not configured)
- **External ID:** No (not configured)
- **Description:** Category of maintenance work being requested.

### Requested By (Requested_By__c)

- **Data type:** Lookup
- **Required:** Optional (required not set)
- **Default value:** Not set in metadata
- **Relationship:** Lookup to User
- **Delete constraint:** Not specified in XML
- **Unique:** No (not configured)
- **External ID:** No (not configured)
- **Description:** User who submitted this maintenance request.

### Required By Date (Required_By_Date__c)

- **Data type:** Date
- **Required:** Optional (required not set)
- **Default value:** Not set in metadata
- **Unique:** No (not configured)
- **External ID:** No (not configured)
- **Description:** Date by which the requested maintenance should be completed.

### Resolution Notes (Resolution_Notes__c)

- **Data type:** LongTextArea
- **Length:** 32768
- **Required:** Optional (required not set)
- **Default value:** Not set in metadata
- **Unique:** No (not configured)
- **External ID:** No (not configured)
- **Description:** Work performed and outcome recorded when the request is resolved.

### Status (Status__c)

- **Data type:** Picklist
- **Required:** Optional (required not set)
- **Default value:** Not set in metadata
- **Picklist values:** New; Submitted; Approved; Rejected; In Progress; Completed; Cancelled
- **Unique:** No (not configured)
- **External ID:** No (not configured)
- **Description:** Current approval and fulfillment status of the request.

## Technician (Technician__c)

**Purpose:** Stores technician profiles, skills, experience, availability, and user associations.

**Record name:** Name — Technician Number, Auto Number; display format TECH-{00000}. **Field metadata files:** 12.

### Technician Number (Name)

- **Data type:** Auto Number
- **Required:** Required (record name)
- **Default value:** Not set in metadata
- **Unique:** Not configured
- **External ID:** Not configured
- **Display format:** TECH-{00000}
- **Description:** Not specified in field metadata; record name is configured in object metadata.

### Active (Active__c)

- **Data type:** Checkbox
- **Required:** Optional (required not set)
- **Default value:** true
- **Unique:** No (not configured)
- **External ID:** No (not configured)
- **Description:** Indicates whether this technician is an active member of the maintenance workforce.

### Availability Status (Availability_Status__c)

- **Data type:** Picklist
- **Required:** Optional (required not set)
- **Default value:** Not set in metadata
- **Picklist values:** Available; Assigned; On Leave; Unavailable
- **Unique:** No (not configured)
- **External ID:** No (not configured)
- **Description:** Current availability of the technician for maintenance assignments.

### Certification (Certification__c)

- **Data type:** Text
- **Length:** 255
- **Required:** Optional (required not set)
- **Default value:** Not set in metadata
- **Unique:** No (not configured)
- **External ID:** No (not configured)
- **Description:** Certification or professional qualification held by the technician.

### Email (Email__c)

- **Data type:** Email
- **Required:** Optional (required not set)
- **Default value:** Not set in metadata
- **Unique:** No (not configured)
- **External ID:** No (not configured)
- **Description:** Email address used to contact the technician.

### Employment Type (Employment_Type__c)

- **Data type:** Picklist
- **Required:** Optional (required not set)
- **Default value:** Not set in metadata
- **Picklist values:** Full-Time; Part-Time; Contract
- **Unique:** No (not configured)
- **External ID:** No (not configured)
- **Description:** Employment arrangement under which the technician works.

### Experience Years (Experience_Years__c)

- **Data type:** Number
- **Precision and scale:** 3, 0
- **Required:** Optional (required not set)
- **Default value:** Not set in metadata
- **Unique:** No (not configured)
- **External ID:** No (not configured)
- **Description:** Number of full years of relevant maintenance experience.

### Phone (Phone__c)

- **Data type:** Phone
- **Required:** Optional (required not set)
- **Default value:** Not set in metadata
- **Unique:** No (not configured)
- **External ID:** No (not configured)
- **Description:** Telephone number used to contact the technician.

### Salesforce User (Salesforce_User__c)

- **Data type:** Lookup
- **Required:** Optional (required not set)
- **Default value:** Not set in metadata
- **Relationship:** Lookup to User
- **Delete constraint:** Not specified in XML
- **Unique:** No (not configured)
- **External ID:** No (not configured)
- **Description:** Optional Salesforce user account associated with this technician.

### Skills (Skills__c)

- **Data type:** LongTextArea
- **Length:** 32768
- **Required:** Optional (required not set)
- **Default value:** Not set in metadata
- **Unique:** No (not configured)
- **External ID:** No (not configured)
- **Description:** Stores the technical skills and competencies possessed by the technician.

### Specialization (Specialization__c)

- **Data type:** Picklist
- **Required:** Optional (required not set)
- **Default value:** Not set in metadata
- **Picklist values:** Mechanical; Electrical; Hydraulic; Instrumentation; Software; General Maintenance
- **Unique:** No (not configured)
- **External ID:** No (not configured)
- **Description:** Primary technical area in which the technician is trained.

### Technician ID (Technician_ID__c)

- **Data type:** Text
- **Length:** 50
- **Required:** Optional (required not set)
- **Default value:** Not set in metadata
- **Unique:** Yes
- **External ID:** Yes
- **Description:** Unique identifier for the technician, suitable for integration with external workforce systems.

### Technician Name (Technician_Name__c)

- **Data type:** Text
- **Length:** 100
- **Required:** Required
- **Default value:** Not set in metadata
- **Unique:** No (not configured)
- **External ID:** No (not configured)
- **Description:** Full name of the technician responsible for maintenance work.

## Work Order (Work_Order__c)

**Purpose:** Represents an individual maintenance activity to be performed on a machine.

**Record name:** Name — Work Order Number, Auto Number; display format WO-{00000}. **Field metadata files:** 17.

### Work Order Number (Name)

- **Data type:** Auto Number
- **Required:** Required (record name)
- **Default value:** Not set in metadata
- **Unique:** Not configured
- **External ID:** Not configured
- **Display format:** WO-{00000}
- **Description:** Not specified in field metadata; record name is configured in object metadata.

### Actual Cost (Actual_Cost__c)

- **Data type:** Currency
- **Precision and scale:** 16, 2
- **Required:** Optional (required not set)
- **Default value:** Not set in metadata
- **Unique:** No (not configured)
- **External ID:** No (not configured)
- **Description:** Final currency cost recorded for completing this work order.

### Actual Duration Hours (Actual_Duration_Hours__c)

- **Data type:** Formula (Number)
- **Precision and scale:** 18, 2
- **Required:** Optional (required not set)
- **Default value:** Not set in metadata
- **Unique:** No (not configured)
- **External ID:** No (not configured)
- **Formula expression:** IF(OR(ISBLANK(Actual_Start__c), ISBLANK(Actual_End__c)), 0, (Actual_End__c - Actual_Start__c) * 24)
- **Description:** Calculated number of hours between the actual work start and end times.

### Actual End (Actual_End__c)

- **Data type:** DateTime
- **Required:** Optional (required not set)
- **Default value:** Not set in metadata
- **Unique:** No (not configured)
- **External ID:** No (not configured)
- **Description:** Actual date and time when maintenance work finished.

### Actual Start (Actual_Start__c)

- **Data type:** DateTime
- **Required:** Optional (required not set)
- **Default value:** Not set in metadata
- **Unique:** No (not configured)
- **External ID:** No (not configured)
- **Description:** Actual date and time when maintenance work began.

### Completion Notes (Completion_Notes__c)

- **Data type:** LongTextArea
- **Length:** 32768
- **Required:** Optional (required not set)
- **Default value:** Not set in metadata
- **Unique:** No (not configured)
- **External ID:** No (not configured)
- **Description:** Outcome, observations, and follow-up notes recorded at completion.

### Estimated Cost (Estimated_Cost__c)

- **Data type:** Currency
- **Precision and scale:** 16, 2
- **Required:** Optional (required not set)
- **Default value:** Not set in metadata
- **Unique:** No (not configured)
- **External ID:** No (not configured)
- **Description:** Estimated currency cost for completing this work order.

### Machine (Machine__c)

- **Data type:** Lookup
- **Required:** Required
- **Default value:** Not set in metadata
- **Relationship:** Lookup to Machine__c
- **Delete constraint:** Restrict
- **Unique:** No (not configured)
- **External ID:** No (not configured)
- **Description:** Machine that will receive the maintenance work described by this work order.

### Maintenance Request (Maintenance_Request__c)

- **Data type:** MasterDetail
- **Required:** Required (inherent to Master-Detail)
- **Default value:** Not set in metadata
- **Relationship:** Master-Detail to Maintenance_Request__c
- **Delete constraint:** Not specified in XML
- **Unique:** No (not configured)
- **External ID:** No (not configured)
- **Description:** Parent maintenance request from which this work order was created.

### Priority (Priority__c)

- **Data type:** Picklist
- **Required:** Optional (required not set)
- **Default value:** Not set in metadata
- **Picklist values:** Low; Medium; High; Critical
- **Unique:** No (not configured)
- **External ID:** No (not configured)
- **Description:** Urgency assigned to this maintenance activity.

### Scheduled End (Scheduled_End__c)

- **Data type:** DateTime
- **Required:** Optional (required not set)
- **Default value:** Not set in metadata
- **Unique:** No (not configured)
- **External ID:** No (not configured)
- **Description:** Planned date and time for work to finish.

### Scheduled Start (Scheduled_Start__c)

- **Data type:** DateTime
- **Required:** Optional (required not set)
- **Default value:** Not set in metadata
- **Unique:** No (not configured)
- **External ID:** No (not configured)
- **Description:** Planned date and time for work to begin.

### Status (Status__c)

- **Data type:** Picklist
- **Required:** Optional (required not set)
- **Default value:** Not set in metadata
- **Picklist values:** Draft; Scheduled; In Progress; On Hold; Completed; Cancelled
- **Unique:** No (not configured)
- **External ID:** No (not configured)
- **Description:** Current scheduling and execution status of the work order.

### Technician (Technician__c)

- **Data type:** Lookup
- **Required:** Optional (required not set)
- **Default value:** Not set in metadata
- **Relationship:** Lookup to Technician__c
- **Delete constraint:** SetNull
- **Unique:** No (not configured)
- **External ID:** No (not configured)
- **Description:** Optional technician assigned to perform this work order.

### Work Description (Work_Description__c)

- **Data type:** LongTextArea
- **Length:** 32768
- **Required:** Optional (required not set)
- **Default value:** Not set in metadata
- **Unique:** No (not configured)
- **External ID:** No (not configured)
- **Description:** Detailed description of the maintenance activity to be performed.

### Work Order ID (Work_Order_ID__c)

- **Data type:** Text
- **Length:** 50
- **Required:** Optional (required not set)
- **Default value:** Not set in metadata
- **Unique:** Yes
- **External ID:** Yes
- **Description:** Unique identifier for this work order, suitable for integration with external systems.

### Work Performed (Work_Performed__c)

- **Data type:** LongTextArea
- **Length:** 32768
- **Required:** Optional (required not set)
- **Default value:** Not set in metadata
- **Unique:** No (not configured)
- **External ID:** No (not configured)
- **Description:** Record of maintenance tasks and actions actually performed.

### Work Type (Work_Type__c)

- **Data type:** Picklist
- **Required:** Optional (required not set)
- **Default value:** Not set in metadata
- **Picklist values:** Preventive; Corrective; Emergency; Inspection
- **Unique:** No (not configured)
- **External ID:** No (not configured)
- **Description:** Category of maintenance activity to be performed.

## Downtime Record (Downtime_Record__c)

**Purpose:** Records a planned or unplanned interval when a machine is unavailable for production. Each record is associated with a Work Order so downtime can be traced to the maintenance activity addressing it. Duration, production loss, and affected units provide operational and financial impact details.

**Record name:** Name — Downtime Record Number, Auto Number; display format DT-{00000}. **Field metadata files:** 11.

### Downtime Record Number (Name)

- **Data type:** Auto Number
- **Required:** Required (record name)
- **Default value:** Not set in metadata
- **Unique:** Not configured
- **External ID:** Not configured
- **Display format:** DT-{00000}
- **Description:** Not specified in field metadata; record name is configured in object metadata.

### Affected Units (Affected_Units__c)

- **Data type:** Number
- **Precision and scale:** 16, 0
- **Required:** Optional (required not set)
- **Default value:** Not set in metadata
- **Unique:** No (not configured)
- **External ID:** No (not configured)
- **Description:** Number of production units affected by this downtime event.

### Description (Description__c)

- **Data type:** LongTextArea
- **Length:** 32768
- **Required:** Optional (required not set)
- **Default value:** Not set in metadata
- **Unique:** No (not configured)
- **External ID:** No (not configured)
- **Description:** Details of the downtime incident and its operational impact.

### Downtime Duration Hours (Downtime_Duration_Hours__c)

- **Data type:** Formula (Number)
- **Precision and scale:** 18, 2
- **Required:** Optional (required not set)
- **Default value:** Not set in metadata
- **Unique:** No (not configured)
- **External ID:** No (not configured)
- **Formula expression:** IF(ISBLANK(Start_Time__c), 0, (IF(ISBLANK(End_Time__c), NOW(), End_Time__c) - Start_Time__c) * 24)
- **Description:** Calculated downtime in hours, using the current time when the downtime has not ended.

### Downtime ID (Downtime_ID__c)

- **Data type:** Text
- **Length:** 50
- **Required:** Optional (required not set)
- **Default value:** Not set in metadata
- **Unique:** Yes
- **External ID:** Yes
- **Description:** Unique identifier for this downtime record used by external systems.

### Downtime Reason (Downtime_Reason__c)

- **Data type:** Picklist
- **Required:** Optional (required not set)
- **Default value:** Not set in metadata
- **Picklist values:** Machine Breakdown; Preventive Maintenance; Electrical Failure; Mechanical Failure; Overheating; Operator Issue; Other
- **Unique:** No (not configured)
- **External ID:** No (not configured)
- **Description:** Primary cause or reason for the machine downtime.

### Downtime Type (Downtime_Type__c)

- **Data type:** Picklist
- **Required:** Optional (required not set)
- **Default value:** Not set in metadata
- **Picklist values:** Planned; Unplanned
- **Unique:** No (not configured)
- **External ID:** No (not configured)
- **Description:** Indicates whether the downtime was planned or unplanned.

### End Time (End_Time__c)

- **Data type:** DateTime
- **Required:** Optional (required not set)
- **Default value:** Not set in metadata
- **Unique:** No (not configured)
- **External ID:** No (not configured)
- **Description:** Date and time when machine downtime ends; leave blank while downtime is ongoing.

### Production Loss (Production_Loss__c)

- **Data type:** Currency
- **Precision and scale:** 16, 2
- **Required:** Optional (required not set)
- **Default value:** Not set in metadata
- **Unique:** No (not configured)
- **External ID:** No (not configured)
- **Description:** Financial value of production lost during the downtime event.

### Start Time (Start_Time__c)

- **Data type:** DateTime
- **Required:** Required
- **Default value:** Not set in metadata
- **Unique:** No (not configured)
- **External ID:** No (not configured)
- **Description:** Date and time when machine downtime begins.

### Status (Status__c)

- **Data type:** Picklist
- **Required:** Optional (required not set)
- **Default value:** Not set in metadata
- **Picklist values:** Ongoing; Completed; Cancelled
- **Unique:** No (not configured)
- **External ID:** No (not configured)
- **Description:** Current state of the downtime record.

### Work Order (Work_Order__c)

- **Data type:** Lookup
- **Required:** Required
- **Default value:** Not set in metadata
- **Relationship:** Lookup to Work_Order__c
- **Delete constraint:** Restrict
- **Unique:** No (not configured)
- **External ID:** No (not configured)
- **Description:** Required work order associated with this downtime event.

## Maintenance Plan (Maintenance_Plan__c)

**Purpose:** Defines recurring maintenance activities for a specific machine. It records the activity type, recurrence frequency, effective and upcoming dates, estimated time and cost, and procedures. This supports consistent preventive maintenance scheduling and helps identify overdue work.

**Record name:** Name — Maintenance Plan Number, Auto Number; display format MP-{00000}. **Field metadata files:** 12.

### Maintenance Plan Number (Name)

- **Data type:** Auto Number
- **Required:** Required (record name)
- **Default value:** Not set in metadata
- **Unique:** Not configured
- **External ID:** Not configured
- **Display format:** MP-{00000}
- **Description:** Not specified in field metadata; record name is configured in object metadata.

### Days Until Next Maintenance (Days_Until_Next_Maintenance__c)

- **Data type:** Formula (Number)
- **Precision and scale:** 18, 0
- **Required:** Optional (required not set)
- **Default value:** Not set in metadata
- **Unique:** No (not configured)
- **External ID:** No (not configured)
- **Formula expression:** IF(ISBLANK(Next_Maintenance_Date__c), 0, Next_Maintenance_Date__c - TODAY())
- **Description:** Calculated days remaining until the next maintenance date; negative values indicate overdue maintenance.

### Estimated Cost (Estimated_Cost__c)

- **Data type:** Currency
- **Precision and scale:** 16, 2
- **Required:** Optional (required not set)
- **Default value:** Not set in metadata
- **Unique:** No (not configured)
- **External ID:** No (not configured)
- **Description:** Estimated currency expense for the planned maintenance.

### Estimated Duration Hours (Estimated_Duration_Hours__c)

- **Data type:** Number
- **Precision and scale:** 8, 2
- **Required:** Optional (required not set)
- **Default value:** Not set in metadata
- **Unique:** No (not configured)
- **External ID:** No (not configured)
- **Description:** Estimated number of hours needed to complete the planned maintenance.

### Frequency (Frequency__c)

- **Data type:** Picklist
- **Required:** Optional (required not set)
- **Default value:** Not set in metadata
- **Picklist values:** Daily; Weekly; Monthly; Quarterly; Half-Yearly; Yearly
- **Unique:** No (not configured)
- **External ID:** No (not configured)
- **Description:** Interval at which the planned maintenance should recur.

### Instructions (Instructions__c)

- **Data type:** LongTextArea
- **Length:** 32768
- **Required:** Optional (required not set)
- **Default value:** Not set in metadata
- **Unique:** No (not configured)
- **External ID:** No (not configured)
- **Description:** Maintenance procedures and instructions to follow when carrying out this plan.

### Last Maintenance Date (Last_Maintenance_Date__c)

- **Data type:** Date
- **Required:** Optional (required not set)
- **Default value:** Not set in metadata
- **Unique:** No (not configured)
- **External ID:** No (not configured)
- **Description:** Date when maintenance under this plan was most recently performed.

### Machine (Machine__c)

- **Data type:** Lookup
- **Required:** Required
- **Default value:** Not set in metadata
- **Relationship:** Lookup to Machine__c
- **Delete constraint:** Restrict
- **Unique:** No (not configured)
- **External ID:** No (not configured)
- **Description:** Machine covered by this maintenance plan.

### Maintenance Plan ID (Maintenance_Plan_ID__c)

- **Data type:** Text
- **Length:** 50
- **Required:** Optional (required not set)
- **Default value:** Not set in metadata
- **Unique:** Yes
- **External ID:** Yes
- **Description:** Unique identifier for the maintenance plan used by external systems.

### Next Maintenance Date (Next_Maintenance_Date__c)

- **Data type:** Date
- **Required:** Required
- **Default value:** Not set in metadata
- **Unique:** No (not configured)
- **External ID:** No (not configured)
- **Description:** Scheduled date for the next maintenance activity under this plan.

### Plan Type (Plan_Type__c)

- **Data type:** Picklist
- **Required:** Optional (required not set)
- **Default value:** Not set in metadata
- **Picklist values:** Preventive Maintenance; Inspection; Lubrication; Calibration
- **Unique:** No (not configured)
- **External ID:** No (not configured)
- **Description:** Planned maintenance activity covered by this plan.

### Start Date (Start_Date__c)

- **Data type:** Date
- **Required:** Required
- **Default value:** Not set in metadata
- **Unique:** No (not configured)
- **External ID:** No (not configured)
- **Description:** Date when this maintenance plan becomes effective.

### Status (Status__c)

- **Data type:** Picklist
- **Required:** Optional (required not set)
- **Default value:** Not set in metadata
- **Picklist values:** Active; Paused; Completed; Cancelled
- **Unique:** No (not configured)
- **External ID:** No (not configured)
- **Description:** Current lifecycle status of the maintenance plan.

## Metadata gaps

Fields with no field-level description:

- Production_Line__c.Name — Not specified in field metadata; record name is configured in object metadata.
- Machine__c.Name — Not specified in field metadata; record name is configured in object metadata.
- Sensor_Reading__c.Name — Not specified in field metadata; record name is configured in object metadata.
- Maintenance_Alert__c.Name — Not specified in field metadata; record name is configured in object metadata.
- Maintenance_Request__c.Name — Not specified in field metadata; record name is configured in object metadata.
- Technician__c.Name — Not specified in field metadata; record name is configured in object metadata.
- Work_Order__c.Name — Not specified in field metadata; record name is configured in object metadata.
- Downtime_Record__c.Name — Not specified in field metadata; record name is configured in object metadata.
- Maintenance_Plan__c.Name — Not specified in field metadata; record name is configured in object metadata.

Delete constraints are copied exactly from the relationship metadata. An omitted value is reported as Not specified in XML.


## Relationship and consistency observations

- There is no direct relationship from Maintenance_Request__c to Technician__c in the inspected field metadata. Requested_By__c is a Lookup to User.
- Work_Order__c has separate relationships to Maintenance_Request__c and Machine__c. The metadata does not enforce that a work order's Machine__c matches the machine on its Maintenance_Request__c.
- Delete constraints omitted from relationship XML remain marked as not specified; no delete behavior is inferred.
