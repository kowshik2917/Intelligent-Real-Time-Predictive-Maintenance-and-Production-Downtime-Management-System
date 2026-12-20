# Intelligent Real-Time Predictive Maintenance & Production Downtime Management System

## Problem Statement and Project Requirements

**Prepared:** 20 December 2026
**Platform:** Salesforce Developer Edition
**Project source:** Salesforce DX project, API version 68.0

## 1. Project Title

Intelligent Real-Time Predictive Maintenance & Production Downtime Management System

## 2. Project Overview

This project uses Salesforce to organize manufacturing assets and maintenance work in one operational data model. Production lines contain machines; machines are associated with timestamped sensor readings, maintenance alerts, maintenance requests, maintenance plans and work orders. Downtime records connect production impact to work being performed. Technician records hold workforce capabilities and can be associated with Salesforce users and assigned work.

The local Salesforce DX project contains nine custom objects, Apex services, record-triggered and scheduled Flow metadata, validation rules, approval-process metadata, Permission Sets, sharing components, four Lightning Web Components, seven report definitions and a manufacturing dashboard definition. The dashboard console presents record-backed machine, alert, request, work-order and downtime information. A Salesforce Apex REST endpoint accepts sensor-reading payloads and resolves machines by their unique Machine Code.

The project name includes ÃƒÂ¢Ã¢â€šÂ¬Ã…â€œPredictive Maintenance,ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â but the verified sensor-status calculation is threshold based. The reviewed source does not establish a machine-learning model, predictive scoring service or a live IoT device connection. Sensor readings can be supplied through the REST endpoint or entered through Salesforce, and abnormal readings are identified by comparing values with configured thresholds.

## 3. Problem Statement

Manufacturing teams can lose production time when machine conditions are recorded in separate tools, failures are recognized late, or maintenance work is not coordinated with the machine and production line it affects. Without a reliable record of sensor readings, alert severity, requests, assignments and downtime, managers may lack a shared view of what needs attention and technicians may not have a clear work queue.

The project addresses these operational problems:

- Unexpected failures can interrupt production before a maintenance response is organized.
- Unplanned downtime and affected production are difficult to connect to the maintenance activity that addresses them.
- Teams may not have a centralized view of machine status, operating hours, recent sensor readings and planned maintenance dates.
- Alerts and requests can be difficult to relate to the affected machine and to track through resolution.
- Work orders need clear ownership, schedules, status transitions and completion information.
- Maintenance and production managers need role-appropriate access to operational records.
- Operational reporting can be fragmented when data definitions and relationships are not consistent.

The Salesforce solution provides linked records for assets, readings, alerts and work; threshold formulas to identify abnormal readings; automation and validation for selected maintenance processes; an authenticated REST ingestion boundary; access controls; a Lightning operations console; and reports and dashboards. These capabilities improve coordination and visibility. They do not guarantee that a failure will be predicted or prevented, and they depend on accurate and timely data.

## 4. Objectives

The project objectives are to:

1. Maintain a centralized inventory of production lines and machines.
2. Store time-stamped sensor readings with machine references, units and configurable thresholds.
3. Classify sensor readings as Normal or Abnormal using the configured threshold formula.
4. Record maintenance alerts and relate them to their machines and, where applicable, sensor readings.
5. Track maintenance requests and their type, priority, status, cost estimate and resolution.
6. Represent each maintenance activity as a Work Order linked to a request and machine, with optional technician assignment.
7. Record planned and unplanned downtime, duration, affected units and production loss.
8. Define recurring maintenance plans and upcoming dates for machines.
9. Apply role-based object, field and record access for maintenance and production users.
10. Automate supported record creation, status updates, validations and approval decisions.
11. Provide a Lightning Web Component console and Salesforce reports and dashboards based on actual records.
12. Test Apex, flows and validation behavior and record the limits of the available evidence.

## 5. Project Scope

### Implemented in the project source or recorded as implemented

