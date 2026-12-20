# F5 – Code Coverage Report

**Org:** `MaintenanceOrg`  
**Final test run:** `707jV00000EsIzd`  
**Test executions:** 30 passed, 0 failed  
**Org-wide Apex coverage:** **75%** (meets the 75% target)

The 75% figure is from Apex test run `707jV00000EsIzd`. Subsequent manual changes reported for Flow V4 and sharing OWD do not change this Apex result. No newer Apex run or V4 Flow element coverage was provided.

## Per-class results

| Apex class/trigger | Coverage | Uncovered lines |
|---|---:|---|
| `AccountTrigger` | 100% | None |
| `AccountTriggerHandler` | 100% | None |
| `SensorReadingIngestionService` | 95% | 120, 121, 127, 128, 140, 162 |
| `SensorReadingIngestionRest` | 93% | 27–28 |

The remaining service lines are defensive query/general exception and read/FLS-denial handlers; REST lines 27–28 are the generic unexpected-exception response. Those paths were not artificially induced. The test suite increased org-wide coverage from the previously reported 71% to 75% using project-relevant edge cases, including numeric precision rejection and unique-ID conflict handling. No academic or sample code was tested to inflate coverage.

## Deployment and test evidence

- `0AfjV000007LtlSSAS`: four test classes deployed; 27/27 selected methods passed.
- `0AfjV000007LxibSAC`: sharing diagnostic test deployed; 1/1 passed.
- `0AfjV000007LvYkSAK`: final ingestion conflict test deployed; 12/12 ingestion methods passed.
- Final combined run `707jV00000EsIzd`: 29 test methods plus setup execution; 100% passed; org-wide coverage 75%.

Flow element coverage is recorded in `F2_Flow_Test_Results.md`; it is separate from Apex line coverage. V2's historical 2/5 element coverage is retained as historical evidence; the V4 Machine restoration path was manually verified in Debug, but its element coverage was not retrieved.
