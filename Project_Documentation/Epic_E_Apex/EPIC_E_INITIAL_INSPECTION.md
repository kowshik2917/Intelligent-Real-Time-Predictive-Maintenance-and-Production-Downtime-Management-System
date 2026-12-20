# Epic E – Initial Salesforce Project and Org Inspection

**Project:** Intelligent Real-Time Predictive Maintenance & Production Downtime Management System  
**Org alias:** `MaintenanceOrg`  
**Inspection date:** 2026-12-18  
**Scope:** Read-only project and org inspection; no Apex or Salesforce configuration changed.

## 1. Project structure and configuration

- **Salesforce DX project root:** `PredictiveMaintenance/` (the current project directory).
- `force-app/main/default/` contains `objects/`, `flows/`, and `permissionsets/`. Object folders contain object metadata, custom field metadata, and validation rules.
- No local `classes/` or `triggers/` source directory/files were found. No local Apex test classes were found.
- Other project folders include `config/`, `data/`, `manifest/`, `scripts/`, `results/`, and `Project_Documentation/`.
- `sfdx-project.json`: project name `PredictiveMaintenance`, default package directory `force-app`, source API version **68.0**, login URL `https://login.salesforce.com`.

## 2. Org metadata inspection method and scope

Used Salesforce CLI read-only metadata listings, targeted metadata retrieval, Tooling API queries for Flow versions, and SOQL queries for profile/Permission Set permissions. Retrieved copies were placed under the operating-system temporary directory for inspection; existing project source and org configuration were not changed.

The org contains 14 custom objects ending in `__c`. All nine expected manufacturing objects below are present; the other five are `department__c`, `Enrollment__c`, `faculty__c`, `software_course__c`, and `student__c` and are unrelated to this Epic. The nine manufacturing objects' custom-field API-name sets match local source (no local-only or org-only fields found). Each object also has its standard `Name` record field.

| Object label | Verified API name | Name field type | Custom field API names from org metadata |
|---|---|---|---|
| Production Line | `Production_Line__c` | Text | `Department__c`, `Description__c`, `Installation_Date__c`, `Line_Code__c`, `Location__c`, `Status__c` |
| Machine | `Machine__c` | Text | `Installation_Date__c`, `Last_Maintenance_Date__c`, `Machine_Code__c`, `Machine_Type__c`, `Manufacturer__c`, `Model_Number__c`, `Operating_Hours__c`, `Production_Line__c`, `Status__c` |
| Sensor Reading | `Sensor_Reading__c` | Auto Number | `Data_Source__c`, `Machine__c`, `Maximum_Threshold__c`, `Minimum_Threshold__c`, `Reading_ID__c`, `Reading_Timestamp__c`, `Sensor_Status__c`, `Sensor_Type__c`, `Sensor_Value__c`, `Unit__c` |
| Maintenance Alert | `Maintenance_Alert__c` | Auto Number | `Acknowledged_By__c`, `Acknowledged_Date__c`, `Alert_Age_Hours__c`, `Alert_ID__c`, `Alert_Status__c`, `Alert_Type__c`, `Description__c`, `Detected_Date__c`, `Machine__c`, `Resolution_Notes__c`, `Sensor_Reading__c`, `Severity__c` |
| Maintenance Request | `Maintenance_Request__c` | Auto Number | `Completed_Date__c`, `Estimated_Cost__c`, `Failure_Category__c`, `Machine__c`, `Maintenance_Alert__c`, `Priority__c`, `Problem_Description__c`, `Request_Date__c`, `Request_ID__c`, `Request_Type__c`, `Requested_By__c`, `Required_By_Date__c`, `Resolution_Notes__c`, `Status__c` |
| Technician | `Technician__c` | Auto Number | `Active__c`, `Availability_Status__c`, `Certification__c`, `Email__c`, `Employment_Type__c`, `Experience_Years__c`, `Phone__c`, `Salesforce_User__c`, `Skills__c`, `Specialization__c`, `Technician_ID__c`, `Technician_Name__c` |
| Work Order | `Work_Order__c` | Auto Number | `Actual_Cost__c`, `Actual_Duration_Hours__c`, `Actual_End__c`, `Actual_Start__c`, `Completion_Notes__c`, `Estimated_Cost__c`, `Machine__c`, `Maintenance_Request__c`, `Priority__c`, `Scheduled_End__c`, `Scheduled_Start__c`, `Status__c`, `Technician__c`, `Work_Description__c`, `Work_Order_ID__c`, `Work_Performed__c`, `Work_Type__c` |
| Downtime Record | `Downtime_Record__c` | Auto Number | `Affected_Units__c`, `Description__c`, `Downtime_Duration_Hours__c`, `Downtime_ID__c`, `Downtime_Reason__c`, `Downtime_Type__c`, `End_Time__c`, `Production_Loss__c`, `Start_Time__c`, `Status__c`, `Work_Order__c` |
| Maintenance Plan | `Maintenance_Plan__c` | Auto Number | `Days_Until_Next_Maintenance__c`, `Estimated_Cost__c`, `Estimated_Duration_Hours__c`, `Frequency__c`, `Instructions__c`, `Last_Maintenance_Date__c`, `Machine__c`, `Maintenance_Plan_ID__c`, `Next_Maintenance_Date__c`, `Plan_Type__c`, `Start_Date__c`, `Status__c` |

