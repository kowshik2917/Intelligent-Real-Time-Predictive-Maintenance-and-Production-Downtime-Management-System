# Intelligent Real-Time Predictive Maintenance & Production Downtime Management System

A Salesforce DX manufacturing maintenance project for tracking production lines, machines, sensor readings, alerts, requests, technicians, work orders, downtime and preventive maintenance plans.

**Project status:** Ongoing implementation. Source, deployment history and test evidence exist for major features, but the current Epic C/D verification and some runtime/report evidence still need reconciliation. Do not treat every local metadata file as proof that its current version is active in MaintenanceOrg.

## Project overview

The project centralizes manufacturing asset and maintenance records in Salesforce. It uses threshold formulas to flag out-of-range Sensor Readings, automation for selected alert and Work Order processes, an authenticated Apex REST ingestion endpoint, role-specific access controls, Lightning Web Components, and manufacturing reports/dashboard metadata.

The project name includes "Predictive Maintenance", but the verified implementation uses configured thresholds; no machine-learning prediction model, live IoT broker or MQTT connection is claimed here.

## Problem statement summary

Unexpected failures, unplanned downtime, delayed maintenance response, fragmented machine context and limited operational reporting make it harder for manufacturing teams to coordinate maintenance. Salesforce provides linked asset, sensor, alert, request, work and downtime records, process automation and role-based views so teams can identify conditions and track work. The system improves coordination and visibility when its records and configuration are current; it does not guarantee that failures will be predicted or prevented.

## Objectives

- Maintain production-line, machine and technician records.
- Store timestamped sensor readings and classify values against thresholds.
- Relate alerts to machines and relevant readings.
- Track maintenance requests, work orders, assignment, schedules and completion.
- Record downtime, affected units and production loss.
- Schedule recurring machine maintenance.
- Apply least-privilege permissions and record sharing.
- Automate documented request, status, validation and approval processes.
- Provide a record-backed Lightning operations console and reports.
- Test supported Apex and automation behavior with truthful evidence.

## Major features

- **Data model:** nine manufacturing custom objects and their verified lookup/master-detail relationships.
- **Sensor ingestion:** OAuth-protected POST endpoint at `/services/apexrest/v1/sensor-readings`; payload machine codes resolve to existing Machine records. Duplicate Reading IDs are not used to update existing readings.
- **Automation:** local Flow, approval and validation metadata for documented maintenance processes. See Epic D for active/deployed status and pending reminder requirements.
- **Security:** three manufacturing Permission Sets, sharing rules and technician-assignment sharing code. Current access assumptions and verification gaps are documented under Epic C.
- **Lightning UI:** predictive maintenance console, machine monitoring, maintenance alert management and work-order management LWC bundles.
- **Reporting:** seven manufacturing report definitions and a Manufacturing Operations dashboard definition. Verify their current org availability and runtime results before relying on them.

## Project epics

| Epic | Purpose | Recorded state |
|---|---|---|
| Epic A - Data Modelling and Relational Database Design | Define nine objects, fields, formulas and relationships. | Metadata, ERD and data dictionary present. |
| Epic B - Data Import and Configuration | Prepare and load valid operational data. | CSVs present; five Production Lines, Machines and Sensor Readings are recorded as imported. Other CSVs are not assumed imported. |
| Epic C - Security and Access Management | Configure CRUD/FLS, sharing and assignment-based technician access. | Permission Sets and sharing source exist; see Epic C for OWD and live assignment verification gaps. |
| Epic D - Salesforce Automation and Business Processes | Automate alerts, work-order status, validations, approvals and reminders. | Several flows/rules/processes have recorded implementation and tests; reminder recipient/runtime status needs reconciliation. |
| Epic E - Apex Development and Integration | Add the sensor REST service, sharing service and console controller. | Apex source and tests present; use deployment/test evidence because some Epic E docs contain older status statements. |
| Epic F - Apex Testing and Code Quality | Verify Apex and automation and report coverage. | Latest recorded report: 30 executions passed, 0 failed; 75% org-wide Apex coverage. Evidence and post-change verification remain limited. |
| Epic G - Lightning Web Component Development | Provide the operational console and focused maintenance views. | Four bundles and controller source present; runtime UI and app-page evidence remain pending in project docs. |
| Epic H - Reports and Dashboards | Provide operational reports and a dashboard. | Seven reports and dashboard definitions present; local validation history contains stale/contradictory states, so verify in the org. |

The state column summarizes local project documentation and recorded activity, not a fresh org-wide audit.

## Technology stack

- Salesforce Platform and Salesforce DX, source API version 68.0.
- Salesforce CLI for org authorization, source validation, tests and scoped deployments.
- Apex, SOQL, Apex REST and JSON.
- Salesforce Flows, validation rules, approval processes, Permission Sets and sharing rules.
- Lightning Web Components using JavaScript, HTML, CSS and Salesforce UI/Apex bindings.
- Salesforce reports and dashboards.
- Git and GitHub.

## Project structure

