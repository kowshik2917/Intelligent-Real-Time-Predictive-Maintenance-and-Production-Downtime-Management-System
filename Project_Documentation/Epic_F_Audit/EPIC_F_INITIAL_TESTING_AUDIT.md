# Epic F – Initial Salesforce Testing Audit

**Project:** Intelligent Real-Time Predictive Maintenance & Production Downtime Management System  
**Org:** `MaintenanceOrg`  
**Audit date:** 2026-12-18  
**Scope:** Read-only local source and org audit. No Salesforce records, settings, or metadata were changed.

## Evidence and scope

Local source was inspected under `force-app/main/default/`. Org inventories and test/coverage data were queried with Salesforce CLI Tooling API. The latest available detailed deployment test report inspected was check-only validation `0AfjV000007LlEPSA0` (completed 2026-12-18 16:18:41 UTC). Prior Epic E metadata inspection findings are reused where active Flow versions or approval metadata were already retrieved. This report distinguishes local source from org state because they differ for Flow versions.

## 1. Apex inventory

### Local project

| Component | Kind | Local status/configuration | Test relationship |
|---|---|---|---|
| `SensorReadingIngestionRest` | Production class | `Active`, API 68.0 | Invoked by `SensorReadingIngestionRestTest` through `RestContext`. |
| `SensorReadingIngestionService` | Production class | `Active`, API 68.0 | Exercised through the REST test's calls to `handlePost`; its `ingest` method is not tested by a separate test class. |
| `SensorReadingIngestionRestTest` | Test class | `Active`, API 68.0 | Tests both production classes. |

No Apex triggers or coverage-result files are present in the local project. The project manifest `manifest/epic_e_apex.xml` includes only these three Apex classes.

### Connected org

The Tooling API returned 14 Apex classes, all active:

- Local/unmanaged: `AccountTriggerHandler`, `DML`, `exeexample`, `FutureExample`, `hello`, `helloWorld`, `operators`, `SensorReadingIngestionRest`, `SensorReadingIngestionRestTest`, `SensorReadingIngestionService`.
- Managed namespace `devedapp`: `DeveloperEditionUtils`, `DeveloperEditionUtilsTest`, `PostInstallScript`, `PostInstallScriptTest`.

The two managed test classes are package-owned and outside this project's source. Org class inventory does not establish which tests cover every unrelated class; no local test source exists for the non-Epic-E examples or `AccountTriggerHandler`.

## 2. Trigger inventory

The org Tooling API returned two active triggers. Neither trigger is in local source.

| Trigger | Target | Audit note |
|---|---|---|
| `AccountTrigger` | `Account` | Active. The prior org inspection found no manufacturing object references. `AccountTriggerHandler` exists in the org; the handler pairing is suggested by its name, but its source was not retrieved for this audit. |
| `StudentTrigger` | `student__c` | Active; unrelated academic object. |

No manufacturing trigger was found locally or in the previously inspected org inventory. The Sensor Reading endpoint is a REST service and does not require a trigger to run.

## 3. Test class and method inventory

The local production/test relationship is:

`SensorReadingIngestionRestTest` → `SensorReadingIngestionRest.handlePost()` → `SensorReadingIngestionService.ingest()`.

The test class has six `@IsTest` methods and one `@TestSetup` method:

| Test method | Existing assertion scope |
|---|---|
| `insertsOneReadingAndLeavesFormulaToSalesforce` | Inserts readings, resolves Machine, and verifies Normal/Abnormal formula results. |
| `insertsBulkOfTwoHundredReadings` | Exercises the maximum supported batch size. |
| `skipsExistingReadingWithoutUpdatingIt` | Verifies idempotent skip and no update of an existing reading. |
| `rejectsInvalidThresholdsAndPicklists` | Checks threshold order, required timestamp, and invalid picklist rejection. |
| `rejectsUnknownMachineAndRepeatedIdsInBatch` | Checks unknown Machine Code and duplicate IDs within a payload. |
| `rejectsBatchOverLimitAndMalformedJson` | Checks the 201-record limit and malformed JSON handling. |
| `rejectsUserWithoutSensorCreatePermission` | Uses a Standard User without object Create access and expects denial. |

`createMachine` is the `@TestSetup` method, not an additional `@IsTest` method. The latest deployment result counts seven test executions because the setup method is reported alongside the six test methods.

## 4. Flow inventory

The project contains three Flow metadata files. All three local files have status `Draft`; the Tooling API confirms active org versions exist. This local/org version drift is material: local source must not be treated as the active org definition without version comparison.

