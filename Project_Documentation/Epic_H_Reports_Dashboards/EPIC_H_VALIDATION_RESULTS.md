# Epic H Validation Results

## Confirmed cause

Retrieved org metadata for `Work_Order__c` shows `<enableReports>false</enableReports>`. Local `Work_Order__c.object-meta.xml` has `<enableReports>true</enableReports>`. The org does not expose a usable generated `CustomEntity$Work_Order__c` report type while reporting is disabled. The direct Analytics report-type request also returned `BAD_REQUEST` saying the user could not access the object(s) underlying that report type. Both Work Order reports were consequently marked obsolete.

No custom report type was invented. The supported resolution is to enable **Allow Reports** for Work Order in Salesforce Setup (Object Manager → Work Order → Edit), after which the existing report definitions use the generated object report type.

## Validation evidence

- Local XML parse of targeted Work Order metadata: **passed**.
- Object-only check-only validation: **passed**, ID `0AfjV000007MrZVSA0`, 21/21 components.
- Full reports/dashboard check-only validation: **failed**, ID `0AfjV000007MreLSAS`, 135/138 components.
  - `Manufacturing_Reports/Technician_Workload`: `Report is Obsolete`.
  - `Manufacturing_Reports/Work_Order_Status_and_Scheduling`: `Report is Obsolete`.
  - `Manufacturing_Operations_Dashboard`: depends on the failed Work Order Status and Scheduling report.
- Five other reports and the remaining dashboard configuration passed this full check-only run.
- No deployment, org metadata update, or record update was performed.
- Runtime rendering and role-specific access are not verified.

The full package needs another check-only validation after Allow Reports has been enabled in MaintenanceOrg.