- Salesforce DX source metadata for Production Line, Machine, Sensor Reading, Maintenance Alert, Maintenance Request, Technician, Work Order, Downtime Record and Maintenance Plan.
- Data-import CSV templates under data/import. Project history records successful imports of five Production Lines, five Machines, five Sensor Readings and five Maintenance Alerts. The remaining CSV files are templates unless a later import is separately verified.
- An OAuth-protected Apex REST POST endpoint at /services/apexrest/v1/sensor-readings. Its service validates the payload, resolves Machine Code, checks duplicate Reading IDs and uses user-mode access. Project history records seven passing ingestion tests and successful/duplicate API behavior; see the Epic E documentation for the evidence and its limits.
- Apex sharing support for technician assignment and Permission Sets for maintenance managers, technicians and production managers. The security documentation records additional OWD and live assignment-access verification limitations; see Epic C before relying on a complete access guarantee.
- Flow and validation metadata for selected alert, work-order, planned-shutdown and maintenance processes. Epic D documentation distinguishes active org versions, local-only source and tests that remain pending.
- Four LWC bundles: predictiveMaintenanceConsole, machineMonitoring, maintenanceAlertManagement and workOrderManagement. A controller supplies record-backed views and aggregate metrics using sharing-aware, user-mode queries.
- Seven manufacturing report definitions and a Manufacturing Operations dashboard definition. Runtime report rendering and role-specific dashboard access should be treated according to the latest Epic H verification, not inferred solely from local XML.

### Planned, limited or requiring verification

- A live machine-learning prediction service and an end-to-end external IoT platform integration are not established by the inspected source.
- The preventive-maintenance reminder Flow has local implementation documentation with recipient and deployment/runtime checks still identified as blockers or pending in the Epic D materials.
- Some app-page activation, authenticated UI walkthroughs, user-specific access checks and screenshot evidence require Salesforce Setup or a logged-in user session.
- Local status documents contain historical or conflicting deployment statements for some Epic E/H components. This statement summarizes source and recorded history; it is not a fresh org-wide deployment audit.

### Users

- **Manufacturing Operations:** maintains production-line and machine context and reviews operations.
- **Maintenance Manager:** reviews alerts and requests, coordinates maintenance work, technicians and approvals.
- **Maintenance Technician:** reviews assigned work and records maintenance progress and completion details within granted access.
- **Production Manager:** monitors production assets, downtime and operational reporting without unnecessary technician-administration access.

### Major capabilities and integrations

Salesforce records, formulas, Flows, validation rules, approvals, Permission Sets, Apex sharing, Apex REST, LWCs, reports and dashboards form the core implementation. The REST endpoint is an integration boundary; a connected device broker, MQTT service, FastAPI service or external system is not claimed as deployed unless separately documented and verified.

## 6. Epics

Status labels below summarize the local documentation and recorded project history. They are not a substitute for current live-org verification. Acceptance criteria describe the intended behavior; they do not assert that every criterion has passed a test.

### Epic A ÃƒÂ¢Ã¢â€šÂ¬Ã¢â‚¬Â Data Modelling and Relational Database Design

**Purpose:** Define the nine manufacturing objects, their fields, formulas, lookup and master-detail relationships, validation rules and identifiers. Work Order to Maintenance Request is Master-Detail; Work Order also has a required Machine lookup and optional Technician lookup.

**Recorded status:** Object and field source plus ERD and data dictionary are present. Relationship semantics and cascade deletion are documented.

### Epic B ÃƒÂ¢Ã¢â€šÂ¬Ã¢â‚¬Â Data Import and Configuration

**Purpose:** Prepare and load valid manufacturing records using metadata-derived CSV headers, picklist values and actual Salesforce lookup IDs.

**Recorded status:** CSV files exist. Five Production Lines, five Machines, five Sensor Readings and five Maintenance Alerts are recorded as successfully imported; later data sets should not be described as imported without separate evidence.

### Epic C ÃƒÂ¢Ã¢â€šÂ¬Ã¢â‚¬Â Security and Access Management

**Purpose:** Use least-privilege Permission Sets, private record sharing, hierarchy access and technician-assignment sharing for the three manufacturing roles.

