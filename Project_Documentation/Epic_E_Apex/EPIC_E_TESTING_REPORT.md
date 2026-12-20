# Epic E – Testing Report

## Check-only deployment and Apex test results

Command executed against `MaintenanceOrg`:

```powershell
sf project deploy start --manifest manifest/epic_e_apex.xml --target-org MaintenanceOrg --dry-run --test-level RunSpecifiedTests --tests SensorReadingIngestionRestTest --wait 10
```

**Validation job:** `0AfjV000007LWyYSAW`  
**Status:** Succeeded (check-only; no components persisted)  
**Components:** 3 Apex classes validated  
**Tests:** 7 run, 0 failures. The exact coverage breakdown was not retained from the final successful job output.

| Test method | Result |
|---|---|
| `insertsOneReadingAndLeavesFormulaToSalesforce` | Passed; confirms both Normal and Abnormal formula results |
| `insertsBulkOfTwoHundredReadings` | Passed |
| `skipsExistingReadingWithoutUpdatingIt` | Passed |
| `rejectsInvalidThresholdsAndPicklists` | Passed; also checks missing required timestamp |
| `rejectsUnknownMachineAndRepeatedIdsInBatch` | Passed |
| `rejectsBatchOverLimitAndMalformedJson` | Passed |
| `rejectsUserWithoutSensorCreatePermission` | Passed |

## Not tested / limits

- The REST tests invoke the resource method in Apex test context; no external OAuth client or end-to-end HTTP call was made.
- Field-level denial is enforced in code, but a separate user with object Create and selectively denied field access was not available for an isolated negative test. The Standard User test verifies object CRUD denial.
- Concurrent duplicate inserts, transaction contention and API rate/load behavior were not simulated.
- Existing Flow and approval runtime behavior was not tested by this run. Salesforce reported existing Flow elements as uncovered; this is not a Flow pass result.
- No Queueable, Batch, Scheduled Apex or Platform Event code exists, so those execution modes were not tested.
- No production data was inserted; test records were isolated and rolled back by the Apex test framework.

## Static analysis

Salesforce Code Analyzer was invoked against the new Apex files. The PMD, CPD and Salesforce Graph Engine components could not start because Java 11+ is not installed (`spawn java ENOENT`). The analyzer therefore did not provide a complete Apex static-analysis result. No violations from those engines can be claimed or ruled out.

