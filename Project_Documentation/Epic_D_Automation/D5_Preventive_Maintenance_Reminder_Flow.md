# D5 – Preventive Maintenance Reminder Flow (7 Days Before Due Date)

Project: Intelligent Real-Time Predictive Maintenance & Production Downtime Management System
Org: `MaintenanceOrg`
Prepared: 2026-12-19

Status: **Prepared in local source and check-only validated; not deployed.** The Flow sends nothing until the reminder recipient is confirmed by the business and the Flow is deployed (see "Recipient decision" below).

## Purpose

Alert the responsible person when an active preventive maintenance plan is due in exactly 7 days, so the work can be scheduled before the due date.

## Components

| Component | Location | Purpose |
|---|---|---|
| `Preventive_Maintenance_7_Day_Reminder` (Flow, scheduled-triggered) | `force-app/main/default/flows/Preventive_Maintenance_7_Day_Reminder.flow-meta.xml` | Finds due plans, emails the configured recipient, records the reminder. |
| `Maintenance_Plan__c.Reminder_Sent_For_Date__c` (Date field) | `force-app/main/default/objects/Maintenance_Plan__c/fields/Reminder_Sent_For_Date__c.field-meta.xml` | Stores the due date a reminder was sent for; prevents duplicates. |

## Trigger schedule

