# Epic E – Integration Guide

## Sensor Reading REST contract

The implemented service is suitable as an authenticated ingestion boundary for a future FastAPI or MQTT bridge. It does not connect to those services itself and contains no credentials, broker URLs or ML endpoint URLs.

**Method:** `POST`  
**Path:** `/services/apexrest/v1/sensor-readings`  
**Authentication:** Salesforce OAuth bearer token for an approved Salesforce user. Salesforce enforces API access and Apex class access; the Apex code then enforces sharing, CRUD and FLS.

### Request body

```json
{
  "readings": [
    {
      "readingId": "EXT-SRD-10001",
      "machineCode": "MACH-001",
      "sensorType": "Temperature",
      "sensorValue": 91.5,
      "unit": "Celsius",
      "minimumThreshold": 20.0,
      "maximumThreshold": 85.0,
      "readingTimestamp": "2026-12-18T10:30:00.000Z",
      "dataSource": "API"
    }
  ]
}
```

Required properties are `readingId`, `machineCode`, `sensorValue`, `minimumThreshold`, `maximumThreshold`, and `readingTimestamp`. Optional picklists must use active values from Salesforce metadata. Each batch may contain at most 200 readings.

`machineCode` resolves to the existing Machine by `Machine_Code__c`; callers do not send Salesforce record IDs. `readingId` is the idempotency key. Existing readings with the same key are skipped and never updated. Duplicate IDs within one request are rejected. The API writes no `Name` or formula fields.

### Responses

Success returns `insertedCount` and `skippedDuplicateCount`. The service uses 201 when it inserts records and 200 when all input readings already exist. Errors use generic messages and include an `errorCode`; expected status codes include 400 invalid input, 403 insufficient access, 409 concurrent duplicate conflict, 413 batch too large, and 500 unexpected processing failure.

The insert is all-or-none. Producers should retry a 409 only after checking whether the external Reading ID has appeared. Do not blindly retry other validation failures. Send timestamps as timezone-qualified ISO 8601 DateTime values.

## Future interfaces

- MQTT brokers should publish to an approved middleware bridge; do not expose Salesforce credentials in devices.
- FastAPI/ML prediction integration needs a defined schema, authorization scope, idempotency key and error/retry policy before adding endpoints.
- This endpoint does not create Maintenance Alerts. The alert-severity mapping and alert deduplication policy for anomalous sensor readings have not been approved; existing Flow only creates Requests from already-existing High/Critical Alerts.

