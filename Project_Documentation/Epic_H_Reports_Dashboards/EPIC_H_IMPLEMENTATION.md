# Epic H – Reports and Dashboards Implementation

## Work Order report-type blocker: diagnosis and supported resolution

The Salesforce CLI retrieved `Work_Order__c` from `MaintenanceOrg`; its object metadata has `<enableReports>false</enableReports>`. The local object metadata already sets this value to `true`. Because reporting is disabled on the org object, Salesforce has not made the generated `CustomEntity$Work_Order__c` report type available. The Analytics report-type endpoint rejects access to that report type, and check-only validation reports `Report is Obsolete` for both Work Order reports.

`CustomEntity$Work_Order__c` is the supported generated report type for this object. No replacement custom report type, fields, or relationships are needed. The two reports continue using verified existing fields and relationships:

- Work Order Status and Scheduling: Work Order status and scheduled/actual date fields, plus the existing Machine and Technician lookups.
- Technician Workload: existing optional `Technician__c` lookup grouped against Work Order status.

The object metadata’s Master-Detail to `Maintenance_Request__c`, Machine lookup, and Technician lookup are unchanged. Both reports and the dashboard component references are preserved.

## Apply the setting

In Salesforce Setup, open **Object Manager → Work Order → Edit**, select **Allow Reports**, and save. This turns on the existing object capability and allows Salesforce to expose its generated Work Order report type. The local `Work_Order__c.object-meta.xml` already has `enableReports=true`.

After that org setting is applied, run:

```sh
sf project deploy start --manifest manifest/epic_h_reports_dashboards.xml --target-org MaintenanceOrg --dry-run --wait 10
```

If check-only succeeds, deploy manually with:

```sh
sf project deploy start --manifest manifest/epic_h_reports_dashboards.xml --target-org MaintenanceOrg --wait 10
```

No deployment was performed in this task.

## Other Epic H components

The seven reports cover machine status; alert severity/status; request status and age; Work Order status/scheduling; downtime duration/production loss; active preventive plans by due date; and technician workload. Request age is a report-level formula based on the existing `Request_Date__c`; no Salesforce field was added.

The dashboard uses `LoggedInUser`, so viewers see data under their own record access. Manufacturing report and dashboard folders are shared View-only with the Maintenance Manager, Maintenance Technician, and Production Manager roles. Existing Enablement dashboards and unrelated reports are untouched.

## Validation and testing

- XML parsing: passed for the targeted Work Order object, both reports, dashboard, and manifests.
- Work Order object-only check-only validation: passed, job `0AfjV000007MrZVSA0` (21/21 components). Salesforce CLI listed the Work Order object and its existing child metadata; `Maintenance_Request__c` was marked Changed even though the relationship API name, type, target, label, relationship label/name, and description match local source. Review that metadata diff before any deployment.
- Full Epic H report/dashboard check-only validation: failed, job `0AfjV000007MreLSAS` (135/138). Both Work Order reports are obsolete while org `enableReports=false`; the dashboard reports a missing Work Order report dependency. These are the remaining org-side dependency, not a missing field or relationship.
- Runtime report execution, dashboard rendering, and user-role access checks remain pending. No test results are claimed.

## Evidence checklist (after enablement and deployment)

- [ ] Successful run of each of the seven reports.
- [ ] Request age formula result in the request report.
- [ ] Downtime duration and production loss summaries.
- [ ] Dashboard with all seven report components showing actual data.
- [ ] Logged-in-user dashboard access behavior.
- [ ] View-only report/dashboard folder access for each manufacturing role.
- [ ] Role-specific data access verified using manager, technician, and production-manager users.
