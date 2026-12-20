# Epic F – F1.2 Uncovered Apex Component Investigation

**Org:** `MaintenanceOrg`  
**Investigation date:** 2026-12-18  
**Scope:** Read-only retrieval and inspection of deployed `AccountTrigger`, `StudentTrigger`, `AccountTriggerHandler`, related Flow/validation metadata, and object schema. No source, org metadata, records, or settings were changed. No tests or deployments were run.

## Evidence collected

Salesforce CLI retrieved the three Apex components and two related Flows to `%TEMP%\EpicF_F12_Audit\`. The active validation rule `student__c.pn_rule` and the `student__c` object metadata were also retrieved there. The project source folders were not used as retrieval destinations. Tooling API confirmed both triggers are Active, API version 68.0; `AccountTriggerHandler` is Active, API version 68.0. The earlier Epic F coverage run reported 0% for the two triggers and handler.

## 1. `AccountTrigger`

**Object:** standard `Account`  
**Events:** before insert, before update, before delete  
**Status:** Active  
**Dependencies:** `AccountTriggerHandler.beforeinsert(Trigger.new)` and active org Flow `Industry_flow`.

### Deployed logic

- **Before insert:** calls the handler, which loops through the incoming Accounts and sets `Industry = 'Banking'` when Industry is null.
- **Before update:** for every Account, compares `Phone` with `Trigger.oldMap`. It sets `Description` to `Account is Updated` if Phone changed, otherwise to `Account phone is not Updated`. The Description assignment occurs on every update, even when only an unrelated field changed.
- **Before delete:** calls `addError('You cannot delete cold rating records')` for each record whose `Rating` is `Cold`.

Fields read or written: `Industry`, `Phone`, `Description`, and `Rating`. The trigger performs no explicit DML and has no `try/catch`; the delete `addError` is its intentional rejection mechanism. No direct recursive DML path exists.

### Flow interaction

The active `Industry_flow` is a before-save record-triggered Flow on Account **Create**. It sets `Description` based on Industry: Banking → `The account industry is banking`; Technology → `The account industry is IT`; Education → `The account industry is education`; otherwise → `No description selected`.

Salesforce runs before-save record-triggered Flows immediately before Apex before triggers ([Salesforce Help: Before-Save Record-Triggered Flows](https://help.salesforce.com/s/articleView?id=sf.flow_concepts_trigger_record.htm&language=en_US&type=5)). Therefore, for an Account inserted with blank Industry, the Flow assigns the default Description first, then the trigger changes Industry to Banking; Description is not recalculated and can disagree with Industry. For insertions with Banking already supplied, both mechanisms produce a consistent Industry/Description pair. The Flow is create-only, while the trigger's Description assignment runs on update; update behavior is therefore owned by the trigger.

No active Account validation rule appeared in the org's validation-rule inventory. The Account Flow has no explicit Fault connector; the trigger has no catch block.

### Test scenarios required

| Category | Scenario and assertion |
|---|---|
| Positive insert | Insert an Account with Industry null. Assert Industry becomes Banking and capture the observed Description (`No description selected` under current Flow-before-trigger ordering) as a regression/consistency finding. |
| Positive insert | Insert Accounts with Banking, Technology, Education, and another permitted Industry; assert the trigger preserves nonblank Industry and the Flow's Description branch. |
| Positive update | Change Phone; assert Description becomes `Account is Updated`. |
| Negative/alternate update | Update another field without changing Phone; assert Description becomes `Account phone is not Updated`. This currently overwrites any prior description. |
| Positive delete | Delete a non-Cold Account. |
| Negative delete | Attempt to delete a Cold Account using `Database.delete(records, false)`; assert a failed `SaveResult` with the trigger's error. Verify mixed Cold/non-Cold bulk deletion is partial as expected. |
| Bulk | Exercise 200 mixed Accounts for insert defaults, Phone/no-Phone updates, and mixed-rating deletes. Assert each row independently and check governor-safe behavior. |
| Exception/automation | Verify Flow and trigger outcomes together on insert; assert no unhandled errors for valid Accounts and observe the null-Industry Description mismatch. No custom exception handler exists. |

Test data should use unique Account names, explicit Industry/Phone/Rating values, and stable input records. Use partial DML for the expected `addError` path so one rejected row does not mask other bulk outcomes.

## 2. `AccountTriggerHandler`

**Object:** `Account`, via `AccountTrigger` before insert  
**Status:** Active  
**Purpose:** Bulk loop that assigns the default Industry `Banking` only when the incoming Account's Industry is null.

The method is named `beforeinsert` and accepts `List<Account>`. It performs no query or DML and has no exception handling. The only branch is null versus non-null Industry. No local or org test class named for this handler was found; it is exercised only if an Account trigger test invokes the before-insert event.

Required tests are the insert tests and 200-row mixed Industry bulk case above. Assert both that null values are defaulted and that supplied Industries remain untouched. Avoid testing this method only as an isolated unit if it is not independently exposed by test-visible design; trigger-level DML covers the deployed invocation path.

## 3. `StudentTrigger`

**Object:** `student__c`  
**Event:** before insert only  
**Status:** Active  
**Dependencies:** required lookup `department__c`, active validation rule `student__c.pn_rule`, active scheduled Flow `deleteflow` on `department__c`.

### Deployed logic

For each new Student record, if `Name == 'Kowshik'`, the trigger overwrites these values:

- `Roll_number__c` = `A23126510213`
- `department__c` = `a02jV000003f0S9QAI`
- `Gender__c` = `Male`
- `email__c` = `kowshik@gmail.com`
- `student_fee__c` = `50000`
- `Dob__c` = 2005-01-01
- `phno__c` = `9618015796`

The source spells some field/object names with different capitalization (`Roll_Number__c`, `Department__c`, `Email__c`, `DOB__c`, `Student__c`) from the canonical names returned by org describe (`Roll_number__c`, `department__c`, `email__c`, `Dob__c`, `student__c`). Apex resolves these references in the deployed code; integrations and new test source should use the canonical describe names.

The trigger performs no explicit DML, has no else branch, and has no `try/catch`. It does not recurse directly. It does, however, override supplied values for matching names, which is a data integrity and privacy concern.

### Schema and active validation dependencies

Org describe confirms these required create fields:

- `department__c` (Lookup to `department__c`)
- `Apply_Leave__c` (Boolean)

`Gender__c` is a restricted picklist with active API values `MALE`, `FEMALE`, and `OTHER`. The trigger assigns `Male`, which does not match the canonical active value `MALE`; this is a concrete mismatch and is expected to cause a restricted-picklist DML error when the branch executes. No test was run to prove the exact runtime exception.

The active rule `student__c.pn_rule` is:

```text
LEN(phno__c) <> 10
```

Error message: `please enter valid phone number`; error field: `phno__c`. The trigger's hard-coded phone has ten digits, but every nonmatching Student insert must also supply a ten-character phone value or the validation rule rejects it.

The hard-coded Department ID was queried read-only and currently resolves to `department__c` record `CSE`. This makes the branch dependent on an org-specific record ID. A self-contained Apex test with `SeeAllData=false` cannot create a Department with that exact Salesforce ID, so it cannot reliably exercise the branch without changing the implementation or using org data.

The active scheduled Flow `deleteflow` targets `department__c` and has a one-time schedule dated 2026-11-10 at 02:00 UTC. Its delete operation filters Department Name = `CSE`. The CSE row still existed when queried for this investigation, but the Flow's execution/interview history was not checked; whether the scheduled deletion ran or will retry is unverified. This is a direct dependency risk because the trigger assigns that Department to every matching Student.

### Test scenarios required

| Category | Scenario and assertion |
|---|---|
| Positive/nonmatching | Insert a Student whose Name is not Kowshik. Supply a valid Department record, `Apply_Leave__c`, a 10-digit `phno__c`, and any supplied Gender from `MALE/FEMALE/OTHER`. Assert the trigger leaves caller values unchanged. |
| Matching branch | Insert Name `Kowshik` with required fields and assert each hard-coded assignment. First resolve the restricted Gender mismatch and fixed Department dependency; in current state, the insert is expected to fail before these post-insert assertions can pass. |
| Negative picklist | Exercise the matching branch and capture the DML error caused by `Gender__c = 'Male'` against the restricted values. Use partial DML to inspect the error without aborting the whole test. |
| Negative validation | For a nonmatching name, submit a phone shorter/longer than 10 characters and assert `pn_rule` rejects it. Also test an exact 10-character value as valid. |
| Negative required fields | Omit `Apply_Leave__c` or `department__c` independently and verify the platform rejects the record. |
| Bulk | Insert 200 mixed matching and nonmatching Students. Assert per-row behavior and partial failures; matching rows expose the Gender/Department issues. |
| Exception/lookup | Verify invalid or unavailable Department references and the scheduled CSE deletion dependency. Current hard-coded ID prevents isolated test construction of the matching path. |

Minimal valid nonmatching test data requires `Apply_Leave__c` true/false, a Department record, and a 10-digit phone. The current matching branch needs org data because it hard-codes the CSE record ID. Prefer approval to replace that coupling with a configured lookup mechanism before writing deterministic tests; no such change is made here.

## 4. Business relevance and ownership

| Component | Relevance assessment |
|---|---|
| `StudentTrigger` | **Unrelated** to predictive maintenance: it operates on academic `student__c` and `department__c`, hard-codes an individual-looking record profile, and has an academic validation rule. It is an existing active org customization, likely sample/training logic, but ownership and production intent require confirmation. Do not assume it is safe to delete or alter. |
| `AccountTrigger` | **Not manufacturing-specific.** It is an existing customization on standard Account with generic Industry, Phone, Description and Rating behavior. Its simplicity resembles training/sample code, but business ownership is unverified; treat it as an existing customization pending owner confirmation. |
| `AccountTriggerHandler` | Supporting class for `AccountTrigger`; same ownership/relevance status as that trigger. |

No component references any of the nine manufacturing custom objects or Epic E sensor ingestion classes. Their current association with the manufacturing project is unverified; they appear unrelated to Epic A–E.

## 5. Coverage and testing status

The prior Epic F Tooling API coverage query reported `AccountTrigger` 0/12 lines, `StudentTrigger` 0/9, and `AccountTriggerHandler` 0/4. No tests were executed during F1.2. These three components therefore remain without adequate test evidence. The parent Epic F audit records the latest Sensor Reading test run and org-wide coverage separately.

## 6. Limitations and approval gate

- Org-owned sources were retrievable and inspected; the only metadata retrievals were written to the OS temporary directory.
- No current `Account` validation rule was returned by the deployed validation-rule inventory. `student__c.pn_rule` was retrieved and inspected.
- Current CSE record existence is verified, but the scheduled Flow's execution state is not.
- No runtime DML was attempted, so the restricted-picklist failure for `Male` is a metadata/source mismatch with an expected outcome, not a test result.
- No test class, Apex code, Flow, validation rule, org setting, or Salesforce record was changed.

Recommended next step: confirm ownership and intended business use with the Salesforce org owner. If these are retained customizations, approve a separate test implementation after resolving the restricted Gender value, hard-coded Department ID, and Account Flow/trigger Description inconsistency. Await explicit approval before making those changes.
