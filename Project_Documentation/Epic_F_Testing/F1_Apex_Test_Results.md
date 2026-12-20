# F1 – Apex Test Results

**Org:** `MaintenanceOrg`  
**Final test run:** `707jV00000EsIzd`  
**Final outcome:** 30 executions passed, 0 failed (29 test methods plus `@TestSetup`).

## Final suite

| Test class | Test methods | Coverage |
|---|---:|---|
| `SensorReadingIngestionRestTest` | 12 | Success, 200-record bulk, duplicate skip/collision, invalid/missing input, oversized batch, length/picklist/threshold validation, numeric overflow, and missing Create access |
| `AccountTriggerTest` | 5 | Trigger branches, Industry Flow interaction, bulk insert/update |
| `ManufacturingFlowTest` | 3 | Alert-to-request creation/duplicate prevention; completion notes; Machine enters maintenance and remains so while another Work Order is active |
| `ManufacturingValidationRuleTest` | 6 | All six local project validation rules, including Work Order status transitions |
| `MaintenanceApprovalTest` | 2 | High-cost approval/rejection and Critical-priority approval |
| `ManufacturingRecordSharingTest` | 1 | Owner, manager, and peer-role record visibility under deployed sharing configuration |

## Test-only deployments

- `0AfjV000007LtlSSAS`: `MaintenanceApprovalTest`, `ManufacturingFlowTest`, `ManufacturingValidationRuleTest`, and `SensorReadingIngestionRestTest`; 27/27 test methods passed.
- `0AfjV000007LxibSAC`: `ManufacturingRecordSharingTest`; 1/1 passed.
- `0AfjV000007LvYkSAK`: updated `SensorReadingIngestionRestTest`; 12/12 passed.

The final combined run after these deployments passed all 29 test methods. The original Work Order field-access error was caused by updating inserted `Work_Order__c` instances that still contained the non-updateable Master-Detail field `Maintenance_Request__c`. Tests now use sparse update records containing only `Id` and changed fields. Salesforce describe confirmed Work Order CRUD and editable fields are accessible; no permission was weakened or changed.

No production Apex or trigger was modified. `StudentTrigger` and unrelated academic/sample components were not tested or changed.

## Evidence

No UI screenshots were captured. The environment has no Salesforce UI capture facility; evidence remains pending and no images were fabricated.