## 3. Apex classes, triggers, and tests

### Local project

No Apex classes, triggers, or Apex tests exist in the local Salesforce source tree. Therefore no existing local Apex implementation needs to be preserved or extended.

### Connected org

The org metadata listing contains 11 Apex classes:

`DML`, `FutureExample`, `helloWorld`, `devedapp__PostInstallScript`, `devedapp__PostInstallScriptTest`, `devedapp__DeveloperEditionUtilsTest`, `exeexample`, `operators`, `devedapp__DeveloperEditionUtils`, `AccountTriggerHandler`, `hello`.

It contains two active triggers:

| Trigger | Target | Status | Relevance |
|---|---|---|---|
| `AccountTrigger` | `Account` | Active | Account-only logic; no manufacturing API references found. |
| `StudentTrigger` | `student__c` | Active | Student/academic logic; unrelated to manufacturing. |

No retrieved org class or trigger source referenced any of the nine manufacturing object or field API names. No manufacturing Apex test class was found. The two `devedapp__...Test` classes are in the existing managed namespace and are unrelated to this project's objects.

## 4. Flow inventory and actual activation

Tooling API `FlowDefinition` / `Flow` version results were used to distinguish the active version from the latest version. There are seven org Flow definitions; the four unrelated entries are included to make the inventory complete.

| Flow | Active status/version | Latest version | Actual manufacturing behavior / notes |
|---|---|---|---|
| `Maintenance_Alert_Create_Request` | Active, v1 | v2 Draft | On alert create/update entering High or Critical, checks for an existing Maintenance Request linked to the alert; if none, creates a New Corrective Maintenance Request, maps Machine, Alert, Severity-to-Priority, Description, Owner and request date, and uses `AUTO-ALERT-{Alert.Id}` as unique Request ID. The active v1 metadata was separately retrieved and checked. **Do not duplicate this behavior in Apex.** |
| `Work_Order_Require_Completion_Notes` | Active, v1 | v1 Active | Before-save when Work Order status is Completed; blocks save if `Completion_Notes__c` is null. Whitespace-only notes have not been runtime tested. |
| `Work_Order_Update_Machine_Status` | Active, v2 | v2 Active | Sets Machine to Under Maintenance when Work Order enters In Progress. When a Work Order completes, checks for other same-Machine Work Orders in Scheduled, In Progress, or On Hold; restores Operational only if none remain and the Machine is Under Maintenance. Concurrent completion races are not serialized by this Flow. |
| `sfdc_default_ReportExport_Protection_Flow` | No active version | Latest version exists | Transaction Security Flow for `ReportEvent`; unrelated. |
| `welcome_to_anits` | Active | Active latest | Screen Flow; no record trigger/object specified in its start metadata. |
| `Industry_flow` | Active | Active latest | Before-save record-triggered Flow on `Account`; unrelated. |
| `deleteflow` | Active | Active latest | Scheduled Flow on `department__c`; unrelated to manufacturing objects. |

