# Epic E – Trigger Reference

## Manufacturing triggers created

**None.** The current business rules do not justify a new trigger without duplicating existing declarative automation:

- High/Critical Maintenance Alert request creation is handled by active Flow `Maintenance_Alert_Create_Request`.
- Machine status transitions are handled by active Flow `Work_Order_Update_Machine_Status`.
- Completion Notes enforcement is handled by active Flow `Work_Order_Require_Completion_Notes`.
- Date and status restrictions are active Validation Rules.
- High-cost and Critical request routing is handled by active Approval Processes.
- Sensor status and downtime duration are formula fields.

The sensor ingestion endpoint is a service entry point and does not require a Sensor Reading trigger. It validates its own input and inserts records in user mode; Salesforce evaluates existing validation rules and formulas.

## Existing org triggers (not modified)

| Trigger | Target | Org status | Project relationship |
|---|---|---|---|
| `AccountTrigger` | `Account` | Active | Existing Account-only behavior; no manufacturing references found. |
| `StudentTrigger` | `student__c` | Active | Existing student/academic behavior; no manufacturing references found. |

Neither trigger exists in the local Salesforce project, and neither was changed. Do not add Epic E logic to these unrelated triggers.

## Future trigger criteria

Add a single trigger and separate handler for an object only after a specific Apex-only invariant or transaction requirement is approved. Before adding one, review active Flow versions and test Flow/trigger order, bulk behavior, recursion, security context and error handling.

