# Screenshot shot list — Implementation Documentation

Report: `Intelligent_Predictive_Maintenance_Implementation_Documentation.docx` (in this folder). Org: MaintenanceOrg (https://orgfarm-1c76cf245c-dev-ed.develop.my.salesforce.com).
The report has 64 screenshot placeholders plus 1 screenshot already embedded (Figure A-1).
To finish the report: log in to the org, capture each screenshot below, then in the document click the grey placeholder box for that figure, delete it, and insert the screenshot (Insert > Pictures) under the caption. Google Docs: upload the .docx to Drive and open with Google Docs (it converts in place), or paste the screenshots there.

| # | Figure | Caption | Where to capture |
|---|---|---|---|
| 1 | 1-1 | Schema Builder diagram showing the nine custom objects and their lookup and master-detail relationships. | Setup > Schema Builder; add the nine custom objects and use Auto-Layout. |
| 2 | 1-2 | Company Information page showing the Salesforce Platform user licences used by the three test users. | Setup > Company Settings > Company Information (Licence Usage section). |
| 3 | A-2 | Object Manager list showing the nine custom objects of the project. | Setup > Object Manager; filter the object list by “__c” or capture Object Manager home. |
| 4 | A-3 | Fields & Relationships list for Sensor Reading (Sensor_Reading__c) showing field labels, API names and data types. | Setup > Object Manager > Sensor Reading > Fields & Relationships. |
| 5 | A-4 | Picklist values for Work Order Status (Status__c). | Setup > Object Manager > Work Order > Fields & Relationships > Status > Edit. |
| 6 | A-5 | Formula field definition for Downtime_Duration_Hours__c showing the formula and return type. | Setup > Object Manager > Downtime Record > Fields & Relationships > Downtime Duration Hours. |
| 7 | B-1 | App Launcher or App Manager showing the Predictive Maintenance Management Lightning app. | Setup > App Manager > Predictive Maintenance Management (or open the app from App Launcher). |
| 8 | B-2 | The Predictive Maintenance Management app navigation bar with the object tabs and console. | Open the Predictive Maintenance Management app. |
| 9 | B-3 | Page layout of Machine (Machine__c) in the Page Layout editor. | Setup > Object Manager > Machine > Page Layouts > Machine Layout. |
| 10 | B-4 | Work Order record page showing fields and related lists. | Open any Work_Order__c record > click a record row. |
| 11 | B-5 | Data Import Wizard with the CSV field mapping for one object (for example Downtime Record). | Setup > Data Import Wizard > Launch Wizard > capture the field mapping step. |
| 12 | B-6 | Import result showing rows processed with zero failures. | Same wizard, final Confirm and Import results page. |
| 13 | B-7 | Machine list view showing the five loaded machine records. | Open the Machines tab > All list view. |
| 14 | C-1 | Sharing Settings page showing Organisation-Wide Defaults for the custom objects. | Setup > Security > Sharing Settings > Organisation-Wide Defaults. |
| 15 | C-2 | Role hierarchy page showing Manufacturing Operations, Maintenance Manager, Production Manager and Maintenance Technician. | Setup > Users > Roles. |
| 16 | C-3 | Users list showing the three active test users with their roles and profiles. | Setup > Users > Users (filter by predictivemaintenance). |
| 17 | C-4 | Permission Sets list showing the four project Permission Sets. | Setup > Users > Permission Sets. |
| 18 | C-5 | Object permissions for Maintenance_Technician_Access. | Setup > Users > Permission Sets > Maintenance_Technician_Access > Object Settings. |
| 19 | C-6 | Field-level security (field permissions) for one Permission Set, for example Maintenance_Manager_Access. | Permission Set > Field Permissions (or Object Settings). |
| 20 | C-7 | Sharing rules list for Production Line (or one of the other objects) showing the criteria-based rules. | Setup > Security > Sharing Settings > scroll to the object's Sharing Rules. |
| 21 | C-8 | Technician record TECH-00001 showing the Salesforce_User__c lookup set to the Maintenance Technician user. | Open the Technician TECH-00001 record. |
| 22 | C-9 | Technician_Assignment__c share rows created for the Maintenance Technician user. | Developer Console SOQL: SELECT Id, Name, Technician__c, User__c FROM Technician_Assignment__c (or the related list on Technician). |
| 23 | C-10 | Salesforce opened as the Maintenance Technician user showing only the assigned records (Packaging Line 1, MACH-002, its alert, request MR-00001 and work order WO-00001). | Log in as predictivemaintenance.technician@gmail.com and open the Predictive Maintenance Console. |
| 24 | D-1 | Validation rules list for Work Order showing the active rules. | Setup > Object Manager > Work Order > Validation Rules. |
| 25 | D-2 | Detail page and formula of one validation rule (for example Prevent_Invalid_WO_Status_Transition). | Validation Rules > click the rule name > Edit. |
| 26 | D-3 | Validation error message shown on a Work Order record when a rule blocks the save. | Open a Work Order, change Status to a disallowed value (for example Completed to In Progress) and click Save. |
| 27 | D-4 | Flows list (Setup) showing the six active project Flows. | Setup > Process Automation > Flows. |
| 28 | D-5 | Maintenance_Alert_Create_Request Flow canvas. | Flows > Maintenance_Alert_Create_Request > open the active version. |
| 29 | D-6 | Work_Order_Require_Completion_Notes Flow canvas. | Flows > Work_Order_Require_Completion_Notes. |
| 30 | D-7 | Work_Order_Update_Machine_Status Flow canvas. | Flows > Work_Order_Update_Machine_Status. |
| 31 | D-8 | Preventive_Maintenance_7_Day_Reminder Flow canvas showing the Start element with schedule and the email action. | Flows > Preventive_Maintenance_7_Day_Reminder. |
| 32 | D-9 | Maintenance_Alert_Critical_Manager_Notification Flow canvas. | Flows > Maintenance_Alert_Critical_Manager_Notification. |
| 33 | D-10 | Downtime_Record_Auto_Submit_Planned_Shutdown Flow canvas. | Flows > Downtime_Record_Auto_Submit_Planned_Shutdown. |
| 34 | D-11 | Approval Processes list showing the three project approval processes. | Setup > Process Automation > Approval Processes. |
| 35 | D-12 | Planned Shutdown approval process detail showing the entry criteria, approver step and final actions. | Setup > Approval Processes > Downtime Record > Planned_Shutdown_Approval. |
| 36 | D-13 | A Downtime Record with Downtime Type Planned showing Pending Approval via its approval history related list. | Open a planned Downtime_Record__c record created by the Flow. |
| 37 | D-14 | A Maintenance Request showing Approved or Rejected after an approval decision. | Open a Maintenance_Request__c record > Related > Approval History. |
| 38 | E-1 | Apex Classes list in Setup showing the production and test classes of the project. | Setup > Custom Code > Apex Classes. |
| 39 | E-2 | A successful POST /services/apexrest/v1/sensor-readings response showing insertedCount and skippedDuplicateCount. | Workbench REST Explorer or Postman/curl against the org instance URL with the endpoint path. |
| 40 | E-3 | An error response (HTTP 400) for an invalid sensor reading payload. | Same tool, send a payload with a missing machine or an out-of-range threshold. |
| 41 | E-4 | Apex Triggers list in Setup showing the seven project triggers. | Setup > Custom Code > Apex Triggers. |
| 42 | E-5 | Console controller SOQL with WITH USER_MODE shown in the Developer Console (or the controller code in the Developer Console). | Developer Console > Open Resource > PredictiveMaintenanceConsoleController > the query methods. |
| 43 | E-6 | Governor limit usage from a debug log for a bulk trigger or REST ingestion (squares and executed statements). | Developer Console > Logs > open the log of an ingestion or sharing test. |
| 44 | E-7 | UML class diagram showing the four production classes and their test classes and relationships. | Create a UML diagram from the class table in E.1 (for example draw.io or Lucidchart) and insert the exported image. |
| 45 | F-1 | Apex Test Execution page showing the passing test run (39 of 39). | Setup > Custom Code > Apex Test Execution > View Test Runs, or the CLI output of sf apex run test. |
| 46 | F-2 | Code coverage grid showing coverage for the project classes. | Setup > Custom Code > Apex Test Execution > Apex Classes (code coverage column) or Developer Console > Tests. |
| 47 | F-3 | Debug log of a Flow or Apex execution showing the log entries reviewed during debugging. | Developer Console > Logs. |
| 48 | F-4 | Describe result / Object Manager field view showing Technician__c.Salesforce_User__c after the recovery. | Setup > Object Manager > Technician > Fields & Relationships (Salesforce User lookup present). |
| 49 | G-1 | Predictive Maintenance Console home on the Predictive Maintenance Management app. | Open the app as the Maintenance Manager and open the console tab. |
| 50 | G-2 | Console KPI tiles and sections populated with the org data. | Same page, scrolled to the KPI section. |
| 51 | G-3 | Machine Monitoring component showing machine cards. | Open the Machine Monitoring page/tab. |
| 52 | G-4 | Alert Management component showing alerts with severity and status. | Open the Alert Management page/tab. |
| 53 | G-5 | Work Order Management component showing work orders with technician and status. | Open the Work Order Management page/tab. |
| 54 | G-6 | Predictive Maintenance Dashboard component with KPI summary. | Open the dashboard component page/tab. |
| 55 | G-7 | Loading, empty and error states of the console (one screenshot per state or a combined image). | Throttle the network to see loading; open a user with no access for the empty/error state. |
| 56 | H-1 | Reports list showing the Manufacturing Reports folder with the seven project reports. | Reports tab > Manufacturing Reports folder. |
| 57 | H-2 | Report: Machine Status. | Reports tab > Manufacturing Reports > Machine Status > Run. |
| 58 | H-3 | Report: Maintenance Alert Severity and Status. | Reports tab > Manufacturing Reports > Maintenance Alert Severity and Status > Run. |
| 59 | H-4 | Report: Maintenance Request Status and Aging. | Reports tab > Manufacturing Reports > Maintenance Request Status and Aging > Run. |
| 60 | H-5 | Report: Work Order Status and Scheduling. | Reports tab > Manufacturing Reports > Work Order Status and Scheduling > Run. |
| 61 | H-6 | Report: Downtime Duration and Production Loss. | Reports tab > Manufacturing Reports > Downtime Duration and Production Loss > Run. |
| 62 | H-7 | Report: Preventive Maintenance Plans Due. | Reports tab > Manufacturing Reports > Preventive Maintenance Plans Due > Run. |
| 63 | H-8 | Report: Technician Workload. | Reports tab > Manufacturing Reports > Technician Workload > Run. |
| 64 | H-9 | Manufacturing Operations Dashboard showing all seven table components. | Dashboards tab > Manufacturing Dashboards > Manufacturing Operations Dashboard. |

Notes:
- Figure A-1 is already embedded (Production Line object details).
- Placeholders are numbered in document order; keep the figure numbers when you replace the boxes.
