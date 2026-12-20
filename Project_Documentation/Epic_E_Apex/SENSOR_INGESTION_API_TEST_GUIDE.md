# Sensor Reading Ingestion API Test Guide

This guide is based on `SensorReadingIngestionRest` and `SensorReadingIngestionService` in the project. It documents the implemented endpoint and response behavior; it does not claim that a live API request has been tested.

## Endpoint and authentication

- **Method:** `POST`
- **Salesforce REST resource path:** `/services/apexrest/v1/sensor-readings`
- **Full URL:** `<Salesforce org My Domain base URL>/services/apexrest/v1/sensor-readings`
- **Authentication:** Salesforce OAuth 2.0 bearer token for the integration user. The user needs API access, Apex class access to `SensorReadingIngestionRest` and `SensorReadingIngestionService`, and the object/field access required by the service.
- **Headers:** `Authorization: Bearer <OAuth access token>` and `Content-Type: application/json`.

The local source confirms the path, but the org-specific My Domain hostname was not verified. `sf org display --target-org MaintenanceOrg --json` could not complete because Salesforce CLI could not write its log file in the user profile. Use the My Domain URL shown for `MaintenanceOrg` in Salesforce Setup or the trusted Salesforce login response; do not use a guessed hostname. Append the resource path above exactly.

## JSON request contract

The body must be an object containing a `readings` array. Maximum batch size is 200.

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

Required for each reading: `readingId` (up to 50 characters), `machineCode` (up to 30 characters), `sensorValue`, `minimumThreshold`, `maximumThreshold`, and `readingTimestamp`. The timestamp should be an ISO 8601 DateTime with timezone information.

Optional: `sensorType`, `unit`, and `dataSource`. If supplied, each must match an active Salesforce picklist value. The service resolves `machineCode` against `Machine__c.Machine_Code__c`; callers do not supply Salesforce IDs. It sets the required `Sensor_Reading__c.Machine__c` lookup itself. `readingId` is the unique external reading key. The API does not accept `Name` or formula fields.

## Successful responses

The Apex serializes an `IngestResult` containing `success`, `httpStatusCode`, `errorCode`, `message`, `insertedCount`, and `skippedDuplicateCount`.

When records are inserted, expect HTTP **201** and a body like:

```json
{
  "success": true,
  "httpStatusCode": 201,
  "errorCode": null,
  "message": "Readings accepted.",
  "insertedCount": 1,
  "skippedDuplicateCount": 0
}
```

If every reading was already present, expect HTTP **200**, message `All readings were already present.`, `insertedCount: 0`, and a positive `skippedDuplicateCount`.

## Expected error responses

Error bodies use the same result properties; errors set `success` to `false`, counts to zero, and include an `errorCode` and generic `message`.

| HTTP | Error code | Trigger |
| --- | --- | --- |
| 400 | `INVALID_REQUEST` | Request body is absent. |
| 400 | `INVALID_JSON` | Body cannot be deserialized to the request contract. |
| 400 | `EMPTY_BATCH` | `readings` is absent, null, or empty. |
| 413 | `BATCH_TOO_LARGE` | More than 200 readings are submitted. |
| 400 | `REQUIRED_VALUE_MISSING` | A required reading property is missing or null/blank. |
| 400 | `VALUE_TOO_LONG` | Reading ID or Machine Code exceeds its field limit. |
| 400 | `DUPLICATE_BATCH_ID` | The same Reading ID occurs twice in one request. |
| 400 | `INVALID_THRESHOLDS` | Minimum threshold is greater than maximum threshold. |
| 400 | `INVALID_SENSOR_TYPE`, `INVALID_UNIT`, `INVALID_DATA_SOURCE` | A supplied picklist value is not active. |
| 400 | `MACHINE_NOT_FOUND` | Machine Code does not resolve to a visible Machine. |
| 403 | `CREATE_DENIED`, `READ_DENIED`, `FIELD_CREATE_DENIED`, `ACCESS_DENIED` | User lacks the required object/field access or a user-mode query is denied. |
| 409 | `DUPLICATE_CONFLICT` | A concurrent insert wins the same unique Reading ID. |
| 400 | `SAVE_REJECTED` | Salesforce rejects the all-or-none insert for another DML validation reason. |
| 500 | `INGESTION_ERROR`, `REQUEST_FAILED` | Unexpected service or request processing error. |

## Test with Postman

1. Create a Postman request with method **POST** and URL `<My Domain base URL>/services/apexrest/v1/sensor-readings`.
2. In **Authorization**, select **OAuth 2.0** and configure Salesforce OAuth for the integration user using the organization-approved OAuth flow. Keep tokens, passwords, and client secrets in Postman’s protected/local secret storage; do not paste them into documentation or share them.
3. Select **Add auth data to Request Headers**. Set `Content-Type` to `application/json`.
4. Under **Body → raw → JSON**, paste the request example and use a Machine Code that exists and is visible to the integration user.
5. Send once. For new Reading IDs, expect HTTP 201. Record the response status and counts, but redact any credentials from screenshots or logs.

## Verify the inserted record in Salesforce

Using Salesforce UI or an authorized SOQL client, query by the submitted `Reading_ID__c`:

```sql
SELECT Id, Name, Reading_ID__c, Machine__c, Sensor_Type__c,
       Sensor_Value__c, Minimum_Threshold__c, Maximum_Threshold__c,
       Sensor_Status__c, Reading_Timestamp__c
FROM Sensor_Reading__c
WHERE Reading_ID__c = 'EXT-SRD-10001'
```

Confirm one record exists, the `Machine__c` lookup points to the Machine whose `Machine_Code__c` was submitted, values match the request, and `Sensor_Status__c` reflects the configured formula. Use a user with permission to query these fields.

## Verify duplicate handling

1. Submit the same payload again with the same `readingId`.
2. Existing IDs are detected and skipped; the endpoint should return HTTP 200 with `insertedCount: 0` and `skippedDuplicateCount: 1` for this one-record test.
3. Query by `Reading_ID__c` again and confirm the record count remains one and the existing record was not updated.
4. Separately, if one request contains the same ID twice, expect HTTP 400 with `DUPLICATE_BATCH_ID`. A race where another transaction inserts the ID after the pre-check may return HTTP 409 with `DUPLICATE_CONFLICT`.

The service uses all-or-none DML for newly inserted records. A Salesforce validation or DML failure rejects the insert rather than partially saving the submitted batch.

## Verification status

The endpoint path, method, JSON property names, required/optional inputs, status codes, and duplicate behavior above were checked against local Apex source. No live Postman request or runtime verification was performed as part of preparing this guide.
