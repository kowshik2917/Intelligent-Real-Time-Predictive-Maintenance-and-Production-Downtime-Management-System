# D3 – Approval Process Documentation

Org: `MaintenanceOrg`  
Verification: Metadata API retrieval on 2026-12-19; runtime Apex tests in check-only validation `0AfjV000007MlCLSA0`.

## Active processes

| Process | Exact entry criterion | Approver and step | Final actions / lock behavior | Test evidence |
|---|---|---|---|---|
| `Maintenance_Request__c.High_Cost_Maintenance_Approval` | `Maintenance_Request__c.Estimated_Cost__c greaterThan 500` (org currency is USD). | One active approval step, `High_Cost_Maintenance_Review`, assigned directly to the active user `kollagnanakowshik.23.cse.3e118fc78ec6@agentforce.com`. Only record owners are allowed submitters. | Approval: field update `Mark_Request_Approved` sets `Status__c = Approved`; final approval locks the record. Rejection: `Mark_Request_Rejected` sets `Status__c = Rejected`; final rejection does not lock. `recordEditability` is `AdminOnly`; recall is disabled. | Passed: $501 request approved; another over-threshold request rejected. |
| `Maintenance_Request__c.Critical_Maintenance_Approval` | `Maintenance_Request__c.Priority__c equals Critical`. | One active approval step, `Critical_Maintenance_Review`, assigned directly to the same active user. Only record owners are allowed submitters. | Approval: `ark_Critical_Request_Approved` sets `Status__c = Approved`; final approval locks the record. Rejection: `Mark_Critical_Request_Rejected` sets `Status__c = Rejected`; final rejection does not lock. `recordEditability` is `AdminOnly`; recall is disabled. | Passed: Critical requests approved and rejected by the added regression scenarios. |

The configured approver is a Salesforce administrator account, not the Maintenance Manager role. Its active status was verified. The approval metadata does not identify a maintenance manager as approver.

## Business-rule alignment and limitations

The earlier Epic D proposal mentioned a ₹50,000 threshold, while the currently active org process is strictly `Estimated_Cost__c > 500` in the org's single currency, USD. This is an actual configuration mismatch with the proposal. No threshold was changed; the business owner should confirm which threshold is intended before future edits.

The approval test class submitted records to each named process and executed final approve/reject actions in isolated Salesforce tests. It verified resulting Status values. It did not test delegate behavior, recall, email delivery, or a pending-record lock attempt. The metadata confirms recall is disabled, final approval lock is true, and final rejection lock is false.

No Approval Process metadata was deployed in this task.

## Planned Shutdown Approval (prepared locally; not deployed)

| Process | Exact entry criterion | Approver | Submission and outcome | Verification |
|---|---|---|---|---|
| `Downtime_Record__c.Planned_Shutdown_Approval` | `Downtime_Record__c.Downtime_Type__c equals Planned` | Verified active Maintenance Manager user `predictivemaintenance.manager@gmail.com` (role `Maintenance_Manager`; org user ID was queried read-only). | `Downtime_Record_Auto_Submit_Planned_Shutdown` submits the record with its `CreatedById` as submitter. The final approval and rejection actions send email alerts to the record creator. The approval state is stored in standard Approval History; the existing `Status__c` picklist and data are not changed. | Check-only validation `0AfjV000007MpvtSAC` passed 8/8 targeted Apex tests. Tests verified planned records enter Pending and an unplanned record is not submitted until changed to Planned. Actual approval/rejection by a human and email delivery remain pending deployment/runtime verification. |

The org had no existing Downtime Record approval process or requester notification alert. The metadata was added locally only. The creator is used as requester because `Downtime_Record__c` has no requester lookup. No criterion such as shutdown duration or production-loss threshold was invented; all records classified as Planned require approval. The approval process does not overwrite `Downtime_Record__c.Status__c` with values unsupported by its Ongoing/Completed/Cancelled picklist.

The single approval step uses the currently verified Maintenance Manager username directly because Classic ApprovalProcess metadata does not accept a role as an assigned approver type. If staffing changes, update the approval step to the replacement Maintenance Manager and revalidate. `Downtime_Record__c` has Private sharing, so the approver must retain existing read access; no security changes were made. Pending approval locks use `AdminOrCurrentApprover`, and the record is unlocked after final decision.