**Source drift:** the local `Maintenance_Alert_Create_Request.flow-meta.xml` is Draft. The org has active v1 and newer Draft v2. Local source is therefore not an exact representation of the active Flow version; retrieve/compare versions before changing or deploying it. The other two local Flow files correspond to active org versions.

## 5. Validation rules and approvals

### Active validation rules

All six listed rules are active in org metadata:

| Object | Rule | Enforced behavior |
|---|---|---|
| `Sensor_Reading__c` | `Minimum_Threshold_Cannot_Exceed_Maximum` | Prevents minimum threshold from exceeding maximum threshold. |
| `Work_Order__c` | `Prevent_Invalid_Actual_Work_Dates` | Prevents Actual End before Actual Start when both are supplied. |
| `Work_Order__c` | `Prevent_Invalid_Scheduled_Work_Dates` | Prevents Scheduled End before Scheduled Start when both are supplied. |
| `Work_Order__c` | `Prevent_Invalid_WO_Status_Transition` | Enforces configured Work Order lifecycle; Completed and Cancelled are terminal. |
| `Downtime_Record__c` | `Prevent_Invalid_Downtime_Dates` | Prevents End Time before Start Time when both are supplied. |
| `Maintenance_Plan__c` | `Prevent_Next_Maintenance_Before_Start` | Prevents Next Maintenance Date before Start Date. |

The two Epic D rules are also present locally with active flags. Metadata status does not establish runtime behavior; no save-time test was run in this inspection.

### Active Approval Processes

Both processes are active on `Maintenance_Request__c`; criteria and outcomes were read from org ApprovalProcess and Workflow metadata, not inferred from older documentation.

| Process order | Process | Entry criterion | Final approval / rejection |
|---|---|---|---|
| 1 | `High_Cost_Maintenance_Approval` | `Estimated_Cost__c > 500` (org currency is USD) | Field updates set Status to `Approved` / `Rejected`. |
| 2 | `Critical_Maintenance_Approval` | `Priority__c = Critical` | Field updates set Status to `Approved` / `Rejected`. |

Both route to the same active user whose profile is System Administrator; the configured step is user-assigned (not a Maintenance Manager role). Requests are submitted by the owner, cannot be recalled, are locked on final approval, and are editable by administrators while in process. Rejection actions unlock records. The threshold is **$500 USD**, materially different from the earlier ₹50,000 proposal; confirm business intent. Because process 1 precedes process 2, test how a Critical request over $500 is routed when both criteria match.

No ApprovalProcess metadata is present in the local project. Do not duplicate approval routing/status updates in Apex.

## 6. Relationships relevant to Apex

- `Machine__c.Production_Line__c` — Lookup to `Production_Line__c`.
- `Sensor_Reading__c.Machine__c` — required Lookup to `Machine__c`.
- `Maintenance_Alert__c.Machine__c` — required Lookup to `Machine__c`; `Sensor_Reading__c` — optional Lookup to `Sensor_Reading__c`; `Acknowledged_By__c` — optional Lookup to User.
- `Maintenance_Request__c.Machine__c` — required Lookup to Machine; `Maintenance_Alert__c` — optional Lookup to Alert; `Requested_By__c` — optional Lookup to User.
- `Technician__c.Salesforce_User__c` — optional Lookup to User.
- `Work_Order__c.Maintenance_Request__c` — Master-Detail to Maintenance Request; `Machine__c` — required Lookup; `Technician__c` — optional Lookup.
- `Downtime_Record__c.Work_Order__c` — required Lookup to Work Order.
- `Maintenance_Plan__c.Machine__c` — required Lookup to Machine.

