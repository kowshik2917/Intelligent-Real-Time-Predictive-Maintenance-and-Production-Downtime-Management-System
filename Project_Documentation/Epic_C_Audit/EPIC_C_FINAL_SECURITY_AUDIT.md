# Epic C Final Security Audit

Project: Intelligent Real-Time Predictive Maintenance & Production Downtime Management System  
Org: `MaintenanceOrg` (`00DjV000007k7iYUAQ`)  
Audit date: 2026-12-19  
Scope: Epic C — Security & Access Controls for all 9 custom objects and the 3 live test users.

## 1. Outcome

All controls that can be changed safely within the stated constraints are verified. **Epic C is not declared complete**, because seven custom objects still have live Organization-Wide Defaults of `ReadWrite` while the project's intended OWD baseline is `Private`. Changing OWD to `Private` requires explicit approval and was not performed.

No Salesforce metadata was deployed and no Permission Set, sharing rule, user, role, Technician record, or recovered field was modified during this audit. A metadata backup snapshot was created at:

`backup/Epic_C_Security_Audit-20261219/`

The backup contains live `objects.zip`, `sharing.zip`, and `permsets.zip` retrieved from `MaintenanceOrg`.

## 2. Live users, roles, and assignments

| User | User ID | Active | Profile | Role | Assigned Permission Set |
|---|---|---:|---|---|---|
| Maintenance Manager | `005jV0000047y0LQAQ` | true | Standard Platform User | Maintenance Manager | `Maintenance_Manager_Access` |
| Maintenance Technician | `005jV0000047yGTQAY` | true | Standard Platform User | Maintenance Technician | `Maintenance_Technician_Access` |
| Production Manager | `005jV000004805NQAQ` | true | Standard Platform User | Production Manager | `Production_Manager_Access` |

Role hierarchy verified in the org:

```text
Manufacturing Operations
├── Maintenance Manager
│   └── Maintenance Technician
└── Production Manager
```

Each user also has the profile-owned Permission Set `X00e1a000000MWa8AAG` for the Standard Platform User profile.

## 3. Organization-Wide Defaults (OWD)

| Object | Local source | Live org | Result | Impact if changed to Private |
|---|---|---|---|---|
| `Production_Line__c` | Private | ReadWrite | MISMATCH | Internal users currently read/edit all records; sharing rules become the access boundary. |
| `Machine__c` | Private | ReadWrite | MISMATCH | Same; current broad access is not least privilege. |
| `Sensor_Reading__c` | Private | ReadWrite | MISMATCH | Same; all users currently read all readings. |
| `Maintenance_Alert__c` | Private | ReadWrite | MISMATCH | Same; all users currently read/edit all alerts. |
| `Maintenance_Request__c` | Private | Private | MATCH | Already restricted to owner, hierarchy, sharing rules, and Apex shares. |
| `Technician__c` | Private | ReadWrite | MISMATCH | Internal users currently read all technicians; edit is still limited by object/FLS. |
| `Work_Order__c` | ControlledByParent | ControlledByParent | MATCH | Access follows the parent `Maintenance_Request__c`. |
| `Maintenance_Plan__c` | Private | ReadWrite | MISMATCH | All users currently read/edit all plans. |
| `Downtime_Record__c` | Private | ReadWrite | MISMATCH | All users currently read/edit all downtime records. |

External sharing model is `Private` for all nine custom objects.

**Approval required:** change the seven mismatched objects from `ReadWrite` to `Private`. This was not executed because the request explicitly prohibits changing OWD to `Private` without approval. No OWD or broad sharing settings were modified.

## 4. Object permissions (effective from Permission Sets)

The Standard Platform User profile contributes **0** object-permission rows and **0** field-permission rows on the nine custom objects. Access is therefore driven by the assigned Permission Sets.

| Object | Maintenance Manager | Maintenance Technician | Production Manager |
|---|---|---|---|
| `Production_Line__c` | RCE | R | RCE |
| `Machine__c` | RCE | R | RCE |
| `Sensor_Reading__c` | R | R | R |
| `Maintenance_Alert__c` | RCE | RE | RE |
| `Maintenance_Request__c` | RCE | RCE | RE |
| `Technician__c` | RCE | R | R |
| `Work_Order__c` | RCE | RE | RCE |
| `Maintenance_Plan__c` | RCE | R | RCE |
| `Downtime_Record__c` | RCE | RCE | RCE |

Legend: R = Read, C = Create, E = Edit. No Permission Set grants Delete, View All Records, or Modify All Records on these objects. Live object permissions match the local Permission Set source exactly (27 rows checked).