**Recorded status:** Permission Set and sharing source and prior org verification are documented. Epic C records unresolved or later-investigated OWD and Technician-to-User mapping/access questions. Review its latest audit before declaring the record-access model complete.

### Epic D ÃƒÂ¢Ã¢â€šÂ¬Ã¢â‚¬Â Salesforce Automation and Business Processes

**Purpose:** Automate qualifying alert-to-request creation, machine status changes from Work Order activity, work-order completion requirements, date/status validation and approvals. Preventive reminders are also in scope.

**Recorded status:** Several Flows, validation rules and approvals have implementation and test evidence. The reminder Flow and recipient/deduplication checks are documented separately; deployment and runtime status must be confirmed from current evidence.

### Epic E ÃƒÂ¢Ã¢â€šÂ¬Ã¢â‚¬Â Apex Development and Integration

**Purpose:** Add Apex where a reusable service or REST boundary is justified, while avoiding duplication of declarative automation.

**Recorded status:** Sensor Reading REST and service classes and tests are present; Technician assignment sharing and a read-only console controller are also in the project. Epic E documents include validation and deployment history, but one report has older statements that conflict with later recorded deployments. Use the deployment/test artifacts for the claim being made.

### Epic F ÃƒÂ¢Ã¢â€šÂ¬Ã¢â‚¬Â Apex Testing and Code Quality

**Purpose:** Test Apex and supported automation behavior, track code coverage and retain truthful evidence of untested paths.

**Recorded status:** The final report records a 30-execution passing Apex run and 75% org-wide coverage. It also records outstanding screenshot, post-change verification and other evidence limitations.

### Epic G ÃƒÂ¢Ã¢â€šÂ¬Ã¢â‚¬Â Lightning Web Component Development

**Purpose:** Present machine monitoring, alerts, work orders and operational summaries through reusable, responsive Lightning components.

**Recorded status:** Component source and controller are present, with a Salesforce check-only validation recorded. Runtime UI verification, app-page activation and screenshot evidence remain subject to the Epic G report and current org state.

### Epic H ÃƒÂ¢Ã¢â€šÂ¬Ã¢â‚¬Â Reports and Dashboards

**Purpose:** Report on machine status, alert severity/status, request aging, work-order status/scheduling, downtime, preventive plans and technician workload.

**Recorded status:** Seven report definitions and a manufacturing dashboard definition exist locally. Earlier validation notes include a Work Order report-type blocker; later project activity records a report/dashboard deployment. Confirm the current org and runtime behavior before presenting reports as verified live.

## 7. User Stories and Acceptance Criteria

The criteria in this section are business acceptance targets. A story marked ÃƒÂ¢Ã¢â€šÂ¬Ã…â€œimplementedÃƒÂ¢Ã¢â€šÂ¬Ã‚Â has corresponding source or recorded implementation; unverified runtime behavior is called out in the epic documentation.

### Epic A ÃƒÂ¢Ã¢â€šÂ¬Ã¢â‚¬Â Data Modelling

**A1. Machine and production-line inventory**
As a Manufacturing Operations user, I want each machine linked to its production line and identified by a unique machine code, so that asset records can be found and grouped consistently.

Acceptance criteria:
- A Machine stores its name, unique Machine Code, type and status.
- Its Production Line lookup can reference an existing Production Line, and no Machine-to-line relationship is fabricated during import.

**A2. Traceable maintenance work**
As a Maintenance Manager, I want requests, work orders and downtime tied to their real machine and parent records, so that maintenance history can be followed.

Acceptance criteria:
- A Maintenance Request requires a Machine.
- A Work Order requires a Maintenance Request and Machine; it may be unassigned to a Technician initially.
- A Downtime Record requires a Work Order, and its duration is calculated from its start/end values.

### Epic B ÃƒÂ¢Ã¢â€šÂ¬Ã¢â‚¬Â Data Import

**B1. Controlled operational imports**
As a data steward, I want CSV headers and picklist values to match Salesforce metadata, so that imports do not create invalid records.