```text
PredictiveMaintenance/
|-- config/                         Salesforce project configuration
|-- data/import/                    Metadata-aligned CSV templates
|-- force-app/main/default/         Salesforce DX source metadata
|   |-- applications/               Application metadata (if present)
|   |-- classes/                    Apex classes and tests
|   |-- dashboards/                 Dashboard definitions
|   |-- flows/                      Flow definitions
|   |-- lwc/                        Lightning Web Components
|   |-- objects/                    Custom objects, fields and rules
|   |-- permissionsets/             Permission Sets
|   |-- reports/                    Report definitions
|   `-- triggers/                   Apex triggers
|-- manifest/                       Scoped deployment manifests
|-- Project_Documentation/          Epic and implementation documentation
|   |-- Epic_A_Data_Modelling/
|   |-- Epic_B_App_Data_Management/
|   |-- Epic_C_Security/
|   |-- Epic_D_Automation/
|   |-- Epic_E_Apex/
|   |-- Epic_F_Testing/
|   |-- Epic_G_LWC_UI/
|   |-- Epic_H_Reports_Dashboards/
|   `-- Problem_Statement/
|-- scripts/                        Project scripts
|-- package.json                    Local project scripts and dependencies
|-- sfdx-project.json               Salesforce DX project configuration
`-- README.md
```

Local authentication folders, browser profiles/binaries, temporary directories, logs, backups and generated results are excluded by `.gitignore`.

## Salesforce setup and deployment

1. Install Salesforce CLI and the Salesforce VS Code Extension Pack.
2. Authorize the intended development org locally. Do not commit `.sf`, `.sfdx`, credentials or tokens.
3. Confirm the org and target alias before running commands:
   `sf org display --target-org MaintenanceOrg`
4. Validate a scoped manifest and its relevant tests before deployment. For example, the sensor API package:
   `sf project deploy start --manifest manifest/epic_e_apex.xml --target-org MaintenanceOrg --dry-run --test-level RunSpecifiedTests --tests SensorReadingIngestionRestTest --wait 10`
5. Review the validation output and deploy only the approved package. For example:
   `sf project deploy start --manifest manifest/epic_e_apex.xml --target-org MaintenanceOrg --test-level RunSpecifiedTests --tests SensorReadingIngestionRestTest --wait 10`
6. Use the other manifests in `manifest/` only for their named Epic scope. Do not deploy the whole project as a shortcut. Report IDs and results from the actual CLI output.

The current project targets API version 68.0 and Salesforce login URL `https://login.salesforce.com`, as configured in `sfdx-project.json`. Users, report folders, sharing and app-page assignments may require separate Setup steps; follow the matching Epic documentation.

## Testing information

The local Epic F final report records Apex run `707jV00000EsIzd` with 30 executions passed, 0 failed and 75% org-wide Apex coverage. Earlier Epic E documentation records seven passing Sensor Reading ingestion tests. Epic G documentation records a successful check-only validation with two `PMConsoleControllerTest` methods passed. These are historical results recorded in project documentation; rerun the relevant tests to confirm the current org state. Flow, sharing, report rendering and UI screenshot evidence have separate limitations documented under their epics.

Typical focused test command:
`sf apex run test --target-org MaintenanceOrg --tests SensorReadingIngestionRestTest --result-format human --wait 10`

## Documentation

- [Problem Statement](Project_Documentation/Problem_Statement/Problem_Statement.md)
- [Epic A data model and ERD](Project_Documentation/Epic_A_Data_Modelling/10_ERD/Epic_A_Complete_ERD.md)
- [Epic A data dictionary](Project_Documentation/Epic_A_Data_Modelling/11_Data_Dictionary/Epic_A_Complete_Data_Dictionary.md)
- [Epic C security status](Project_Documentation/Epic_C_Security/Epic_C_Completion_Status.md)
- [Epic D final report](Project_Documentation/Epic_D_Automation/Epic_D_Final_Report.md)
- [Epic E implementation report](Project_Documentation/Epic_E_Apex/EPIC_E_IMPLEMENTATION_REPORT.md)
- [Epic F final report](Project_Documentation/Epic_F_Testing/EPIC_F_FINAL_REPORT.md)
- [Epic G implementation](Project_Documentation/Epic_G_LWC_UI/EPIC_G_IMPLEMENTATION.md)
- [Epic H implementation](Project_Documentation/Epic_H_Reports_Dashboards/EPIC_H_IMPLEMENTATION.md)

## Project Resources

| Resource | Link |
|---|---|
| GitHub Repository | [GitHub Repository](https://github.com/kowshik2917/Intelligent-Real-Time-Predictive-Maintenance-and-Production-Downtime-Management-System) |
| Problem Statement | [Problem Statement](Project_Documentation/Problem_Statement/Problem_Statement.md) |
| Project Implementation Documentation | [Project Implementation Documentation](https://docs.google.com/document/d/1cWQLa1sVdxy7I_zTOKY66yTUgPFR4jxY/edit?usp=drive_link&ouid=108833464814640086140&rtpof=true&sd=true) |
| Demo Video Folder | [Predictive Maintenance System - Demo Video Folder](https://drive.google.com/drive/folders/1IO6rhC83sYjH8MpVQ22CAAbzkDOSXrf1?usp=drive_link) |

The final demo video will be placed in the Drive folder when it is uploaded.

## Project status

This is an ongoing implementation. The Salesforce source and documentation cover the eight project epics, but current-org status and evidence must be checked before a demonstration or release. Open items include reconciling security/technician assignment access, confirming reminder configuration and runtime behavior, updating any stale deployment documentation, validating report/dashboard execution, and completing genuine screenshot evidence where required.

## Repository

[GitHub repository](https://github.com/kowshik2917/Intelligent-Real-Time-Predictive-Maintenance-and-Production-Downtime-Management-System)
