# D4 – Automation Test Results

Org: `MaintenanceOrg`  
Latest execution: 2026-12-19 12:33 UTC  
Latest validation: `0AfjV000007MoBpSAK` (check-only Critical Alert notification Flow + `ManufacturingFlowTest`; no deployment). Earlier: `0AfjV000007MmI5SAK`, `0AfjV000007Mm0LSAS`, and `0AfjV000007MlCLSA0` (check-only).

## Runtime scenarios

| Scenario | Test/result | Outcome |
|---|---|---|
| High alert creates a request | `ManufacturingFlowTest.qualifyingAlertsCreateOneRequestAndNonqualifyingAlertCreatesNone` | **Passed** — linked request created with expected fields and deterministic unique ID. |
| Critical alert creates a request | Same test | **Passed** — Critical request created and Priority copied. |
| Nonqualifying alert | Same test | **Passed** — Medium alert created no request. |
| Duplicate request prevention | Same test | **Passed** — moving an alert out of and back into qualifying severity did not create a second request. |
| Work Order starts maintenance | `ManufacturingFlowTest.machineRemainsUnderMaintenanceWhileAnotherWorkOrderIsActive` | **Passed** — In Progress changed Machine status to Under Maintenance. |
| Multiple active Work Orders | Same test | **Passed** — completing the first activity left Machine Under Maintenance while the second remained active. |
| Final Machine restoration | Same test, extended in this task | **Passed** — completing the last active Work Order with Completion Notes restored Machine to Operational. |
| Completion Notes enforcement | `ManufacturingFlowTest.completedWorkOrderRequiresCompletionNotes` | **Passed** — completion without notes was blocked; Status remained In Progress. |
| Scheduled-date validation | `ManufacturingValidationRuleTest.scheduledWorkDateRuleAllowsOrderedDatesAndRejectsReversedDates` | **Passed** — ordered/equal dates accepted; reversed dates rejected with configured message. |
| Work Order status transition | `ManufacturingValidationRuleTest.statusTransitionRuleAcceptsScheduledAndRejectsDirectProgress` | **Passed** — Draft → Scheduled accepted; Draft → In Progress rejected with configured message. |
| High-cost approval | `MaintenanceApprovalTest.highCostRequestCanBeApprovedAndRejected` | **Passed** — $501 request entered process; approve set Approved and reject set Rejected. |
| Critical approval | `MaintenanceApprovalTest.criticalPriorityRequestCanBeApproved` | **Passed** — Critical request entered process and approval set Approved. |
| Critical rejection | `MaintenanceApprovalTest.criticalPriorityRequestCanBeRejected` (added in this task) | **Passed** — Critical request rejection set Rejected. |

The same validation suite also passed the existing actual-work-date, downtime-date, maintenance-plan-date, and sensor-threshold validation tests.

## Execution records and coverage

- Earlier isolated run `707jV00000Ewrj1`: 11 passed, 0 failed across the three existing Epic D test classes.
- Latest check-only deployment validation `0AfjV000007MlCLSA0`: 6 passed, 0 failed, 0 component errors. It compiled the reconciled Flows and updated test classes. Salesforce Flow coverage reported all elements covered for the three Epic D Flows (3/3 alert, 2/2 completion guard, 5/5 machine status).
- Tests use isolated `@IsTest` records and Salesforce test rollback; no business records were created or modified by the test runs.

## Preventive maintenance reminder Flow (prepared; validation only)

No runtime scenario for `Preventive_Maintenance_7_Day_Reminder` has been executed because the Flow and its dedupe field are not deployed.

