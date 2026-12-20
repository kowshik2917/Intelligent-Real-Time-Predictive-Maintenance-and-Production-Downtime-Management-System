# F2 – Flow Test Results

Active org Flow results are from deployment test run `0AfjV000007LtlSSAS` and the final combined Apex run `707jV00000EsIzd`.

| Active Flow | Result | Element coverage |
|---|---|---:|
| `Maintenance_Alert_Create_Request` (active v1) | High and Critical alerts created mapped requests; Medium did not. Requalifying an alert did not create a duplicate. | 3/3 |
| `Work_Order_Require_Completion_Notes` (active v1) | Completing without notes was rejected with the configured Flow error; record remained In Progress. | 2/2 |
| `Work_Order_Update_Machine_Status` (active v4; manually reported) | Prior Apex test evidence for v2 verified the In Progress update and the other-active-Work-Order guard. After V4 activation, the Machine restoration path was successfully verified in Salesforce Debug (manual verification, not an Apex test). | Historical v2 coverage: 2/5; V4 element coverage not retrieved |

## Machine restoration verification

The V2 defect documented in the earlier test run was that a transition from In Progress to Completed did not newly meet the Flow start criteria, so the completion/restoration path did not execute. The user has now reported that V4 is active and that the Machine restoration path was successfully verified in Debug. This clears the previously reported restoration blocker. The earlier 2/5 element coverage applies to V2 only; no V4 coverage result or separate Apex regression run was provided.

V4 activation and Debug verification are recorded as manual org changes/results; no local Flow metadata was changed in this documentation task. Earlier Apex results remain historical and are preserved. Flow fault paths were not forced. No screenshot evidence was captured here.
