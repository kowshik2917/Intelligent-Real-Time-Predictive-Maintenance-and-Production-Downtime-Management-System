# F4 – Sensor Reading Integration Test Results

**Endpoint:** `POST /services/apexrest/v1/sensor-readings`  
**Final suite:** `707jV00000EsIzd`

## Tested

The 12 `SensorReadingIngestionRestTest` methods passed, including the 200-reading bulk limit, valid insertion and formula values, duplicate skip, case-variant unique-key collision, malformed/missing request, empty batch, required-value and length checks, thresholds, picklists, unknown Machine, numeric precision overflow, and denied Create access.

The case-variant unique IDs reached the service's duplicate-conflict handler and returned HTTP 409. Existing duplicate IDs are still skipped without updating existing records. A Standard User without Sensor Reading Create access was denied without inserting a record.

The service resolves `machineCode` using `Machine__c.Machine_Code__c`, applies `with sharing`, `WITH USER_MODE`, CRUD/FLS checks, and user-mode DML. It makes no outbound callouts, so `HttpCalloutMock` is not applicable.

## Limits

The tests call the REST handler through `RestContext`; they do not perform a new OAuth bearer-token exchange or external Postman request. A live API request would create persistent data, so prior owner-reported HTTP 201 and HTTP 200 checks were not repeated. FLS-denied field branches and unexpected generic exception paths remain uncovered. No production integration code or configuration changed.
