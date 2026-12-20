# Epic E – Apex Class Reference

## `SensorReadingIngestionRest`

**Role:** OAuth-authenticated Apex REST resource.  
**Endpoint:** `POST /services/apexrest/v1/sensor-readings`  
**Security:** `global with sharing`; delegates to the service; serializes only count/status and generic errors.

`handlePost()` parses the request JSON, delegates validation and insertion, and sets the HTTP response code. Malformed JSON returns 400. Unexpected errors return a generic 500 without exception details.

## `SensorReadingIngestionService`

**Role:** Bulk-safe, reusable ingestion and validation service.  
**Security:** `public with sharing`; SOQL uses `WITH USER_MODE`, DML uses `AccessLevel.USER_MODE`, and object/field access is checked before work.

### Request DTO

`RequestBody.readings` is a list of `ReadingInput` values:

| Property | Salesforce field / purpose | Required in API |
|---|---|---|
| `readingId` | `Reading_ID__c`, unique integration key | Yes |
| `machineCode` | `Machine__c` resolved by `Machine__c.Machine_Code__c` | Yes |
| `sensorType` | `Sensor_Type__c` | No |
| `sensorValue` | `Sensor_Value__c` | Yes |
| `unit` | `Unit__c` | No |
| `minimumThreshold` | `Minimum_Threshold__c` | Yes |
| `maximumThreshold` | `Maximum_Threshold__c` | Yes |
| `readingTimestamp` | `Reading_Timestamp__c` (ISO 8601 DateTime with offset/Z) | Yes |
| `dataSource` | `Data_Source__c` | No |

### Public method

`ingest(List<ReadingInput>)` checks required data, picklist values from Schema describe, duplicate request IDs, threshold ordering, field lengths and permissions. It resolves Machine IDs in one query, checks existing Reading IDs in one query, then inserts only new records in one all-or-none user-mode DML call. Batch size is limited to 200.

### Response

`IngestResult` contains `success`, `httpStatusCode`, `errorCode`, `message`, `insertedCount`, and `skippedDuplicateCount`. Existing IDs are skipped without comparison or update. Concurrent uniqueness collisions return HTTP 409.

## `SensorReadingIngestionRestTest`

Seven `SeeAllData=false` tests cover single insert/formula behavior, 200-row bulk insert, duplicate skip/no update, invalid thresholds/picklists, unknown Machine, duplicate IDs in payload, oversized/malformed requests, and denial for a Standard User without create access. Test data uses unique test Machine/Reading codes.

## Deliberately not created

No Machine, Maintenance Alert, Maintenance Request, Technician, Work Order, Downtime, or Maintenance Plan service classes were added without business contracts. No triggers or async classes duplicate existing automation. No endpoint for ML predictions or AI-assistant actions was exposed because payload contracts, authorization scopes and side effects are unspecified.