## 7. Security and sharing baseline

### Org OWD and sharing-rule state

Org-retrieved CustomObject metadata differs from local source:

| Objects | Local sharing model | Org sharing model |
|---|---|---|
| `Production_Line__c`, `Machine__c`, `Sensor_Reading__c`, `Maintenance_Alert__c`, `Maintenance_Request__c`, `Technician__c`, `Maintenance_Plan__c`, `Downtime_Record__c` | Private | **ReadWrite** |
| `Work_Order__c` | ControlledByParent | ControlledByParent |

No owner- or criteria-based explicit sharing rules were found for these nine objects. The eight-object ReadWrite setting conflicts with the project's previously documented Private OWD and exposes records more broadly to users who have object read access. This is a high-priority security/configuration discrepancy; Apex must not treat local Private metadata as the org's actual record-sharing behavior.

### Deployed manufacturing Permission Sets

The org lists 10 Permission Sets. Only the three manufacturing Permission Sets below have object CRUD entries for these nine manufacturing objects; the other seven do not grant CRUD on these objects. All nine custom-object tabs are Visible in each manufacturing set. None grants object Delete, View All Fields, View All Records, or Modify All Records. No Apex class access entries are configured in these sets.

CRUD notation: `C` create, `R` read, `E` edit, `D` delete. `—` means denied.

| Object | Maintenance Manager | Maintenance Technician | Production Manager |
|---|---|---|---|
| `Production_Line__c` | CRE | R | CRE |
| `Machine__c` | CRE | R | CRE |
| `Sensor_Reading__c` | R | R | R |
| `Maintenance_Alert__c` | CRE | RE | RE |
| `Maintenance_Request__c` | CRE | CRE | RE |
| `Technician__c` | CRE | R | R |
| `Work_Order__c` | CRE | RE | CRE |
| `Downtime_Record__c` | CRE | CRE | CRE |
| `Maintenance_Plan__c` | CRE | R | CRE |

All three Permission Sets are currently **unassigned** (zero matching `PermissionSetAssignment` records), so this matrix describes configured grants, not effective access for named users. This was also confirmed by checking assignments to all Permission Sets with manufacturing CRUD entries. Field permission entry counts are Manager 80 (57 editable, 23 read-only), Technician 67 (22 editable, 45 read-only), Production Manager 80 (44 editable, 36 read-only). Formula and Auto Number fields are not granted editability in these entries. The Technician set grants Read/Edit to `Work_Order__c.Work_Performed__c`, consistent with technicians recording completed work.

### Profile-owned grants

Read-only SOQL returned profile-owned object permissions for two profiles:

- **System Administrator:** full CRUD, View All Records and Modify All Records on all nine objects. This is expected admin access; do not weaken it for Epic E.
- **Analytics Cloud Integration User:** Read and View All Records on all nine objects; no Create/Edit/Delete grants. This is a broad record-visibility grant that Apex must respect.
- **Standard User:** no explicit profile-owned ObjectPermissions or FieldPermissions rows were returned for the nine objects. Other profile and user combinations still depend on assignment and permission aggregation.

No current assignments to the three manufacturing Permission Sets were returned. User-level effective access should be evaluated under dedicated non-admin test users before Apex security tests; no such test user access was assumed.

### Apex security requirements

New Apex should default to `with sharing` or `inherited sharing`, use user-mode SOQL/DML (`WITH USER_MODE`, `AccessLevel.USER_MODE`) where user-authorized behavior is intended, and use `Security.stripInaccessible` or explicit CRUD/FLS checks for paths that must support older APIs. Do not elevate to system mode to bypass the unassigned Permission Sets or the actual org sharing configuration. Triggers run in system context, so service code must make its access policy explicit. Apex class access must be granted narrowly if new callable classes are introduced.

## 8. Business logic already handled declaratively

