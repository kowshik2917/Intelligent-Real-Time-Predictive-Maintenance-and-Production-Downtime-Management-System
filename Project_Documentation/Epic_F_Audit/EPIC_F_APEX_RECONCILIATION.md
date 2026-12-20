# Epic F – Apex Metadata and Coverage Reconciliation

**Org:** `MaintenanceOrg`  
**Audit date:** 2026-12-18  
**Scope:** Read-only comparison of local and deployed Apex, source retrieval to a temporary directory, and Salesforce-supported test/coverage inspection. No project Apex, Salesforce metadata, records, or settings were modified. The complete initial audit is in [EPIC_F_INITIAL_TESTING_AUDIT.md](EPIC_F_INITIAL_TESTING_AUDIT.md).

## Executive findings

- Local source contains 3 Apex classes and no triggers. The org contains 14 active Apex classes and 2 active triggers.
- All 3 local Sensor Reading ingestion classes and their metadata match the deployed org after line-ending normalization. No code or class-metadata drift was found for Epic E.
- Eleven org classes and both triggers have no local source. Ten unmanaged classes and both unmanaged triggers were retrieved into a temporary directory for inspection. Four classes belong to managed namespace `devedapp`; Salesforce did not expose their source.
- A fresh Salesforce test run passed. Salesforce's supported run-level coverage reports **88% test-run coverage** and **63% org-wide coverage**. The post-run Tooling API aggregate now agrees with the per-class run-level data. The earlier zero-coverage aggregate was a stale snapshot; Salesforce did not expose why that snapshot had not refreshed.
- The main untested areas are the two active triggers, their handler, several example classes, all three manufacturing Flows, validation-rule behavior, and approval/sharing scenarios.

## Local-to-org reconciliation

| Component | Local | Org | Comparison |
|---|---|---|---|
| `SensorReadingIngestionRest` | Present, API 68.0, Active | Present, API 68.0, Active | Source and `.cls-meta.xml` identical after normalizing line endings. |
| `SensorReadingIngestionService` | Present, API 68.0, Active | Present, API 68.0, Active | Source and `.cls-meta.xml` identical after normalizing line endings. |
| `SensorReadingIngestionRestTest` | Present, API 68.0, Active | Present, API 68.0, Active | Source and `.cls-meta.xml` identical after normalizing line endings. |
| Apex triggers | None | `AccountTrigger`, `StudentTrigger` (both Active) | Both are org-only; neither was added to local source. |

The local deployment manifest includes only the three Sensor Reading classes. The org-only components are not part of that manifest. No local Apex component was missing from the org.

### Org-only Apex classes and observed purpose

| Org class | Namespace | Source availability | Purpose / evidence |
|---|---|---|---|
| `AccountTriggerHandler` | None | Retrieved | `beforeinsert` sets Account Industry to `Banking` when Industry is null; called by `AccountTrigger`. |
| `DML` | None | Retrieved | Empty class shell; no executable behavior. |
| `exeexample` | None | Retrieved | Empty class shell; no executable behavior. |
| `FutureExample` | None | Retrieved | Empty class shell; despite its name, no future method or other executable behavior exists in the retrieved source. |
| `hello` | None | Retrieved | Demonstration methods that write debug messages, construct (but do not insert) an Account, and demonstrate lists/parameters. |
| `helloWorld` | None | Retrieved | Empty class shell; no executable behavior. |
| `operators` | None | Retrieved | Demonstrates conditionals, a ternary expression, loops, and debug output. |
| `DeveloperEditionUtils` | `devedapp` | Managed source unavailable | Utility class by metadata name; implementation and exact purpose cannot be verified because the package source is not exposed. |
| `DeveloperEditionUtilsTest` | `devedapp` | Managed source unavailable | Package-owned test-class name; test cases and coverage cannot be inspected. |
| `PostInstallScript` | `devedapp` | Managed source unavailable | Package-owned post-install script by metadata name; implementation cannot be verified. |
| `PostInstallScriptTest` | `devedapp` | Managed source unavailable | Package-owned test-class name; test cases and coverage cannot be inspected. |