| API name / label | Local status; org version status | Type, object and entry conditions | Operations and decisions | Error handling / duplicate / conflict review |
|---|---|---|---|---|
| `Maintenance_Alert_Create_Request` / **Maintenance Alert Create Request** | Local Draft; org v1 Active, v2 Draft (latest) | Record-triggered after-save on `Maintenance_Alert__c`, create/update; severity `High` or `Critical`. | Looks up `Maintenance_Request__c` by `Maintenance_Alert__c = $Record.Id`. If no row exists, creates a New Corrective Maintenance Request, maps Machine, Alert, description, owner, current datetime, and severity to Priority. Request ID formula is `"AUTO-ALERT-" & {!$Record.Id}`. | The lookup prevents ordinary duplicate creation, and deterministic Request ID gives a unique-key guard. Query-then-create can still race; the Create element has no explicit fault connector, so a uniqueness failure can fail the alert transaction. No Apex counterpart was found. |
| `Work_Order_Require_Completion_Notes` / **Work Order Completion Notes Guard** | Local Draft; org v1 Active and latest | Record-triggered before-save on `Work_Order__c`, create/update; `Status__c = Completed`. | Decision checks whether `$Record.Completion_Notes__c` is null; missing notes route to Custom Error: “Enter Completion Notes before completing this Work Order.” | Custom Error is the intended failure path. The check is null-only; whitespace-only text may pass and has not been tested. No Apex counterpart was found. |
| `Work_Order_Update_Machine_Status` / **Work Order Update Machine Status** | Local Draft; org v2 Active and latest | Record-triggered after-save on `Work_Order__c`, create/update; status is `In Progress` or `Completed`. | In Progress updates the related `Machine__c.Status__c` to `Under Maintenance`. For Completed, queries another Work Order for the same Machine, excluding the current record, with status Scheduled/In Progress/On Hold. If none exists, updates the Machine to Operational only when its current status is Under Maintenance. | Record Update elements have no explicit fault connector. Concurrent Work Order completions can race around the sibling query; no lock/recheck Apex implementation or concurrency test exists. No local Apex trigger duplicates the Flow. |

The org also has four Flow definitions not present in local project source. Their current version/status was checked via Tooling API; labels and detailed operations are noted only where confirmed by the earlier org inspection.

| Org API name | Org label / type | Status | Scope |
|---|---|---|---|
| `sfdc_default_ReportExport_Protection_Flow` | The default Report Export Policy Flow / `TransactionSecurityFlow` | Latest v1 Draft; no active version | Report-export transaction security; not a manufacturing record Flow. |
| `welcome_to_anits` | welcome to anits / `Flow` | v1 Active | Screen Flow; no manufacturing object trigger identified. |
| `Industry_flow` | Industry flow / `AutoLaunchedFlow` | v1 Active | Account before-save Flow; unrelated to manufacturing. |
| `deleteflow` | deleteflow / `AutoLaunchedFlow` | v1 Active | Scheduled Flow on `department__c`; unrelated academic object. |

### Flow coverage and interaction risks

The latest Apex test run reported the three manufacturing Flows as uncovered: Alert request Flow 0/3 elements, completion-notes Flow 0/2, and Machine-status Flow 0/5. This is evidence that the Apex test run did not exercise those Flow paths; it is not a Flow runtime pass/fail test. No direct Apex/Flow conflict was found: Apex ingestion inserts `Sensor_Reading__c`, while these Flows operate on Alerts and Work Orders. Flow runtime and transaction-order behavior still need separate tests.

## 5. Validation rule inventory

All six local rules are marked active. The prior org metadata inspection also found these six active in `MaintenanceOrg`.