| Check | Result |
|---|---|
| Check-only validation `0AfjV000007MmI5SAK` (`RunSpecifiedTests`, `ManufacturingFlowTest`, final source) | **Succeeded** — 2 of 2 components validated, 0 component errors, 3 of 3 tests passed. |
| Check-only validation `0AfjV000007Mm0LSAS` (same source, earlier run) | **Succeeded** — 2 of 2 components validated, 0 component errors, 3 of 3 tests passed. |
| Check-only validation `0AfjV000007MlvVSAS` (`RunLocalTests`) | Components 2 of 2, 0 component errors, 34 of 34 tests passed; overall state `Failed` only because of a pre-existing unrelated `StudentTrigger` 0% coverage warning. |
| Runtime scenarios 1–7 (due in exactly 7 days, dedupe re-run, +6/+8 days, Paused, date moved, blank recipient, email content) | **Planned — not verified** (Flow not deployed). |

The planned scenarios and their expected results are in [D5](D5_Preventive_Maintenance_Reminder_Flow.md). Earlier check-only attempts were rejected for Flow metadata parse errors (formula tag, trigger type enum, email action recipient parameter); those were corrected and none deployed anything.

## Previous documentation state

The earlier D4 snapshot marked runtime tests Not Run and the final restore path Pending. Those statuses were accurate at that time and are superseded by the test executions above. No earlier result has been discarded.

## Remaining test limitations

- No concurrent Work Order completion race was simulated.
- The Flow checks Completion Notes for null; whitespace-only input was not tested and is not rejected by that condition.
- Approval tests verified final Status values, not email delivery, delegation, recall, or an edit attempt while pending.
- Check-only validation is not a deployment. The reconciled Flow source and test updates have not been deployed.
- Screenshots were not captured; see [the evidence checklist](Epic_D_Screenshot_Evidence_Checklist.md).

## Critical Alert Manager Notification

| Check | Result |
|---|---|
| Newly created Critical alert | **Flow path covered** by `ManufacturingFlowTest.criticalManagerNotificationRunsOnlyOnCriticalAlertCreation`; the active manager lookup, decision, and email action elements were all covered in validation. |
| Newly created High alert | **Tested** — saved without entering the Critical notification path. |
| High alert later changed to Critical | **Tested** — updated successfully; create-only Flow does not run retroactively. |
| Existing Critical alert updated | **Tested** — update succeeds; create-only Flow does not re-notify. |
| Manager email delivered | **Not verified** — Salesforce Apex test execution does not deliver or expose this Flow email through `Limits.getEmailInvocations()`. |
| Check-only validation | `0AfjV000007MoBpSAK`: **Succeeded**, 4/4 tests passed, 0 failures, 0 component errors; 3/3 notification Flow elements covered. |

The initial test assertion using `Limits.getEmailInvocations()` failed (`0AfjV000007MoADSA0`); that counter does not report the Flow email action. The test was corrected to exercise create/update scenarios, and the final validation succeeded. The Flow remains undeployed, so live email delivery and post-deployment duplicate behavior are pending.

## Planned Shutdown Approval and Notification Validation

Check-only validation `0AfjV000007MpvtSAC` succeeded for the planned-shutdown Flow, ApprovalProcess, two Workflow Alerts, two Classic text email templates, and targeted test classes. `PlannedShutdownApprovalTest` and `ManufacturingValidationRuleTest` passed **8/8** with no failures.

| Scenario | Result |
|---|---|
| Create a Planned Downtime Record | **Passed in deployment-context test** — one Pending `Planned Shutdown Approval` instance and one approval work item were present. |
| Create an Unplanned Downtime Record | **Passed in deployment-context test** — no approval instance was created. |
| Change Unplanned to Planned | **Passed in deployment-context test** — exactly one Pending approval instance was created. |
| Existing date and other manufacturing validation tests | **Passed** — all six `ManufacturingValidationRuleTest` methods passed with the two new tests. |
| Manager performs approval/rejection | **Not run** — requires deployment and a user-driven runtime test. |
| Requester receives final approval/rejection email | **Not verified** — check-only tests cannot establish actual email delivery. |

No business records or org configuration were changed by check-only validation. The created/rejected metadata components are still local. Duplicate protection covers unrelated updates and prevents a second concurrent pending submission; if a finalized request is changed away from Planned and later back, a subsequent submission may be possible because the object has no submission-tracking field. Avoid changing the request type after a decision or separately approve a schema-level guard.