- Type: Scheduled-triggered Flow (`AutoLaunchedFlow`, start `triggerType = Scheduled`).
- Frequency: `Daily`.
- Start date: `2026-12-20`; start time: `08:00:00.000Z` (the metadata value stored in the Flow's `schedule.startTime`; confirm the effective time zone in Setup after deployment).
- Runs once per day, so each plan is reminded on the one day when its `Next_Maintenance_Date__c` is exactly today + 7 days.

## Entry criteria

Step 1 – Start entry filter:

- `Maintenance_Plan__c.Status__c = Active`

Step 2 – `Get Due Maintenance Plans` (Get Records, all matching records):

1. `Status__c = Active`
2. `Next_Maintenance_Date__c = Reminder_Target_Date` (formula `TODAY() + 7`)
3. `Reminder_Sent_For_Date__c IS NULL` OR `Reminder_Sent_For_Date__c != Reminder_Target_Date`

Filter logic: `1 AND 2 AND (3 OR 4)`. Because criterion 2 guarantees the due date equals `Reminder_Target_Date`, criterion 4 is the duplicate check against the same due date.

## Flow steps

1. Start (daily schedule) → Get Due Maintenance Plans.
2. Decision `Is Reminder Recipient Configured?` — checks text variable `Reminder_Recipient_Email`. If blank, the Flow ends and no email is sent and no reminder is marked. If configured, continue.
3. Loop `Loop Due Maintenance Plans` over each due plan.
4. Action `Send Reminder Email` (Flow Send Email action, `emailSimple`) with:
   - recipient: `emailAddresses = {!Reminder_Recipient_Email}`
   - subject: `Preventive Maintenance Reminder: {!Plan.Name} due {!Next_Maintenance_Date__c}`
   - body: plan name, plan type, frequency, machine code and name, due date, and a prompt to review the Maintenance Plan in Salesforce.
5. `Mark Reminder Sent` (Update Records) — sets `Reminder_Sent_For_Date__c = Next_Maintenance_Date__c` on the processed plan, then loops to the next plan.

## Notification recipient and method

Existing configuration inspected before selecting a recipient:

- `Maintenance_Plan__c` fields (live describe, 11 custom fields): `Maintenance_Plan_ID__c`, `Machine__c`, `Plan_Type__c`, `Frequency__c`, `Start_Date__c`, `Last_Maintenance_Date__c`, `Next_Maintenance_Date__c`, `Instructions__c`, `Estimated_Duration_Hours__c`, `Estimated_Cost__c`, `Status__c`. No responsible-user lookup. `OwnerId` exists, but all five plans are owned by the administrator who loaded the data, not by the maintenance role. (`Active__c` and `Days_Until_Next_Maintenance__c` exist only in local source, not in the live org schema, so the Flow uses `Status__c = Active`.)
- Relationships: `Maintenance_Plan__c.Machine__c` → `Machine__c.Production_Line__c` → `Production_Line__c`. `Technician__c.Salesforce_User__c` links a technician to a user, but nothing links a plan, machine or production line to a technician or user.
- Users and roles: active maintenance users are Maintenance Manager (role Maintenance Manager), Maintenance Technician (role Maintenance Technician) and Production Manager (role Production Manager). All three test users share the same mailbox address; no user is declared as the plan's responsible person.
- Notification configuration: one unrelated custom notification type (`enablement_coaching_feedback_ready`, "Enablement Coaching Feedback Ready"); no maintenance email template or email alert exists.

Conclusion: **no suitable responsible recipient is defined in existing data or configuration, so no address was guessed.** The Flow is prepared with text variable `Reminder_Recipient_Email` left blank. Until a recipient is set, the decision step ends the Flow without sending or marking anything.

Method when configured: Salesforce Send Email Flow action (`emailSimple`), one email per due plan, sent per execution.

Missing business decision (needs the project owner):

1. Who receives the 7-day reminder — for example the Maintenance Manager user's mailbox, the plan Owner, or a new `Responsible_User__c` field on `Maintenance_Plan__c`?
2. Which mailbox address to use, given the three test users currently share one email address.

Once decided, set the address as the default value of the `Reminder_Recipient_Email` variable in the Flow (Flow Builder → open `Preventive_Maintenance_7_Day_Reminder` → Manager → Variables → `Reminder_Recipient_Email` → Default Value), or change the variable in the Flow source, then re-validate/deploy.

## Duplicate prevention

- All live `Maintenance_Plan__c` fields were inspected (11 custom fields plus standard fields); none records reminder delivery, so a new Date field `Reminder_Sent_For_Date__c` ("Reminder Sent For Date") is proposed.
- After the email action succeeds for a plan, `Mark Reminder Sent` writes the plan's `Next_Maintenance_Date__c` into `Reminder_Sent_For_Date__c`.
- On later runs, `Get Due Maintenance Plans` excludes any plan whose `Reminder_Sent_For_Date__c` equals the target date (`TODAY() + 7`), so the same plan cannot be reminded twice for the same due date.
- If `Next_Maintenance_Date__c` is later moved to a new date, the stored value no longer matches the new target date, so a reminder can be sent once for the new due date.
- If the recipient is blank or the send fails, the marker is not written (blank-recipient path stops at the decision; a failed email action faults before the update).

## Test scenarios and results

| # | Scenario | Expected result | Status |
|---|---|---|---|
| 1 | Active plan, `Next_Maintenance_Date__c = TODAY() + 7`, `Reminder_Sent_For_Date__c` blank, recipient configured | Email sent once; `Reminder_Sent_For_Date__c` set to the due date | Planned — not verified (Flow not deployed) |
| 2 | Same plan and same due date on a later run | No email; plan excluded by dedupe filter | Planned — not verified (Flow not deployed) |
| 3 | Active plan due `TODAY() + 8` or `TODAY() + 6` | No email | Planned — not verified (Flow not deployed) |
| 4 | Paused (non-Active) plan due `TODAY() + 7` | No email | Planned — not verified (Flow not deployed) |
| 5 | Active plan's due date changed so it becomes `TODAY() + 7` on a later day | One reminder for the new due date; field updated to the new date | Planned — not verified (Flow not deployed) |
| 6 | Due plan with `Reminder_Recipient_Email` blank | Flow ends at the decision; no email, field stays blank | Planned — not verified (Flow not deployed) |
| 7 | Email content for a due plan | Subject/body show plan name, type, frequency, machine code/name and due date | Planned — not verified (Flow not deployed) |

### Validation runs (check-only; no deployment)

- `0AfjV000007MmI5SAK` — **Succeeded** on the final source files: `checkOnly = true`, 2 of 2 components validated, 0 component errors, 3 of 3 `ManufacturingFlowTest` tests passed.
- `0AfjV000007Mm0LSAS` — **Succeeded** on the same source before documentation-only edits. `checkOnly = true`, 2 of 2 components validated (`Maintenance_Plan__c.Reminder_Sent_For_Date__c`, `Preventive_Maintenance_7_Day_Reminder`), 0 component errors, 3 of 3 specified tests passed (`ManufacturingFlowTest`). Command: `sf project deploy validate -o MaintenanceOrg --source-dir force-app/main/default/flows/Preventive_Maintenance_7_Day_Reminder.flow-meta.xml --source-dir force-app/main/default/objects/Maintenance_Plan__c/fields/Reminder_Sent_For_Date__c.field-meta.xml --test-level RunSpecifiedTests --tests ManufacturingFlowTest --json`.
- `0AfjV000007MlvVSAS` — components 2 of 2, 0 component errors, 34 of 34 `RunLocalTests` passed, but overall state `Failed` only because of a pre-existing unrelated `StudentTrigger` 0% test-coverage warning. Not caused by this package.
- Earlier rejected validation attempts (parse/enum/action-parameter errors) were corrected before the two runs above; none deployed anything.

### Runtime test pending after deployment

1. Deploy the Flow and field (see command below).
2. Set the recipient variable per the business decision.
3. Create/find an active plan due `TODAY() + 7` and confirm one email and the `Reminder_Sent_For_Date__c` value.
4. Re-run the Flow (or wait one daily run) and confirm no second email for the same plan/date.
5. Confirm no email for plans due `TODAY() + 6`, `TODAY() + 8`, and Paused plans.

Current live data as of 2026-12-19: `MP-00001` is Active with `Next_Maintenance_Date__c = 2026-12-22`; no plan has a next date of 2026-12-26 (`TODAY() + 7`), so the first scheduled run on 2026-12-20 targets 2026-12-27 and matches no existing plan. No reminder email would be produced by current data until a plan's date falls 7 days ahead.

## Deployment (pending approval — not performed)

```sh
sf project deploy start -o MaintenanceOrg \
  --source-dir force-app/main/default/flows/Preventive_Maintenance_7_Day_Reminder.flow-meta.xml \
  --source-dir force-app/main/default/objects/Maintenance_Plan__c/fields/Reminder_Sent_For_Date__c.field-meta.xml
```

No OWD, permission set, profile or unrelated metadata was changed. Backup of the pre-change Epic D docs and saved validation report: `backup/Epic_D_PM_Reminder-20261219/`.