The first seven rows are unmanaged classes in the org and are absent locally. The four `devedapp` classes are package-owned. Managed Apex source is not available through this org retrieval, so their names are not treated as proof of internal behavior.

### Org-only triggers and purpose

| Trigger | Object / events | Retrieved behavior | Risks / test needs |
|---|---|---|---|
| `AccountTrigger` | `Account`; before insert, before update, before delete | Before insert calls `AccountTriggerHandler.beforeinsert`. Before update sets Description according to whether Phone changed. Before delete blocks records whose Rating is `Cold`. | No local trigger or test. Needs tests for null/non-null Industry, Phone changed/unchanged, Cold/non-Cold deletion, bulk input, and interactions with other Account automation. |
| `StudentTrigger` | `student__c`; before insert | If Name is `Kowshik`, it overwrites several fields with hard-coded values, including a fixed Department ID, email, phone, fee, date, gender, and roll number. | No local trigger or test. The fixed Department ID and personal-looking literal values are environment-specific risks. Test both matching and non-matching names, bulk behavior, and reference validity before any refactor. |

`AccountTriggerHandler` has no corresponding local test class or org class named as its test. No test class for `StudentTrigger` appears in the org class inventory. A handler relationship is verified by the retrieved Account trigger source.

## Managed-package and local test relationships

The local Epic E test class covers the REST controller and calls the service through the endpoint handler:

`SensorReadingIngestionRestTest` → `SensorReadingIngestionRest.handlePost()` → `SensorReadingIngestionService.ingest()`.

It has six `@IsTest` methods and one `@TestSetup`; Salesforce reports the setup execution separately. Managed package names show `DeveloperEditionUtilsTest` and `PostInstallScriptTest`, but their test contents and relationship to specific package production paths cannot be verified without package source. The other org-only unmanaged classes and triggers have no matching local test classes.

## Coverage discrepancy investigation

### Earlier conflicting readings

Before a fresh test run, the Tooling API `ApexCodeCoverageAggregate` query returned 0 covered lines for `SensorReadingIngestionRest` (30 uncovered) and `SensorReadingIngestionService` (133 uncovered). The detailed check-only deployment report `0AfjV000007LlEPSA0`, from the same day, reported 25/30 and 119/133 lines covered. Those sources disagreed.

### Fresh authoritative Salesforce test run

The existing test class was run with Salesforce CLI's supported coverage option (no deployment):

```text
sf apex run test --tests SensorReadingIngestionRestTest --code-coverage --result-format human --target-org MaintenanceOrg --wait 10
```

| Result | Value |
|---|---|
| Test run ID | `707jV00000ErRNt` |
| Outcome | Passed |
| Tests reported | 8 total: 7 test-result entries plus the setup execution |
| Failures | 0 |
| Test-run coverage | 88% (144 of 163 executable lines across tested classes) |
| Org-wide coverage | 63% |
| `SensorReadingIngestionRest` | 25 covered, 5 uncovered (83.3%) |
| `SensorReadingIngestionService` | 119 covered, 14 uncovered (89.5%) |

`sf apex get test --test-run-id 707jV00000ErRNt --code-coverage` returned the same 88% run coverage and 63% org-wide coverage. After that run, a fresh Tooling API aggregate query returned 25/5 for the REST class and 119/14 for the service, matching the run-level data. The observed discrepancy was therefore a stale aggregate result that refreshed after test execution. Salesforce did not provide a diagnostic for why the earlier aggregate was stale; the propagation/cache explanation is an inference, while the before/after figures are directly observed.

Use the test-run ID and Salesforce's `sf apex get test --code-coverage` result as the authoritative, time-specific coverage record. Use the refreshed aggregate for current component summaries, and query it after a run when comparing to a test result. Do not compare a stale aggregate snapshot to a newer run and describe them as simultaneous coverage.

## Current coverage and adequacy

