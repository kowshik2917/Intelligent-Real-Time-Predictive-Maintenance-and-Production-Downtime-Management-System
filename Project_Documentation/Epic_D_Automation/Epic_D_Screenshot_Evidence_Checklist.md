# Epic D Screenshot Evidence Checklist

Evidence folder: `Project_Documentation/Epic_D_Automation/Evidence/`  
Status: **Pending** — no screenshots were captured during the metadata inspection and test runs. Keep every item unchecked until an authentic screenshot is saved and reviewed.

## Flows

- [ ] `01_Maintenance_Alert_Create_Request_Config.png` — active Flow V1, High/Critical entry conditions, linked-request lookup connector, decision, and request field mappings.
- [ ] `02_Work_Order_Update_Machine_Status_Config.png` — active Flow V4, status routing, Stopped/Retired guards, other-active-order lookup, and final Machine restoration.
- [ ] `03_Work_Order_Require_Completion_Notes_Config.png` — active Flow V1, Completed condition, null check, and Custom Error message.
- [ ] `04_Flows_Active_Status.png` — Setup list showing active versions V1, V1, and V4.
- [ ] `05_Flow_Execution_Evidence.png` — qualifying alert and generated linked Maintenance Request.
- [ ] `06_Machine_Status_Transitions.png` — In Progress transition, Machine remains Under Maintenance while another Work Order is active, then restores Operational after the final completion. Apex test evidence exists; screenshot still pending.
- [ ] `07_Stopped_Retired_Machine_Guards.png` — V4 update filters excluding Stopped and Retired Machines.

## Validation Rules and Flow error

- [ ] `08_Scheduled_Date_Rule.png` — formula, error message, and error field.
- [ ] `09_Status_Transition_Rule.png` — formula, transition matrix, and error message.
- [ ] `10_Validation_Error_Results.png` — actual blocked save for reversed scheduled dates and invalid status transition.
- [ ] `11_Completion_Notes_Error.png` — blocked completion and configured Flow error.

## Approval Processes

- [ ] `12_High_Cost_Approval_Criteria.png` — active process and exact `Estimated_Cost__c > 500` USD criterion, configured approver, and final actions.
- [ ] `13_Critical_Approval_Criteria.png` — active `Priority__c = Critical` criterion, approval step, approver, and final actions.
- [ ] `14_Approval_And_Rejection.png` — actual approved/rejected records for each process, if available in an approved demo environment. Apex test results are documented but do not substitute for a Setup/runtime screenshot.

## Remaining automation

- [ ] `15_Preventive_Reminders.png` — 7-day reminder Flow configuration (daily schedule, Active + due in 7 days criteria, dedupe field, recipient variable) after deployment; the 1-day reminder is still unimplemented.
- [ ] `16_Manager_Notifications.png` — `Maintenance_Alert_Critical_Manager_Notification` Flow configuration, active Maintenance Manager lookup and Salesforce Email address, plus actual delivery after deployment. Check-only validation covered the Flow elements; live delivery remains pending.
- [ ] `17_Planned_Shutdown_Approval.png` — deployed `Downtime_Record__c.Planned_Shutdown_Approval` entry criterion, Maintenance Manager approver, and final approval/rejection alerts.
- [ ] `20_Planned_Shutdown_Submission_and_Notifications.png` — actual planned record in Approval History, manager decision, and requester email after deployment; do not mark complete from Apex test output alone.
- [ ] `18_Reminder_Email_Delivery.png` — actual 7-day reminder email and the Maintenance Plan `Reminder Sent For Date` value set by the Flow, captured after deployment and recipient configuration.
- [ ] `19_Reminder_Dedupe_No_Duplicate.png` — later run produces no second email for the same plan and due date.

Save genuine, unaltered Salesforce screenshots in the Evidence folder. Record capture date and the corresponding test or Setup item. Do not fabricate screenshots or mark evidence complete based only on XML or Apex test output.
