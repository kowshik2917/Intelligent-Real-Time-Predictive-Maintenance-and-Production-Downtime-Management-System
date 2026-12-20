# D2 – Validation Rules Documentation

## Work Order rules

| Rule | Formula behavior | Error message and location | Runtime result |
|---|---|---|---|
| `Prevent_Invalid_Scheduled_Work_Dates` | `AND(NOT(ISBLANK(Scheduled_Start__c)), NOT(ISBLANK(Scheduled_End__c)), Scheduled_End__c < Scheduled_Start__c)` | `Scheduled End must be later than or equal to Scheduled Start.` on `Scheduled_End__c`. Equal timestamps are allowed. | Passed: ordered/equal dates saved; reversed dates were rejected with the configured message. |
| `Prevent_Invalid_WO_Status_Transition` | On updates when Status changes, permits Draft → Scheduled/Cancelled; Scheduled → In Progress/On Hold/Cancelled; In Progress → On Hold/Completed/Cancelled; On Hold → Scheduled/In Progress/Cancelled. Completed and Cancelled are terminal. | `Use an allowed Work Order status transition. Completed and Cancelled Work Orders are terminal.` on `Status__c`. | Passed: Draft → Scheduled saved; Draft → In Progress was rejected with the configured message. |

Local metadata has both rules active. The existing actual-work-date rule, `Prevent_Invalid_Actual_Work_Dates`, was also exercised by the same validation suite and passed its ordered/reversed scenarios.

## Other existing rules included in the validation suite

`ManufacturingValidationRuleTest` also passed the valid/invalid scenarios for `Sensor_Reading__c.Minimum_Threshold_Cannot_Exceed_Maximum`, `Downtime_Record__c.Prevent_Invalid_Downtime_Dates`, and `Maintenance_Plan__c.Prevent_Next_Maintenance_Before_Start`. These existing rules were not modified.

## Completion Notes

Completion Notes enforcement is implemented in the active before-save Flow `Work_Order_Require_Completion_Notes`, rather than a validation rule. The Flow checks the Long Text Area directly and blocks a Completed Work Order when the field is null. The active Flow test passed and confirmed the Work Order remains In Progress after rejection. Whitespace-only text is not tested or rejected by the current null check; changing that behavior requires a business decision and a supported implementation for Long Text Area.

## Execution evidence

- Initial focused Apex test run `707jV00000Ewrj1`: 11 passed, 0 failed. It exercised the deployed Epic D Flow, validation and approval behavior.
- Updated check-only validation `0AfjV000007MlCLSA0`: 6 focused tests passed, 0 failed; the changed Flow/test sources compiled and validated. This was check-only and did not deploy.

No validation rule or business formula was changed.
