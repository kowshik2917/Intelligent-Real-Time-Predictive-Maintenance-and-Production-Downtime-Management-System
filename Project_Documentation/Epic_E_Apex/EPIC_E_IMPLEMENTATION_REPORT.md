# Epic E – Apex Implementation Report

**Project:** Intelligent Real-Time Predictive Maintenance & Production Downtime Management System  
**Org:** `MaintenanceOrg`  
**Status:** Partially implemented; not deployed

## Summary

Implemented one justified Apex use case: a secure, bulk sensor-reading REST ingestion boundary for future FastAPI/MQTT producers. Added a service, REST resource, and tests. No trigger, Queueable, Batch, Scheduled Apex, Platform Event, or generic CRUD/service framework was added because no additional business rule justified duplicating the active Flows, formulas, validation rules, or approval processes.

| Deliverable | Result |
|---|---|
| Apex classes | `SensorReadingIngestionRest`, `SensorReadingIngestionService`, `SensorReadingIngestionRestTest` |
| Apex triggers | None. Existing declarative automation covers current trigger requirements; no additional Apex-only trigger rule was specified. |
| Async Apex | None. Current endpoint is capped at 200 records and commits synchronously. No scheduling/volume requirement justified async infrastructure. |
| Integration | OAuth-protected Apex REST POST `/services/apexrest/v1/sensor-readings`; no public guest endpoint, credentials, or external endpoint configured. |
| Tests | 7 specified tests passed in check-only validation; see [Testing Report](EPIC_E_TESTING_REPORT.md). |
| Validation | Final check-only deployment succeeded, job `0AfjV000007LWyYSAW`. No deployment occurred. |
| Static analysis | Code Analyzer was attempted. PMD/CPD/SFGE could not start because Java 11+ is unavailable; no usable Apex static-analysis result was produced. |

## Service behavior

- Validates required Sensor Reading input, metadata picklist values, value lengths and threshold ordering.
- Resolves the actual Machine through unique `Machine_Code__c`; callers do not supply invented Salesforce IDs.
- Uses `Reading_ID__c` as an idempotency key. Existing IDs are skipped; the service never updates an existing reading.
- Rejects repeated Reading IDs in one request. An insertion race against the unique external ID returns a conflict response.
- Uses one Machine query, one existing-reading query and one all-or-none user-mode insert for up to 200 records.
- Does not set `Name` or formula field `Sensor_Status__c`; Salesforce generates/calculates them.
- Returns generic error messages and does not expose stack traces or record contents.

## Security and dependencies

The classes use `with sharing`, user-mode SOQL/DML and object/field create/read checks. See the [Integration Guide](EPIC_E_INTEGRATION_GUIDE.md) for required integration-user access. The current `Analytics Cloud Integration User` profile lacks Sensor Reading Create permission, and no manufacturing Permission Set is assigned. Apex class access is also not configured in those Permission Sets. The endpoint therefore cannot be used by that profile until an administrator grants the minimum access. No profile, Permission Set, sharing, Flow, validation rule or approval metadata was changed.

The org's eight-object ReadWrite sharing setting differs from local Private OWD metadata. This remains a security blocker documented in [Initial Inspection](EPIC_E_INITIAL_INSPECTION.md); Apex preserves the current user's sharing context and does not compensate by broadening access.

## Scope not implemented

The inspection found no concrete business rules for Technician assignment, generalized Machine management, new Maintenance Request/Work Order/Downtime triggers, scheduled reminders, ML result handling, or event-driven buffering. Existing flows, formulas, and approval processes already handle the listed Epic D behaviors. These features need separate acceptance criteria and, where needed, approved data/access changes. Epic E is **not complete** until a scope for those features is approved, the REST access is provisioned, deployment is approved, and runtime/integration evidence is collected.

## Deployment decision

The package is validated but remains local. Do not deploy until the user reviews the implementation, confirms the integration-user access model, and explicitly approves deployment. The exact scoped command is in [Deployment Guide](EPIC_E_DEPLOYMENT_GUIDE.md).