| Object API name | Rule API name | Formula | Error message | Expected valid / invalid scenario |
|---|---|---|---|---|
| `Downtime_Record__c` | `Prevent_Invalid_Downtime_Dates` | `AND(NOT(ISBLANK(Start_Time__c)), NOT(ISBLANK(End_Time__c)), End_Time__c < Start_Time__c)` | Downtime End Time cannot be earlier than Start Time. | Valid: End Time blank while ongoing, or equal/later than Start Time. Invalid: supplied End Time earlier than Start Time. |
| `Maintenance_Plan__c` | `Prevent_Next_Maintenance_Before_Start` | `AND(NOT(ISBLANK(Start_Date__c)), NOT(ISBLANK(Next_Maintenance_Date__c)), Next_Maintenance_Date__c < Start_Date__c)` | Next Maintenance Date cannot be earlier than the Maintenance Plan Start Date. | Valid: Next Maintenance Date equal/later than Start Date. Invalid: Next Maintenance Date earlier than Start Date. |
| `Sensor_Reading__c` | `Minimum_Threshold_Cannot_Exceed_Maximum` | `Minimum_Threshold__c > Maximum_Threshold__c` | Minimum threshold cannot be greater than maximum threshold. | Valid: Minimum ≤ Maximum. Invalid: Minimum > Maximum. |
| `Work_Order__c` | `Prevent_Invalid_Actual_Work_Dates` | `AND(NOT(ISBLANK(Actual_Start__c)), NOT(ISBLANK(Actual_End__c)), Actual_End__c < Actual_Start__c)` | Actual End must be later than or equal to Actual Start. | Valid: either date blank or Actual End equal/later than Actual Start. Invalid: both supplied and Actual End earlier. |
| `Work_Order__c` | `Prevent_Invalid_Scheduled_Work_Dates` | `AND(NOT(ISBLANK(Scheduled_Start__c)), NOT(ISBLANK(Scheduled_End__c)), Scheduled_End__c < Scheduled_Start__c)` | Scheduled End must be later than or equal to Scheduled Start. | Valid: either date blank or Scheduled End equal/later than Scheduled Start. Invalid: both supplied and Scheduled End earlier. |
| `Work_Order__c` | `Prevent_Invalid_WO_Status_Transition` | `AND(NOT(ISNEW()), ISCHANGED(Status__c), NOT(OR(AND(ISPICKVAL(PRIORVALUE(Status__c), "Draft"), OR(ISPICKVAL(Status__c, "Scheduled"), ISPICKVAL(Status__c, "Cancelled"))), AND(ISPICKVAL(PRIORVALUE(Status__c), "Scheduled"), OR(ISPICKVAL(Status__c, "In Progress"), ISPICKVAL(Status__c, "On Hold"), ISPICKVAL(Status__c, "Cancelled"))), AND(ISPICKVAL(PRIORVALUE(Status__c), "In Progress"), OR(ISPICKVAL(Status__c, "On Hold"), ISPICKVAL(Status__c, "Completed"), ISPICKVAL(Status__c, "Cancelled"))), AND(ISPICKVAL(PRIORVALUE(Status__c), "On Hold"), OR(ISPICKVAL(Status__c, "Scheduled"), ISPICKVAL(Status__c, "In Progress"), ISPICKVAL(Status__c, "Cancelled"))))))` | Use an allowed Work Order status transition. Completed and Cancelled Work Orders are terminal. | Valid: Draft→Scheduled/Cancelled; Scheduled→In Progress/On Hold/Cancelled; In Progress→On Hold/Completed/Cancelled; On Hold→Scheduled/In Progress/Cancelled. Invalid: any other update transition. New-record status is not blocked by this rule. |

These rules are declarative; the ingestion tests cover the sensor-threshold rule indirectly through valid/invalid input, but no local Apex test covers the other five rules. No Salesforce DML runtime validation test suite was found for the rules.

## 6. Sensor Reading integration inventory

| Property | Verified implementation |
|---|---|
| REST resource | `POST /services/apexrest/v1/sensor-readings` (`SensorReadingIngestionRest`) |
| Request | JSON `{ "readings": [ ... ] }`; fields: `readingId`, `machineCode`, `sensorType`, `sensorValue`, `unit`, `minimumThreshold`, `maximumThreshold`, `readingTimestamp`, `dataSource`. Required: readingId, machineCode, sensorValue, minimumThreshold, maximumThreshold, readingTimestamp. Optional picklists: sensorType, unit, dataSource. Maximum 200 items. |
| Machine resolution | Resolves `machineCode` through `Machine__c.Machine_Code__c`; the API client does not provide a Salesforce record ID. |
| Success response | JSON fields `success`, `httpStatusCode`, `errorCode`, `message`, `insertedCount`, `skippedDuplicateCount`; HTTP 201 for inserted records, 200 when all are already present. |
| Authentication | Salesforce OAuth bearer token. Salesforce API access and Apex class access are required. Service uses `with sharing`, `WITH USER_MODE`, object/field checks and user-mode insert. The integration Permission Set is reported by the user as assigned; this audit did not inspect user credentials or expose secrets. |
| Duplicate handling | Existing `Reading_ID__c` values are skipped without update; repeated IDs within one request are rejected; a concurrent unique-key collision returns 409. |
| Errors | Generic 400/403/409/413/500 responses; no exception stack details are returned. Specific codes include `INVALID_JSON`, `EMPTY_BATCH`, `BATCH_TOO_LARGE`, `REQUIRED_VALUE_MISSING`, `INVALID_THRESHOLDS`, `INVALID_SENSOR_TYPE`, `INVALID_UNIT`, `INVALID_DATA_SOURCE`, `MACHINE_NOT_FOUND`, access-denial codes, `DUPLICATE_BATCH_ID`, `DUPLICATE_CONFLICT`, `SAVE_REJECTED`, and `INGESTION_ERROR`. |

