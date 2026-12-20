# D1 – Flow Automation Documentation

Project: Intelligent Real-Time Predictive Maintenance & Production Downtime Management System  
Org: `MaintenanceOrg`  
Inspection date: 2026-12-19

## Verified active versions

The active versions were verified through `FlowDefinition.ActiveVersionId`, Tooling API `Flow.Status`, and Metadata API retrieval. Local Flow source was backed up and reconciled to the active org XML. The org's active versions were not changed by this work.

| Flow | Active version / Salesforce version ID | Type and trigger | Verified behavior |
|---|---|---|---|
| `Maintenance_Alert_Create_Request` | V1 / `301jV00000NKKVBQA5` | Record-triggered, after-save, `Maintenance_Alert__c`, create/update; entry when severity is High or Critical and the record changes to meet criteria. | Finds a request by `Maintenance_Alert__c`; the active version connects the lookup to the decision and creates only when none exists. Creates a New Corrective Maintenance Request with the alert's Machine, Alert, Owner, Severity as Priority, Description, current Request Date, and deterministic `AUTO-ALERT-{Alert.Id}` Request ID. Flow tests verified High/Critical paths, Medium no-op, and no duplicate when severity re-enters a qualifying value. |
| `Work_Order_Require_Completion_Notes` | V1 / `301jV00000NKM3xQAH` | Record-triggered, before-save, `Work_Order__c`, create/update when Status is Completed. | Checks `Completion_Notes__c` directly and raises `Enter Completion Notes before completing this Work Order.` when null. Active version has explicit filter logic and the Custom Error. Runtime test verified the blocked save and unchanged status. Whitespace-only content is not rejected by this null check; any stronger rule needs a business decision because this is a Long Text Area. |
| `Work_Order_Update_Machine_Status` | V4 / `301jV00000NLmZ4QAL` | Record-triggered, after-save, `Work_Order__c`, create/update for In Progress or Completed. | In Progress updates the Machine to Under Maintenance except when the Machine is Stopped or Retired. On completion, it looks for another same-Machine Work Order in Scheduled, In Progress, or On Hold; it restores Operational only when none remains and the Machine is currently Under Maintenance. Updated regression test verified start, remaining active work, and restoration after the final active Work Order completes. |

## Local and org reconciliation

The local files previously labeled Draft did not match the active org versions. The alert Flow draft omitted the lookup-to-decision connector. The completion-notes draft omitted explicit filter logic. The machine-status draft lacked the active V4 guards for Stopped and Retired Machines and included a start condition not present in V4. Local source now contains the exact retrieved active XML for V1, V1, and V4 respectively. The active org was already functioning; no Flow was deployed or activated in this task.

One check-only validation (`0AfjV000007MlCLSA0`) validated the three reconciled Flow files. The validation reported all three Epic D Flows with no uncovered Flow elements for the selected test classes. Alert and completion Flow components were marked `changed` in the check-only package; deploying them would create new versions, so no deployment was performed without approval.

## Prepared Flow: Preventive Maintenance 7 Day Reminder (not deployed)

- `Preventive_Maintenance_7_Day_Reminder` is prepared in local source (`force-app/main/default/flows/Preventive_Maintenance_7_Day_Reminder.flow-meta.xml`) with a proposed new field `Maintenance_Plan__c.Reminder_Sent_For_Date__c`. Neither exists in the org.
- Type and schedule: scheduled-triggered Flow, `Daily`, startDate `2026-12-20`, startTime `08:00:00.000Z`.
- Entry criteria: `Status__c = Active` and `Next_Maintenance_Date__c = TODAY() + 7`, excluding plans whose `Reminder_Sent_For_Date__c` already equals that target date (duplicate prevention).
- Recipient and method: Send Email Flow action (`emailSimple`) to text variable `Reminder_Recipient_Email`. No plan-specific responsible recipient is defined; the active Maintenance Manager account identified for Critical Alert emails is not assumed to be the reminder recipient. The variable remains blank until that separate business decision is made.
- Check-only validation `0AfjV000007Mm0LSAS` succeeded: 2 of 2 components, 0 component errors, 3 of 3 `ManufacturingFlowTest` tests passed. Runtime scenarios are pending deployment. Full design and test table: [D5](D5_Preventive_Maintenance_Reminder_Flow.md).

## Limits and future improvements

- The machine-status lookup does not serialize concurrent completions. The tests verify sequential behavior, not a race between transactions.
- The completion guard checks null only; whitespace-only notes remain accepted.
- The alert Flow's deterministic unique Request ID is a second duplicate barrier. Concurrent duplicate attempts were not tested.
- Screenshots are still outstanding; see [the evidence checklist](Epic_D_Screenshot_Evidence_Checklist.md).

## Critical Alert Manager Notification Flow

`Maintenance_Alert_Critical_Manager_Notification` is a separate, local record-triggered after-save Flow. It starts only on `Maintenance_Alert__c` creation when `Severity__c = Critical`; it does not modify or replace `Maintenance_Alert_Create_Request`.

The Flow looks up the active User with the verified Maintenance Manager username `predictivemaintenance.manager@gmail.com` and uses that user's Salesforce `Email` field in the `emailSimple` action. The current org email is `uzumakiboruto2917@gmail.com`. If the User or email is unavailable, the decision ends without sending. The create-only trigger prevents repeat notification on subsequent alert updates, including an existing High alert later changed to Critical. No new field or Custom Notification Type is required.

Check-only validation `0AfjV000007MoBpSAK` succeeded with 4/4 `ManufacturingFlowTest` methods and 0 component errors; all three elements in the new Flow were covered. Apex tests do not confirm actual email delivery, and the Flow is not deployed. Live delivery and duplicate behavior after deployment remain pending.

## Planned Shutdown Approval Submission Flow

`Downtime_Record_Auto_Submit_Planned_Shutdown` is a new local after-save record-triggered Flow on `Downtime_Record__c`. It starts when `Downtime_Type__c` becomes `Planned` on creation or update and submits the record to `Planned_Shutdown_Approval`. The Flow supplies `$Record.CreatedById` as submitter, so the record creator is the requester. Its changed-to-meet-criteria setting prevents resubmission on unrelated edits; an active approval also rejects duplicate submissions. No existing alert-to-request, machine-status, or completion Flow was edited.

The Flow uses the deployed picklist and an existing approval process design, adds no fields, and does not change `Downtime_Record__c.Status__c`. Salesforce Approval History tracks Pending/Approved/Rejected. The current model has no dedicated requester field or explicit approval-status field; changing a completed record back to Planned could permit a later second submission, so the business process should keep the type immutable after a decision or add a dedicated submission guard in a separately approved schema change.

Check-only validation `0AfjV000007MpvtSAC` succeeded. The two new `PlannedShutdownApprovalTest` scenarios and six existing `ManufacturingValidationRuleTest` scenarios passed (8/8). These are deployment-context Apex tests, not live email-delivery tests. The Flow is not deployed; see D4 and the evidence checklist for pending live verification.
