# Epic C – Record Access and Permission Verification

Project: Intelligent Real-Time Predictive Maintenance & Production Downtime Management System  
Org: `MaintenanceOrg`  
Status: Permission Sets deployed; this document consolidates existing local permission matrices with record-access analysis. No access tests were performed in this task.

## Consolidated object CRUD matrix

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

## Final recommended record-sharing design

### Baseline and limits

The stated MaintenanceOrg baseline is Private OWD for independently shareable manufacturing objects. `Work_Order__c` is `ControlledByParent` because `Maintenance_Request__c` is Master-Detail; its effective access follows the Private parent and it cannot receive an independent sharing-rule grant. Local source matches this model: Private for the other eight objects and ControlledByParent for Work Order. Grant Access Using Hierarchies is enabled per the supplied configuration. The hierarchy gives Maintenance Managers access to records owned below them; it does not grant a sibling Production Manager access to Maintenance Manager branch records and does not follow technician assignment lookups.

Permission Sets provide object CRUD and FLS ceilings, not row access. A share cannot grant more than the user's object permission. Current manager object CRUD on `Sensor_Reading__c` is Read only, so the Manager's row access there can only be read. Existing Technician and Production Manager CRUD/FLS likewise remain additional limits; this design does not change them.

### Recommended access by object

`R` = read; `RW` = read/write row access, still capped by object CRUD/FLS; `Assigned` = only records needed for active assigned work. “No row grant” means Private OWD remains the only baseline besides ownership/hierarchy.

| Object | Maintenance Manager | Maintenance Technician | Production Manager | Recommended grant mechanism |
|---|---|---|---|---|
| `Production_Line__c` | RW across operational lines | R for lines of assigned machines, if needed for job context | RW for production lines in scope | Manager and Production Manager sharing rules; explicit assignment share for Technician context |
| `Machine__c` | RW across managed machines | R for assigned machines | RW for production machines in scope | Manager/Production Manager sharing rules; assignment share to Technician |
| `Sensor_Reading__c` | R across readings (CRUD cap) | R for assigned machines' readings when needed | R for production machines' readings | Manager/Production Manager sharing rules; assignment share by related Machine |
| `Maintenance_Alert__c` | RW across alerts | R for assigned machines' alerts; allow only needed acknowledgement edits if business policy requires | R for production-relevant alerts | Manager/Production Manager sharing rules; assignment share by related Machine |
| `Maintenance_Request__c` | RW across maintenance requests | RW for requests containing assigned work | R for production-scope requests; RW only if PMs must edit parent requests | Manager/Production Manager sharing rules; dynamic assignment share to Technician |
| `Technician__c` | RW for technician administration | R for their own Technician record only if needed | No row grant; do not expose technician administration | Manager sharing rule; optional self-record share to mapped User |
| `Work_Order__c` | Follows parent Request; operational access through shared Requests | Follows the assigned Request; only assigned work orders | Follows production-scope Request shares | Share `Maintenance_Request__c`; no independent Work Order sharing rule |
| `Downtime_Record__c` | RW across downtime records | RW only for downtime tied to assigned work, if technicians must update it | RW for production-scope downtime | Separate manager/Production Manager rules and direct assignment share; Lookup does not inherit Work Order access |
| `Maintenance_Plan__c` | RW across maintenance plans | R for plans covering assigned machines, if needed | RW for production-scope plans | Manager/Production Manager rules; assignment share by related Machine |

The exact “production scope” criterion should be defined before rule creation (for example, a set of production lines or machines). Do not share all `Technician__c` rows with Production Managers. If they need to see the technician assigned to an accessible Work Order, share only the referenced Technician row read-only, or provide a minimal display field through an approved UI design.

### Sharing rules versus assignment-driven sharing

**Maintenance Managers:** hierarchy access is sufficient only for records owned by users in the Technician role (and other descendant roles). For records created by integration users, import users, or sibling roles, add sharing rules to a Maintenance Manager public group/role for every independently shareable object that needs broad manager visibility: Production Line, Machine, Sensor Reading, Maintenance Alert, Maintenance Request, Technician, Downtime Record, and Maintenance Plan. Use Read/Write only where the Permission Set and operational duties justify it; Sensor Reading is Read only under current CRUD. Define owner-role coverage or a reliable ownership process so the rules do not miss records. Work Orders become accessible through Maintenance Request sharing.

**Production Managers:** use owner-based or criteria-based rules to a Production Manager group for only the defined production scope. Apply them to Production Line, Machine, Downtime Record, and Maintenance Plan with Read/Write only where the Permission Set and production duties justify editing; share Sensor Reading, Maintenance Alert, and Maintenance Request read-only by default. Do not share `Technician__c` broadly. Work Orders are exposed only through shares on qualifying Maintenance Requests. Because Work Order is ControlledByParent, sharing a Request also exposes its child Work Orders at the parent's access level; this is a deliberate consequence and should be tested against the intended Production Manager view/edit need.

**Maintenance Technicians:** ordinary role hierarchy does not meet assignment-based access. `Work_Order__c.Technician__c` points to a Technician record, whose `Salesforce_User__c` lookup identifies the user; neither lookup grants sharing. Use a bulk-safe assignment automation, preferably Flow invoking an Apex-managed sharing service, to grant the mapped User access to the necessary records when a Work Order is assigned and revoke it when reassigned, unassigned, or no longer active. Share the `Maintenance_Request__c` parent to provide Work Order access; separately share `Downtime_Record__c` records because `Downtime_Record__c.Work_Order__c` is a Lookup. Grant read-only access to the assigned Machine and, only when required, its Production Line, Sensor Readings, Alerts, and Maintenance Plan. Grant access to the mapped Technician row only if the user's own profile record needs to be visible. Use Apex sharing reasons for durable custom-object shares where available, enforce CRUD/FLS in automation, and make the logic bulk-safe and idempotent.