The service inserts all new readings in one all-or-none user-mode DML call and leaves `Name` and formula `Sensor_Status__c` to Salesforce. User-reported prior live API checks (HTTP 201 insertion and HTTP 200 duplicate response) are noted as reported, not repeated in this audit.

## 7. Existing test execution and coverage

The latest detailed check-only deployment report is `0AfjV000007LlEPSA0`, status **Succeeded**, with **7 tests, 0 failures**. Its seven reported results were all Pass: six test methods plus `@TestSetup`.

Per-run code coverage from that validation:

| Production class | Covered lines | Uncovered lines | Coverage |
|---|---:|---:|---:|
| `SensorReadingIngestionRest` | 25 | 5 | 83.3% |
| `SensorReadingIngestionService` | 119 | 14 | 89.5% |
| Combined | 144 | 19 | 88.3% (144/163) |

The test class itself is not included as a production-class coverage target. Flow coverage in the same run was 0/3 Alert request elements, 0/2 completion-notes elements, and 0/5 Machine-status elements.

**Coverage inconsistency:** a separate Tooling API `ApexCodeCoverageAggregate` query returned 0 covered lines for the REST and service classes (30 and 133 uncovered, respectively), inconsistent with the detailed successful validation report above. The per-run validation coverage is the usable measurement for this audit; the org aggregate should be refreshed/rechecked before treating it as current org-wide coverage. No reliable org-wide coverage percentage was established.

The 50 most recent `ApexTestResult` rows included an earlier failure for `insertsOneReadingAndLeavesFormulaToSalesforce` (`NullPointerException`) at 2026-12-18 14:38 UTC. Subsequent runs, including the latest seven at approximately 16:18 UTC and the successful validation report, passed. The prior failure is historical, not a failure in the latest run.

## 8. Missing tests and risks

- No dedicated unit tests exist for any local Apex production class besides the REST test class; the service is only exercised through that boundary.
- No isolated field-level-security denial test exists. The current permission-negative test checks object Create denial, not selective field denial.
- The Apex test suite does not execute the three manufacturing Flows; current validation reports every element in those Flows uncovered.
- No dedicated DML tests were found for all six validation rules, approval routing, approval/rejection, role/record sharing, or cross-object automation order.
- No Apex trigger tests exist locally. The active `AccountTrigger` and `StudentTrigger` are org-only; their source/test relationships and coverage were not fully inspected here.
- No runtime concurrency test exists for duplicate REST ingestion or simultaneous Work Order completion. The Work Order status Flow's query-then-update pattern may race.
- Alert Flow duplicate lookup is not a serialization mechanism; concurrent creation attempts can collide on unique Request ID. The Flow's create element has no fault connector.
- Local Flow status is Draft while three org definitions have active versions; local source and active org definitions are not interchangeable.
- Org aggregate coverage conflicts with check-only per-run coverage. Do not use the aggregate's zero coverage as a proven result without refreshing it.
- `Maintenance_Alert_Create_Request` v2 is Draft while v1 remains active. Changes to local v2 have not been shown to match the active version.
- The documented Standard User permission test does not prove access for all manufacturing Permission Sets, sharing roles, or the integration user's current effective permissions.

## 9. Recommended testing sequence

1. Reconcile local Flow source with active org versions and keep the current active version inventory as the test baseline.
2. Run focused Apex tests and refresh persisted code coverage; confirm the aggregate and per-run reports agree.
3. Exercise Flow paths separately: qualifying/non-qualifying Alerts and duplicate Requests; Work Order completion with/without notes; Machine start/completion with zero, one, and multiple active Work Orders.
4. Run record-save tests for each of the six validation rules, covering boundary/equal dates, blanks, valid transitions, and rejected transitions.
5. Verify approval entry, routing, approval and rejection using the actual configured USD threshold and approver; do not substitute earlier proposed thresholds.
6. Exercise REST integration with the integration user for valid, invalid, duplicate, inaccessible Machine, and field/object access scenarios; verify persisted records and response codes.
7. Run a combined regression test for Flow, validation, approval and Apex transaction ordering; capture failures and coverage from the same final run.

## 10. Verification limits

Verified from local metadata: all three local Apex classes and methods, three local Flow definitions and their configured logic, six local validation rules, API 68.0, and manifest membership. Verified through current org queries: 14 Apex classes, two active Apex triggers, seven Flow definitions/nine Flow versions, latest Apex test results, and the check-only deployment coverage report. Previously retrieved org metadata supplies active-version Flow behavior and active validation-rule state.

Not established by this audit: a fresh end-to-end REST request, current org-wide code coverage percentage, complete source for org-only triggers/classes/Flows, runtime Flow/approval outcomes, or role-based record access under named test users. No tests or deployment were executed as part of this audit; the test and coverage results are read-only inspection of prior org execution records.