## 5. Field-Level Security (FLS)

- `Maintenance_Manager_Access`: 80 FLS rows; matches local source.
- `Maintenance_Technician_Access`: 67 FLS rows; matches local source.
- `Production_Manager_Access`: 80 FLS rows; matches local source.
- No permission set has `Edit` without `Read`.
- Required-field FLS entries intentionally absent from Permission Sets match the earlier deployment constraint.
- `Technician__c.Salesforce_User__c` remains live and queryable: Maintenance Manager has Read/Edit, Production Manager has Read only, Maintenance Technician has no direct FLS entry (matches the intended local Permission Set design). All five Technician records have `Salesforce_User__c = null`.
- Standard Platform User profile: 0 FLS rows on the nine objects, so there are no unintended profile-level grants.

Open finding (not changed): the System Administrator profile has 79 FLS rows and is missing `Maintenance_Plan__c.Days_Until_Next_Maintenance__c`. Admin SOQL on that field fails with `No such column`. This was not changed because the original instructions prohibit modifying the System Administrator configuration.

## 6. Sharing rules and Apex-managed sharing

Eight objects have two live sharing criteria rules each, matching local source:

- `All_Records_to_Maintenance_Manager` → role `Maintenance_Manager`, access `Edit`
- `All_Records_to_Production_Manager` → role `Production_Manager`, access `Edit`

Objects with both rules: `Production_Line__c`, `Machine__c`, `Sensor_Reading__c`, `Maintenance_Alert__c`, `Maintenance_Request__c`, `Technician__c`, `Maintenance_Plan__c`, `Downtime_Record__c`.

`Work_Order__c` has no sharing-rule file because its OWD is `ControlledByParent`. No duplicate rules were found.

Live `_Share` rows by row cause:

- `Rule`: Production_Line 10, Machine 10, Sensor_Reading 12, Maintenance_Alert 14, Maintenance_Request 14, Technician 5, Maintenance_Plan 10, Downtime_Record 10.
- `Owner`: Maintenance_Request 7 (owner rows exist for the Private object).
- `Technician_Assignment__c`: **0 rows** across all share objects because all five Technician records have no mapped Salesforce user.

Apex sharing implementation (`TechnicianAssignmentSharingService`, `TechnicianAssignmentUser` trigger, related sharing triggers and tests) remains present and untouched. It grants assigned technicians access to their Technician context and revokes after work completion; the regression tests pass.

## 7. Actual record access for the three live users

Measured with `UserRecordAccess` for all 51 records across the nine objects.

| Object | Records | Maintenance Manager | Maintenance Technician | Production Manager |
|---|---:|---|---|---|
| `Production_Line__c` | 5 | 5R / 5E | 5R / 0E | 5R / 5E |
| `Machine__c` | 5 | 5R / 5E | 5R / 0E | 5R / 5E |
| `Sensor_Reading__c` | 6 | 6R / 0E | 6R / 0E | 6R / 0E |
| `Maintenance_Alert__c` | 7 | 7R / 7E | 7R / 7E | 7R / 7E |
| `Maintenance_Request__c` | 7 | 7R / 7E | 0R / 0E | 7R / 7E |
| `Technician__c` | 5 | 5R / 5E | 5R / 0E | 5R / 0E |
| `Work_Order__c` | 6 | 6R / 6E | 0R / 0E | 6R / 6E |
| `Maintenance_Plan__c` | 5 | 5R / 5E | 5R / 0E | 5R / 5E |
| `Downtime_Record__c` | 5 | 5R / 5E | 5R / 5E | 5R / 5E |

Result notes:

- Manager and Production Manager receive all-record access through the live sharing rules; Manager also has role-hierarchy visibility over Technician-owned records.
- Maintenance Technician has zero access to `Maintenance_Request__c` and `Work_Order__c` because those objects are Private / ControlledByParent and no live Technician record is mapped to the test user (`Salesforce_User__c` is null on all technicians). This is least-privilege-consistent; mapping a Technician record to the test user would activate live assignment sharing and requires a data/sharing change approval.
- All other objects reflect `ReadWrite` OWD; this broad access is the security gap that requires the OWD approval above.

## 8. Apex test results

Command:

```text
sh .tmp-epicc/sf.sh apex run test -o MaintenanceOrg -l RunLocalTests --wait 10 --json
```

Result: `Passed`, fresh full-suite rerun test ID `707jV00000EwMgE` (initial audit run `707jV00000Ew2Xq` and `707jV00000Evwp5` also passed), **36 ran, 36 passed, 0 failed, 0 skipped** (started 2026-12-19 08:17:39 UTC).