Acceptance criteria:
- Each import file uses the exact object field API names and valid picklist values.
- Required fields and unique external identifiers are populated, and generated/formula fields are omitted.

**B2. Existing-record relationship mapping**
As a data steward, I want lookup columns to use IDs or supported external-key mappings for existing Salesforce parents, so that imported records link to the intended line, machine, request or work order.

Acceptance criteria:
- Lookup targets are confirmed from metadata.
- Parent IDs are obtained from Salesforce; no IDs are invented.

### Epic C ÃƒÂ¢Ã¢â€šÂ¬Ã¢â‚¬Â Security

**C1. Manager operational access**
As a Maintenance Manager, I want access to maintenance records needed to coordinate work, so that high-priority issues can be handled across the operation.

Acceptance criteria:
- Object CRUD and FLS are granted by the Maintenance Manager Permission Set only to the intended fields and objects.
- Record sharing and OWD provide the required row access without View All or Modify All.

**C2. Technician assignment access**
As a Maintenance Technician, I want to access work assigned to my Technician record, so that I can update my work without seeing another technicianÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢s unrelated work.

Acceptance criteria:
- The Technician record is mapped to the actual Salesforce User.
- Assignment sharing grants access to the linked request/work and revokes stale access after reassignment.

**C3. Production visibility**
As a Production Manager, I want visibility into production assets, downtime and reports, so that I can assess operational impact without unnecessary technician-administration access.

Acceptance criteria:
- Production permissions provide the agreed CRUD/FLS and row access.
- Technician administration is not exposed unless a specifically approved requirement needs it.

### Epic D ÃƒÂ¢Ã¢â€šÂ¬Ã¢â‚¬Â Automation

**D1. Alert follow-up**
As a Maintenance Manager, I want a newly created High or Critical alert to create one related Maintenance Request, so that significant conditions enter the maintenance workflow.

Acceptance criteria:
- High and Critical alerts create a request linked to the same Machine and Alert.
- Non-qualifying alerts do not create a request, and repeated processing does not create a duplicate.

**D2. Work-order execution and machine state**
As a Maintenance Technician, I want machine state to reflect active maintenance and work-order completion to require completion information, so that production users see a useful operational status.

Acceptance criteria:
- Starting maintenance sets the Machine to Under Maintenance.
- The Machine returns to Operational only when no other active Work Orders remain and its current state permits restoration.
- Completion without required notes and invalid date/status transitions are blocked with an explanatory message.

**D3. Approvals and preventive reminders**
As a Maintenance Manager, I want qualifying costs or planned shutdowns reviewed and upcoming maintenance surfaced, so that high-impact work is visible before execution.

Acceptance criteria:
- Approval criteria, approver, final actions and notifications match the configured process.
- A reminder is sent only for an eligible due plan and only once per plan/due date.
- Any missing recipient or deduplication configuration is resolved before the reminder is treated as operational.

### Epic E ÃƒÂ¢Ã¢â€šÂ¬Ã¢â‚¬Â Apex and Integration

**E1. Sensor Reading API**
As an authorized integration client, I want to submit a batch of sensor readings using machine codes, so that readings can be stored without embedding Salesforce record IDs in the payload.

Acceptance criteria:
- The authenticated endpoint validates required fields, dates, thresholds and picklist values.
- Machine Code resolves to an existing Machine; duplicate Reading IDs are handled without overwriting the existing record.
- Salesforce calculates the formula status and returns an appropriate response for accepted or invalid input.

**E2. Secure maintenance console data**
As a console user, I want the UI to load real records within my Salesforce access, so that operational summaries do not expose records I cannot access.

Acceptance criteria:
- Queries respect sharing and user-mode CRUD/FLS.
- Empty, loading and error states are visible, and no sample KPI values are substituted for missing data.

### Epic F ÃƒÂ¢Ã¢â€šÂ¬Ã¢â‚¬Â Testing and Code Quality

**F1. Regression coverage**
As a project maintainer, I want meaningful positive, negative and bulk tests for project Apex, so that changes can be reviewed with evidence.