Apex-managed sharing is recommended for the dynamic per-user assignment path because standard declarative sharing rules cannot target the user reached through that lookup chain. If the business instead adopts record ownership or fixed role/group assignment, that model may avoid Apex sharing, but it must still explicitly address Downtime Records and any related lookup records the technician needs.

### Implementation sequence

1. Define object-by-object owner groups and the exact production scope; confirm whether Production Managers may edit Maintenance Requests and therefore their child Work Orders.
2. Create/confirm Maintenance Manager and Production Manager public groups and their role membership. Use hierarchy sharing for technician-owned records; add targeted manager and production sharing rules for records outside those ownership branches.
3. Implement assignment mapping from `Technician__c.Salesforce_User__c` and assignment grant/revocation automation. Share the Maintenance Request parent, relevant lookup-linked records, and Downtime Records independently.
4. Review the existing eight org sharing-rule components and their actual criteria/targets before adding rules, avoiding duplicates or broader-than-needed grants. Work Order should not have its own rule.
5. With approved test users and Permission Set assignments, test owner, manager hierarchy, sibling Production Manager, assigned/unassigned technician, reassignment, closed work, and Work Order/Downtime visibility. Capture evidence only after results are observed.
## Declarative sharing implementation status

No sharing-rule XML was created. The project currently has no local `sharingRules/` source folder, and the documented design does not identify owner roles/groups or a concrete production-scope criterion. Creating owner-based rules without that source ownership coverage could miss records; creating an all-record or guessed criteria rule would broaden access beyond the approved matrix. Existing role labels alone also do not establish Salesforce role developer names or group membership for metadata targets.

| Object | Maintenance Manager declarative rule | Production Manager declarative rule | Status / reason |
|---|---|---|---|
| `Production_Line__c` | Pending for records not already visible through hierarchy/ownership | Pending until production-line scope and source owners are defined | No safe owner set or scope criterion provided |
| `Machine__c` | Pending for records outside the Maintenance Manager hierarchy | Pending until production machine scope and owners are defined | No safe owner set or scope criterion provided |
| `Sensor_Reading__c` | Pending for readings outside the hierarchy; read-only CRUD ceiling | Pending for production-scope readings | Owners/scope unknown; sharing cannot exceed read-only CRUD |
| `Maintenance_Alert__c` | Pending for alerts outside the hierarchy | Pending for production-relevant alerts | Owners/scope unknown |
| `Maintenance_Request__c` | Pending for requests outside the hierarchy | Pending; parent access will also expose child Work Orders | Owners/scope and desired parent/child edit level unknown |
| `Technician__c` | Pending for records outside the hierarchy; manager administration is in the matrix | No rule; avoids exposing technician administration | Manager owner sources unknown; do not share to Production Manager |
| `Work_Order__c` | No independent rule; inherits from Maintenance Request | No independent rule; inherits from Maintenance Request | `ControlledByParent`; any grant must be made on the parent |
| `Downtime_Record__c` | Pending for records outside the hierarchy | Pending for production-scope downtime | Lookup to Work Order does not inherit access; owners/scope unknown |
| `Maintenance_Plan__c` | Pending for plans outside the hierarchy | Pending for production-scope plans | Owners/scope unknown |

The existing role hierarchy already grants Maintenance Managers access to records owned by Maintenance Technicians below them, when those technicians are the owners. A separate rule from the Technician role to the Maintenance Manager role for those same records would be redundant. Records owned by integration users, import users, sibling roles, or other roles remain pending until their ownership model is documented. No Public Groups were created, and no Apex-managed sharing was implemented.
## What remains unverified

- No separate Maintenance Manager, Maintenance Technician, and Production Manager test users were created or assigned Permission Sets, as instructed. Effective CRUD/FLS and row-level access therefore have not been exercised in UI or API.
- The supplied org OWD and hierarchy settings were not independently queried in this task.
- The sharing-rule component listing did not expose rule contents or targets; active sharing behavior is unverified.
- Permission Set XML describes grants but cannot prove effective access after additive Profile, Permission Set, Permission Set Group, and license effects.
- Existing prior inspection found no Standard User Profile grants on these manufacturing fields and no other manufacturing Permission Set grants, but those findings are reused from the prior report, not re-audited here. System Administrator access remains outside scope and unchanged.

## Concise screenshot evidence checklist

Capture actual Salesforce Setup screenshots; do not treat this checklist as evidence of completed tests.

- [ ] Sharing settings showing Private OWD for the eight independently shareable objects and ControlledByParent for Work_Order__c.
- [ ] Grant Access Using Hierarchies setting for the custom objects.
- [ ] Manufacturing role hierarchy showing the three roles and parent-child placement.
- [ ] Each of the three Permission Sets: object CRUD for all nine objects, representative FLS (including formula/system-generated fields and `Work_Order__c.Work_Performed__c`), and tab visibility.
- [ ] Sharing Rules pages for each object with rules, including rule criteria and target roles/groups; document objects with no rules.
- [ ] Controlled test-user results for each role: owned records, records owned by a subordinate, sibling-role records, assigned/unassigned Work Orders, and related Downtime Records. These require approved test users and Permission Set assignments before evidence can be captured.

## Completion status

Completed: consolidated CRUD/FLS matrices; OWD comparison; final role-based sharing recommendation for all nine objects; evidence checklist.  
Outstanding: define source-owner coverage and production scope; confirm Production Manager parent/Work Order edit expectations; inspect any org rule contents before adding rules; implement only after criteria and targets are approved; test using separate users and assignments.  
Blocker: effective-access tests require separate test users and Permission Set assignments, which are out of scope. No blocker prevents preparing this design.