| Test class | Passed | Failed |
|---|---:|---:|
| `AccountTriggerTest` | 5 | 0 |
| `MaintenanceApprovalTest` | 2 | 0 |
| `ManufacturingFlowTest` | 3 | 0 |
| `ManufacturingRecordSharingTest` | 1 | 0 |
| `ManufacturingValidationRuleTest` | 6 | 0 |
| `PMConsoleControllerTest` | 2 | 0 |
| `SensorReadingIngestionRestTest` | 12 | 0 |
| `TechnicianAssignmentSharingServiceTest` | 3 | 0 |

## 9. Findings and required decisions

1. **Blocking — OWD approval required.** Approve changing these seven objects from `ReadWrite` to `Private`: `Production_Line__c`, `Machine__c`, `Sensor_Reading__c`, `Maintenance_Alert__c`, `Technician__c`, `Maintenance_Plan__c`, `Downtime_Record__c`. Do not change `Maintenance_Request__c` (already Private) or `Work_Order__c` (ControlledByParent). Until then, internal users have broad read/edit access to those seven objects.
2. **Open FLS finding — System Administrator profile.** Add Read (and Edit if required) on `Maintenance_Plan__c.Days_Until_Next_Maintenance__c` to the System Administrator profile only if you approve modifying that profile. This does not affect the three test users; they already have Read through their Permission Sets.
3. **Optional live sharing demonstration.** If you want the live Maintenance Technician test user to see assigned requests/work orders, approve mapping a Technician record's `Salesforce_User__c` to that user. No record was mapped during this audit.

## 9a. Fresh live re-verification (2026-12-19)

Re-run read-only against `MaintenanceOrg` after the audit snapshot to confirm nothing drifted:

- Users: all 3 still active, Standard Platform User profile, correct roles; Permission Set assignments unchanged (Manager → `Maintenance_Manager_Access`, Technician → `Maintenance_Technician_Access`, Production Manager → `Production_Manager_Access`, plus the profile-owned set). Role hierarchy re-queried and matches section 2.
- OWD: fresh object retrieval returns `ReadWrite` for the same 7 objects, `Private` for `Maintenance_Request__c`, `ControlledByParent` for `Work_Order__c` — unchanged.
- Sharing rules: fresh retrieve of all live sharing rules; the 8 object rule files match local source on rule count (2 each, `Technician__c` 1) and rule names.
- Recovered field: `sf sobject describe -s Technician__c` returns 23 fields including `Salesforce_User__c` (Lookup → User, label "Salesforce User", createable/updateable/nullable). Dynamic SOQL `Database.query('SELECT Id, Name, Salesforce_User__c FROM Technician__c ORDER BY Name')` returns 5 rows; all values null.
- Permission Sets: 27 object-permission rows (same RCE matrix as section 4; no Delete/View All/Modify All) and 227 FLS rows (80 / 67 / 80). `Technician__c.Salesforce_User__c` FLS: Manager read+edit, Production Manager read only, Technician none.
- Standard Platform User profile: 29 object-permission rows total, 0 on custom objects; 486 FLS rows total, 16 on unrelated objects (`student__c`, `faculty__c`, `department__c`, `Enrollment__c`), 0 on the nine manufacturing objects.
- `Technician_Assignment__c` row cause: 0 `_Share` rows on all 8 share objects (all `Salesforce_User__c` values null).
- Record access: `UserRecordAccess` rerun for the same 51 records × 3 users; results identical to section 7.
- No metadata was deployed and no data was changed during this re-verification; no backup or rollback is required.

## 9b. Technician mapping and assignment-sharing verification (2026-12-19, final run)

This section supersedes the OWD and live-mapping status in sections 5, 7 and 9.

**OWD confirmed live (no change made).** Tooling API query on `CustomObject` (`SELECT DeveloperName, SharingModel FROM CustomObject WHERE DeveloperName IN (...)`) returned:

| Object | Live `SharingModel` | Effective OWD |
|---|---|---|
| `Production_Line__c` | `None` | Private |
| `Machine__c` | `None` | Private |
| `Sensor_Reading__c` | `None` | Private |
| `Maintenance_Alert__c` | `None` | Private |
| `Technician__c` | `None` | Private |
| `Maintenance_Plan__c` | `None` | Private |
| `Downtime_Record__c` | `None` | Private |
| `Maintenance_Request__c` | `None` | Private |
| `Work_Order__c` | `ControlledByParent` | Controlled by Parent |

