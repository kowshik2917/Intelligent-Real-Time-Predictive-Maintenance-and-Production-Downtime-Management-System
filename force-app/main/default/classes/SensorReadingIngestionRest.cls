@RestResource(urlMapping='/v1/sensor-readings')
global with sharing class SensorReadingIngestionRest {
    @HttpPost
    global static void handlePost() {
        if (RestContext.response == null) {
            RestContext.response = new RestResponse();
        }
        RestContext.response.addHeader('Content-Type', 'application/json');

        if (RestContext.request == null || RestContext.request.requestBody == null) {
            writeError(400, 'INVALID_REQUEST', 'A JSON request body is required.');
            return;
        }

        try {
            SensorReadingIngestionService.RequestBody requestBody =
                (SensorReadingIngestionService.RequestBody) JSON.deserialize(
                    RestContext.request.requestBody.toString(),
                    SensorReadingIngestionService.RequestBody.class
                );
            SensorReadingIngestionService.IngestResult result =
                SensorReadingIngestionService.ingest(requestBody == null ? null : requestBody.readings);
            RestContext.response.statusCode = result.httpStatusCode;
            RestContext.response.responseBody = Blob.valueOf(JSON.serialize(result));
        } catch (JSONException exceptionRecord) {
            writeError(400, 'INVALID_JSON', 'The request body is not valid for the sensor-reading contract.');
        } catch (Exception exceptionRecord) {
            writeError(500, 'REQUEST_FAILED', 'The request could not be processed.');
        }
    }

    private static void writeError(Integer statusCode, String errorCode, String message) {
        SensorReadingIngestionService.IngestResult result = new SensorReadingIngestionService.IngestResult();
        result.success = false;
        result.httpStatusCode = statusCode;
        result.errorCode = errorCode;
        result.message = message;
        result.insertedCount = 0;
        result.skippedDuplicateCount = 0;
        RestContext.response.statusCode = statusCode;
        RestContext.response.responseBody = Blob.valueOf(JSON.serialize(result));
    }
}