Post-run Tooling API aggregate values:

| Class or trigger | Covered | Uncovered | Assessment |
|---|---:|---:|---|
| `SensorReadingIngestionRest` | 25 | 5 | 83.3%; meaningful coverage, but request-null and generic unexpected-error paths remain candidates for tests. |
| `SensorReadingIngestionService` | 119 | 14 | 89.5%; meaningful coverage, but access denial at field level, length errors, and some exception/concurrency branches are not proven by the current suite. |
| `AccountTriggerHandler` | 0 | 4 | No adequate test evidence. |
| `AccountTrigger` | 0 | 12 | No adequate test evidence. |
| `StudentTrigger` | 0 | 9 | No adequate test evidence. |
| `hello` | 0 | 16 | No test; example/debug utility. |
| `operators` | 0 | 24 | No test; example/control-flow utility. |
| `DML`, `exeexample`, `FutureExample`, `helloWorld` | 0 | 0 | Empty shells; no executable lines to cover. |

The managed package classes are not represented in the returned aggregate for this unmanaged source comparison; package coverage cannot be assessed here. The **63% org-wide value** is the Salesforce-reported org metric and includes more than the two Epic E production classes. It is not the same as the 88% test-run figure.

## Test gaps and risks

1. **Active triggers have no tests:** `AccountTrigger`, `StudentTrigger`, and `AccountTriggerHandler` all show 0% in the current aggregate.
2. **Trigger behavior has production implications:** the Account trigger mutates Description and blocks some deletes; StudentTrigger overwrites submitted fields using a fixed Department ID and hard-coded values.
3. **Flow automation has no runtime coverage from the Apex suite:** prior validation reported all elements in the three manufacturing Flows as uncovered. It did not test qualifying/non-qualifying Alerts, duplicate prevention, Work Order completion-note enforcement, or Machine restoration.
4. **Validation and approvals lack focused tests:** current Apex tests exercise the Sensor Reading threshold rule but do not cover the other five validation rules, Maintenance Request approval/rejection, or sharing behavior.
5. **Permission coverage is partial:** the existing negative test covers missing object Create permission; selective FLS denial and integration-user access paths are not isolated.
6. **Concurrency is untested:** simultaneous duplicate sensor inserts and simultaneous Work Order completions are not simulated.
7. **Coverage denominator caution:** the org-wide 63% is broader than Epic E. Managed source and org-only classes prevent a complete source-level reconciliation for all installed code.

## Recommended testing implementation sequence

1. Preserve the three verified ingestion classes; add focused tests for uncovered REST error paths, selective field-level denial, value lengths, and concurrent duplicate response behavior without changing the endpoint contract.
2. Add tests for `AccountTrigger` and `AccountTriggerHandler` covering every before-insert/update/delete branch and bulk input.
3. Review the hard-coded `StudentTrigger` values and fixed Department ID with the application owner, then design tests for confirmed behavior before changing it.
4. Add dedicated Flow tests or automation test procedures for alert-to-request duplicate prevention, completion notes, and Machine status with multiple active Work Orders. Include the concurrency/race case as a separate acceptance test.
5. Add record-save tests for all six validation rules and tests for both approval processes using the actual org criteria and approver configuration.
6. Re-run focused tests with `--code-coverage`, retrieve the saved test run with `sf apex get test --code-coverage`, and query Tooling API aggregate after the run. Record test-run and org-wide percentages separately.
7. Only after the tests are reviewed should any test or production-code changes be proposed. No implementation or deployment was performed in this audit.

## Verification limits

Verified: local files and metadata; org class/trigger inventories; retrieved unmanaged class/trigger source; identical local/deployed Epic E source and class metadata; test run `707jV00000ErRNt`; and refreshed class coverage. Not verified: internal behavior of managed `devedapp` classes, package coverage, complete current coverage for every managed class, runtime Flow/approval tests, or behavior under all assigned profiles/Permission Sets. No active org metadata was overwritten or modified; retrieved source was placed under the operating-system temporary directory.