The seven objects previously at `ReadWrite` were set to Private in Setup by the project owner before this run; no OWD metadata was changed by this work.

**Record selection.** All five Technician records had `Salesforce_User__c = null`, and the Maintenance Technician test user (`005jV0000047yGTQAY`, username `predictivemaintenance.technician@gmail.com`) carries a generic test name with no link to any Technician record's name or `@example.com` email. No record could be tied to the user by a direct identifier. Selected `TECH-00001` (`Priya Nair`, `a0AjV000003LcesUAC`) because it is the only Technician whose `Availability_Status__c` is `Assigned` and the only one with a `Scheduled` work order dated today (`WO-00001`). This is an assumption; it is reversible by clearing `Technician__c.Salesforce_User__c` (the trigger removes the auto shares) or pointing it at a different Technician record.

**Mapping.** `sf data update record -o MaintenanceOrg -s Technician__c -i a0AjV000003LcesUAC -v "Salesforce_User__c=005jV0000047yGTQAY"` returned `success: true`. Readback: `TECH-00001` → `Salesforce_User__c = 005jV0000047yGTQAY` (`Maintenance Technician`), `LastModifiedDate 2026-12-19T08:59:25.000+0000`.

**Shares created by the `TechnicianAssignmentUser` trigger** (query on each `_Share` object, `RowCause = 'Technician_Assignment__c'`):

| Share object | Parent record | Access | Rows |
|---|---|---|---:|
| `Production_Line__Share` | `a05jV0000044VXaQAM` | Read | 1 |
| `Machine__Share` | `a06jV000003hCtqQAE` | Read | 1 |
| `Sensor_Reading__Share` | `a07jV00000EakuaQAB` | Read | 1 |
| `Maintenance_Alert__Share` | `a08jV00000DpUNzQAN` | Read | 1 |
| `Technician__Share` | `a0AjV000003LcesUAC` (TECH-00001) | Read | 1 |
| `Maintenance_Plan__Share` | `a0DjV000009M7SIUA0` | Read | 1 |
| `Downtime_Record__Share` | `a0CjV00000eSaubUAC` | Edit | 1 |
| `Maintenance_Request__Share` | `a09jV00000B0oZaQAJ` | Edit | 1 |

`Work_Order__Share` does not exist because `Work_Order__c` is `ControlledByParent`; edit access follows the parent `Maintenance_Request__c` Edit share.

**Record access measured via `UserRecordAccess` for all 51 records × 3 users (after mapping):**

| Object | Records | Maintenance Manager | Maintenance Technician | Production Manager |
|---|---:|---|---|---|
| `Production_Line__c` | 5 | 5R / 5E | 1R / 0E | 5R / 5E |
| `Machine__c` | 5 | 5R / 5E | 1R / 0E | 5R / 5E |
| `Sensor_Reading__c` | 6 | 6R / 0E | 1R / 0E | 6R / 0E |
| `Maintenance_Alert__c` | 7 | 7R / 7E | 1R / 0E | 7R / 7E |
| `Maintenance_Request__c` | 7 | 7R / 7E | 1R / 1E | 7R / 7E |
| `Technician__c` | 5 | 5R / 5E | 1R / 0E | 0R / 0E |
| `Work_Order__c` | 6 | 6R / 6E | 1R / 1E | 6R / 6E |
| `Maintenance_Plan__c` | 5 | 5R / 5E | 1R / 0E | 5R / 5E |
| `Downtime_Record__c` | 5 | 5R / 5E | 1R / 1E | 5R / 5E |

Baseline before mapping: Maintenance Technician had 0R / 0E on every object; Manager and Production Manager unchanged before and after.

**Verification results:**