Acceptance criteria:
- Relevant test methods use isolated data and assert both successful and rejected behavior.
- Test counts, failures and coverage are taken from an actual Salesforce result and reported with its run identifier where available.

**F2. Validation and automation evidence**
As a project reviewer, I want validation rules and Flow outcomes documented, so that implementation claims can be distinguished from untested paths.

Acceptance criteria:
- A valid example succeeds and an invalid example is rejected for each tested rule.
- Screenshots and runtime results are genuine; unexecuted cases are marked pending.

### Epic G ÃƒÂ¢Ã¢â€šÂ¬Ã¢â‚¬Â Lightning UI

**G1. Operational overview**
As a Maintenance Manager, I want a dashboard of machines, alerts, requests, work orders and downtime, so that I can identify current workload and operational conditions.

Acceptance criteria:
- Counts and lists come from Salesforce records and respect the viewerÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢s access.
- The console provides loading, empty and error states and can refresh the data.

**G2. Record work views**
As a Maintenance Technician, I want machine, alert and work-order information in focused console tabs, so that I can understand an assigned task and record its progress.

Acceptance criteria:
- Machine, alert and work-order components display only fields present in the project metadata.
- Links and status indicators use existing Salesforce records and values.

### Epic H ÃƒÂ¢Ã¢â€šÂ¬Ã¢â‚¬Â Reports and Dashboards

**H1. Maintenance reporting**
As a Maintenance Manager, I want reports on alert status, request aging, work scheduling, downtime and plans due, so that I can identify unresolved work and production impact.

Acceptance criteria:
- Each report uses an available Salesforce report type and fields that exist in its layout.
- Groupings, filters and formulas preserve the reportÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢s stated purpose.

**H2. Shared operational dashboard**
As a Production Manager, I want a dashboard that summarizes manufacturing data, so that I can review production and maintenance conditions in one place.

Acceptance criteria:
- Dashboard components reference the intended manufacturing reports.
- The running-user model and folder access are verified, and values reflect actual report results.

## 8. Expected Outcomes

When the relevant processes are configured, supplied with accurate records and verified in the org, the system is expected to:

- Give operations teams a common view of machines and production lines.
- Make out-of-range sensor readings visible as abnormal conditions.
- Help maintenance teams connect alerts to requests and requests to work orders.
- Make technician workload, work status and completion details easier to coordinate.
- Connect downtime intervals and production impact to maintenance work.
- Surface scheduled maintenance and overdue plans in operational reports.
- Improve manager visibility through record-backed dashboards.
- Support more consistent access control and auditable testing.

These are intended operational improvements, not measured savings or guarantees of prevented failures. No quantified downtime reduction or financial benefit is claimed.

## 9. Technology Stack

The source project verifies the following technologies:

- **Salesforce Platform and Salesforce DX:** custom object/field metadata, Salesforce CLI and source API version 68.0.
- **Apex and SOQL:** REST resource, validation/ingestion service, sharing service, and read-only console controller.
- **Salesforce Flows:** record-triggered and scheduled Flow metadata for documented business automation.
- **Salesforce declarative configuration:** validation rules, approval processes, Permission Sets, sharing rules and custom report/dashboard metadata.
- **Lightning Web Components:** JavaScript, HTML and CSS components for the predictive-maintenance console, machine monitoring, alert management and work-order management.
- **Apex REST and JSON:** authenticated POST ingestion endpoint for Sensor Reading requests.
- **Git and GitHub:** project source control and repository target.

No machine-learning framework, predictive model, IoT broker, MQTT service or external analytics dependency is verified as part of the deployed implementation.

## Project Evidence and Status Note

This document is based on local Salesforce source, project documentation and the recorded project history available on 20 December 2026. It does not query MaintenanceOrg during authoring. Some Epic E and Epic H files retain older deployment statements that conflict with later recorded activity, while Epic C and D documents identify access and reminder verification gaps. Before using this document as a live-system acceptance record, reconcile those reports with current Salesforce metadata and runtime evidence.