# Epic G – Lightning UI Implementation

**Project:** Intelligent Real-Time Predictive Maintenance & Production Downtime Management System  
**Org target:** `MaintenanceOrg` (validation only; no deployment performed)

## Components

- `predictiveMaintenanceConsole`: Lightning App Builder–ready console with Overview, Machines, Alerts, and Work Orders tabs. Exposed for App and Home pages, with Large and Small form factors.
- `predictiveMaintenanceDashboard`: live totals for machines, operational machines, machines under maintenance, active alerts, open requests, open work orders, ongoing downtime records, total downtime hours, and recent Work Order activity.
- `machineMonitoring`: Machine identity/type/status, Production Line, operating hours, most recent Sensor Reading, last maintenance date, and earliest due date from an Active Maintenance Plan.
- `maintenanceAlertManagement`: alert identifier/type/severity/status, description, detected time, Machine, and linked Maintenance Request when visible to the user.
- `workOrderManagement`: Work Order identity/type/status/priority, Machine, assigned Technician, scheduled/actual dates, work performed, and completion notes.
- `PredictiveMaintenanceConsoleController`: read-only Apex query service required for grouped/count/aggregate KPI queries and related record views. It uses `with sharing`, object read checks, and `WITH USER_MODE` queries. Errors are returned as safe, user-facing messages.

All displayed values come from Salesforce records and metadata-backed fields. KPI meanings use existing picklists: Operational is the running count; alerts exclude Resolved/Closed; requests exclude Rejected/Completed/Cancelled; work orders exclude Completed/Cancelled. Downtime hours sum the existing `Downtime_Duration_Hours__c` formula field. The Machine table reads latest readings by `Reading_Timestamp__c` and plan dates from Active plans.

## Safety and scope

- No existing Apex, Flow, validation rule, Permission Set, object, or org configuration was changed.
- Apex queries enforce record sharing and CRUD/FLS through user-mode queries; the controller does not perform DML.
- The tables are read-only and link to standard record pages. Users still need the relevant object, field, and record access to see data.
- Queries cap lists at 200 Machines, Alerts, and Work Orders. The overview activity feed shows six recent Work Orders.
- A missing permission for a required field/object produces an error state for that section rather than returning data outside the user's permissions.
- Downtime totals are subject to the viewer's sharing access and currency/time values already stored in the org.

## Validation status

- `npm run lint` could not run because project dependencies are not installed (`eslint` executable unavailable).
- Salesforce check-only validation succeeded: job `0AfjV000007LzMESA0`; all 7 metadata components validated and `PMConsoleControllerTest` passed 2/2 methods.
- `npm run lint` could not run because project dependencies are not installed (`eslint` executable unavailable). Salesforce validation compiled the Apex and Lightning component bundles.
- No Salesforce deployment or runtime UI verification has been performed.

## Lightning App Builder setup

The local project contains no `Predictive_Maintenance_Management` Application metadata and no existing FlexiPage metadata. The implementation therefore does not overwrite or reconfigure an app/page. After deploying the manifest:

1. Open **Setup → Lightning App Builder → New → App Page**.
2. Create a page named **Predictive Maintenance Console** and drag **Predictive Maintenance Console** onto the main region.
3. Save and activate the page for the existing **Predictive Maintenance Management** app. Add the page to that app's navigation if Salesforce prompts for it.
4. Verify with users assigned the three manufacturing Permission Sets; confirm any missing CRUD/FLS is intentionally reflected as a section error.

## Deployment command (manual)

After reviewing the files and successful validation, deploy only the Epic G manifest:

```powershell
sf project deploy start --manifest manifest/epic_g_lwc.xml --target-org MaintenanceOrg --test-level RunSpecifiedTests --tests PredictiveMaintenanceConsoleControllerTest --wait 10
```

## Screenshot evidence checklist

- Console Overview showing real KPI values and recent activity.
- Machine Monitoring showing Production Line, latest reading, and maintenance information.
- Alert list with related Machine and Request links.
- Work Order list with schedule and completion columns.
- Responsive layout at narrow and wide widths.
- App Builder activation/assignment to the existing app.
- Permission-based error or empty state where relevant; redact sensitive record data.