Avoid duplicating these behaviors in Apex:

1. High/Critical Alert → one Maintenance Request, with existing-link lookup and deterministic unique Request ID (active Flow v1).
2. Work Order start/completion → Machine status changes and active Work Order check (active Flow v2).
3. Completed Work Order requires Completion Notes (active before-save Flow).
4. Scheduled/actual Work Order dates, downtime dates, maintenance-plan dates, sensor thresholds and Work Order status transitions (six active validation rules).
5. High-cost and Critical Maintenance Request approval routing and final status updates (two active approval processes).
6. `Sensor_Status__c`, `Alert_Age_Hours__c`, `Actual_Duration_Hours__c`, `Downtime_Duration_Hours__c`, and `Days_Until_Next_Maintenance__c` are formula fields; do not calculate or write them in Apex.

No Maintenance Plan scheduled reminder Flow or manufacturing Apex currently exists in the org. The four reminder-deduplication fields proposed in prior Epic D discussions are not present in either local or org field metadata. Reminder implementation is a separate design dependency, not a reason to duplicate existing business logic.

## 9. Recommended Epic E Apex architecture

There is **no confirmed requirement that currently requires Apex** for the implemented alert, Work Order, completion-note, validation, or approval behavior. Start with a specific Apex use case and do not add a trigger solely to mirror existing Flows.

### E1 – Apex foundation and security baseline

Before feature code, define a narrow trigger/service pattern, bulk processing conventions, error handling and test data factories. Use explicit sharing and user-mode access as described above. Avoid generic frameworks unless more than one real use case needs them.

### E2 – Sensor and alert processing

Keep threshold comparison and status calculation in existing formula/Flow logic. If IoT ingestion or multi-record correlation later exceeds Flow limits, build a bulk-safe service for only the missing calculation and call it from the ingestion boundary. Define transaction, retry and idempotency behavior before implementation.

### E3 – Concurrency or scheduled processing gaps

First test simultaneous Work Order completions. If the Machine restoration race is reproducible and unacceptable, implement a narrowly scoped Apex lock/recheck service for that transition. Preventive reminders are currently absent and lack durable deduplication fields; prefer a Scheduled-Triggered Flow after the data/recipient design is approved, and choose Schedulable/Batch Apex only if volume or transactional requirements exceed Flow capabilities.

### E4 – Tests, observability and release

Create Apex tests for any approved E1–E3 service, covering bulk input, CRUD/FLS, sharing, duplicate/retry behavior, errors and concurrency assumptions. Use non-admin test users and verify Permission Set assignment. Deploy only scoped components after validation and review. Capture execution evidence; do not treat metadata validation as runtime proof.

## 10. Missing information and blockers

1. **High priority:** reconcile org OWD `ReadWrite` against local/documented `Private` for eight objects. This inspection made no changes.
2. Align local Alert Flow source (latest v2 Draft) with the org's active v1 before future edits or deployment.
3. Confirm the business approval threshold: active metadata is `$500 USD`, not the earlier ₹50,000 proposal. Test process order/overlap for high-cost Critical requests.
4. Permission Sets are deployed but unassigned. Identify appropriate test users and assign access through the approved process before end-user access testing.
5. Reminder recipient, durable deduplication data and reminder delivery mechanism remain unspecified/unimplemented.
6. Apex logic should not be built until the intended Epic E user stories and acceptance criteria identify a concrete gap.

## 11. Inspection conclusion

The org has all nine expected objects and the same custom field API-name sets as the project. It already has three active manufacturing Flows (with a newer Draft Alert Flow version), six active validation rules and two active Maintenance Request approval processes. No manufacturing Apex exists locally or in the org. Declarative automation covers the current Epic D business rules; Apex should be limited to a demonstrated concurrency, volume, or transactional requirement. The largest immediate concerns are the org/local OWD mismatch, the Draft latest Alert Flow version, the $500 USD approval threshold, and unassigned manufacturing Permission Sets.