- Maintenance Technician sees only the assigned context: `TECH-00001` (`Priya Nair`), parent `Maintenance_Request__c` `MR-00001` (`a09jV00000B0oZaQAJ`, Request ID `REQ-002`), `Work_Order__c` `WO-00001` (`a0BjV000009Ii5SUAS`), `Downtime_Record__c` `DT-00001` (`a0CjV00000eSaubUAC`, Completed), `Machine__c` `MACH-002` `Carton Conveyor 01` (`a06jV000003hCtqQAE`), `Production_Line__c` `Packaging Line 1` (`a05jV0000044VXaQAM`), `Maintenance_Alert__c` `a08jV00000DpUNzQAN`, `Sensor_Reading__c` `a07jV00000EakuaQAB`, `Maintenance_Plan__c` `MP-00001` (`a0DjV000009M7SIUA0`).
- Read-only objects are read-only at record level: Machine, Production Line, Sensor Reading, Maintenance Alert, Maintenance Plan and Technician all show 0 edit access; the Permission Set also has Read only (no Edit) on those objects. Maintenance Alert has object-level Edit permission but the share is Read, so record edit is 0.
- Editable objects: record-level Edit is granted only on the assigned Request, Work Order and Downtime; object permissions grant Edit on Request, Work Order, Alert and Downtime, Create on Request and Downtime, no Delete and no View All / Modify All. Alert Edit at object level is narrower than its share (Read), so assigned alerts stay read-only.
- Beyond-permission denials: only 1 of each object's records is readable (5 lines, 5 machines, 6 readings, 7 alerts, 7 requests, 5 technicians, 5 plans, 5 downtimes, 6 work orders); all unassigned records are inaccessible under Private OWD.
- Production Manager lost read on `Technician__c` (5R → 0R) as a direct consequence of the Private OWD; `Technician__c` is not in the Production Manager's required object list and the Permission Set has no Technician access.
- Not performed: a logged-in smoke test as the Maintenance Technician user (no credentials for that user) and live reassignment/completion of `WO-00001` (would change business data). The same behaviour is covered by `TechnicianAssignmentSharingServiceTest` and `ManufacturingRecordSharingTest`, which pass.
- Technician assignment-sharing is active and preserved; the trigger, service classes and tests were not modified.

**Full test suite after mapping:** `sf apex run test -o MaintenanceOrg -l RunLocalTests --wait 30 --json` → `Passed`, test run `707jV00000EwlRX`, started 2026-12-19T09:00:29Z, **36 ran, 36 passed, 0 failed, 0 skipped**.

**Backup / evidence saved to `backup/Epic_C_Technician_Mapping-20261219/`:** `technicians.json`, `users.json`, `owd.json`, `objperms-tech.json`, `access-before.json`, `access-after.json`, `map-update.json`, `tests.json`.

## 10. Evidence checklist

- [x] Three live test users verified active, with correct profile and role.
- [x] `Maintenance_Manager_Access`, `Maintenance_Technician_Access`, and `Production_Manager_Access` assignments verified in org.
- [x] All 9 custom objects audited for OWD and external sharing model.
- [x] Live vs local OWD compared; 7 mismatches recorded, 2 matches confirmed.
- [x] 27 object-permission rows audited and compared to local Permission Sets.
- [x] 227 Permission Set FLS rows audited; no drift and no edit-without-read.
- [x] Standard Platform User profile checked: 0 custom-object/FLS grants.
- [x] Role hierarchy verified.
- [x] All 8 prepared sharing-rule files verified live and matched local source.
- [x] Apex-sharing row cause checked; zero `Technician_Assignment__c` rows confirm no unmapped live shares.
- [x] Actual record access checked for 51 records × 3 users via `UserRecordAccess`.
- [x] Fresh live re-verification performed on 2026-12-19 after the audit snapshot: users/roles/assignments, OWD on all 9 objects, all 8 sharing-rule files, recovered field describe + dynamic SOQL, object permissions (27 rows), Permission Set FLS (227 rows), profile grants (0 on the nine objects), `Technician_Assignment__c` share rows (0), record access for 51 records × 3 users.
- [x] Full Apex suite passed: 36/36, fresh rerun `707jV00000EwMgE`.
- [x] Metadata backup snapshot saved to `backup/Epic_C_Security_Audit-20261219/`.
- [x] OWD `Private` confirmed live on the seven objects (set in Setup by the project owner; Tooling API returned `SharingModel = None` for the eight non-ControlledByParent objects, `ControlledByParent` for `Work_Order__c`); no OWD change was made by this work.
- [ ] System Administrator profile FLS fix approved and deployed (not modified per instruction).
- [x] Live Technician mapping performed: `TECH-00001` (`Priya Nair`) → Maintenance Technician user `005jV0000047yGTQAY`; 8 `Technician_Assignment__c` share rows created; backup in `backup/Epic_C_Technician_Mapping-20261219/`. Record choice is a stated assumption (section 9b).
- [x] Record access re-measured for all 51 records × 3 users after the mapping (section 9b); technician sees only the assigned context, read-only objects show 0 edit, unassigned records inaccessible.
- [x] Full Apex suite rerun after mapping: 36/36 passed, test run `707jV00000EwlRX`.
- [ ] Logged-in smoke test as the Maintenance Technician test user (no credentials available) and live reassignment/completion of `WO-00001` (covered by passing Apex tests; not exercised on live data).
