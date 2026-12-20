public with sharing class SensorReadingIngestionService {
    public class ReadingInput {
        public String readingId;
        public String machineCode;
        public String sensorType;
        public Decimal sensorValue;
        public String unit;
        public Decimal minimumThreshold;
        public Decimal maximumThreshold;
        public Datetime readingTimestamp;
        public String dataSource;
    }

    public class RequestBody {
        public List<ReadingInput> readings;
    }

    public class IngestResult {
        public Boolean success;
        public Integer httpStatusCode;
        public String errorCode;
        public String message;
        public Integer insertedCount;
        public Integer skippedDuplicateCount;
    }

    private static final Integer MAX_BATCH_SIZE = 200;

    public static IngestResult ingest(List<ReadingInput> readings) {
        if (readings == null || readings.isEmpty()) {
            return failure(400, 'EMPTY_BATCH', 'Supply at least one reading.');
        }
        if (readings.size() > MAX_BATCH_SIZE) {
            return failure(413, 'BATCH_TOO_LARGE', 'A request can contain at most 200 readings.');
        }

        IngestResult accessFailure = checkAccess(readings);
        if (accessFailure != null) {
            return accessFailure;
        }

        Set<String> readingIds = new Set<String>();
        Set<String> machineCodes = new Set<String>();
        for (ReadingInput reading : readings) {
            IngestResult invalid = validateReading(reading, readingIds);
            if (invalid != null) {
                return invalid;
            }
            readingIds.add(reading.readingId.trim());
            machineCodes.add(reading.machineCode.trim());
        }

        try {
            Map<String, Id> machineIdByCode = new Map<String, Id>();
            for (Machine__c machine : [
                SELECT Id, Machine_Code__c
                FROM Machine__c
                WHERE Machine_Code__c IN :machineCodes
                WITH USER_MODE
            ]) {
                machineIdByCode.put(machine.Machine_Code__c, machine.Id);
            }

            for (String machineCode : machineCodes) {
                if (!machineIdByCode.containsKey(machineCode)) {
                    return failure(400, 'MACHINE_NOT_FOUND', 'A referenced Machine Code does not exist or is not accessible.');
                }
            }

            Set<String> existingReadingIds = new Set<String>();
            for (Sensor_Reading__c existingReading : [
                SELECT Reading_ID__c
                FROM Sensor_Reading__c
                WHERE Reading_ID__c IN :readingIds
                WITH USER_MODE
            ]) {
                existingReadingIds.add(existingReading.Reading_ID__c);
            }

            List<Sensor_Reading__c> recordsToInsert = new List<Sensor_Reading__c>();
            Integer skippedDuplicates = 0;
            for (ReadingInput reading : readings) {
                String normalizedReadingId = reading.readingId.trim();
                if (existingReadingIds.contains(normalizedReadingId)) {
                    skippedDuplicates++;
                    continue;
                }

                Sensor_Reading__c recordToInsert = new Sensor_Reading__c(
                    Reading_ID__c = normalizedReadingId,
                    Machine__c = machineIdByCode.get(reading.machineCode.trim()),
                    Sensor_Value__c = reading.sensorValue,
                    Minimum_Threshold__c = reading.minimumThreshold,
                    Maximum_Threshold__c = reading.maximumThreshold,
                    Reading_Timestamp__c = reading.readingTimestamp
                );
                if (!String.isBlank(reading.sensorType)) {
                    recordToInsert.Sensor_Type__c = reading.sensorType.trim();
                }
                if (!String.isBlank(reading.unit)) {
                    recordToInsert.Unit__c = reading.unit.trim();
                }
                if (!String.isBlank(reading.dataSource)) {
                    recordToInsert.Data_Source__c = reading.dataSource.trim();
                }
                recordsToInsert.add(recordToInsert);
            }

            if (!recordsToInsert.isEmpty()) {
                Database.insert(recordsToInsert, true, AccessLevel.USER_MODE);
            }

            IngestResult result = new IngestResult();
            result.success = true;
            result.httpStatusCode = recordsToInsert.isEmpty() ? 200 : 201;
            result.message = recordsToInsert.isEmpty() ? 'All readings were already present.' : 'Readings accepted.';
            result.insertedCount = recordsToInsert.size();
            result.skippedDuplicateCount = skippedDuplicates;
            return result;
        } catch (QueryException exceptionRecord) {
            return failure(403, 'ACCESS_DENIED', 'The current user cannot read the required Machine or Sensor Reading fields.');
        } catch (DmlException exceptionRecord) {
            if (exceptionRecord.getNumDml() > 0 && exceptionRecord.getDmlType(0) == StatusCode.DUPLICATE_VALUE) {
                return failure(409, 'DUPLICATE_CONFLICT', 'A reading with this identifier was saved concurrently. Retry after checking the existing record.');
            }
            return failure(400, 'SAVE_REJECTED', 'Salesforce rejected the batch; no readings were saved.');
        } catch (Exception exceptionRecord) {
            return failure(500, 'INGESTION_ERROR', 'The reading batch could not be processed.');
        }
    }

    private static IngestResult checkAccess(List<ReadingInput> readings) {
        if (!Schema.sObjectType.Sensor_Reading__c.isCreateable()) {
            return failure(403, 'CREATE_DENIED', 'The current user is not permitted to create Sensor Reading records.');
        }
        if (!Schema.sObjectType.Machine__c.isAccessible()
            || !Schema.sObjectType.Machine__c.fields.Machine_Code__c.isAccessible()
            || !Schema.sObjectType.Sensor_Reading__c.isAccessible()
            || !Schema.sObjectType.Sensor_Reading__c.fields.Reading_ID__c.isAccessible()) {
            return failure(403, 'READ_DENIED', 'The current user lacks access to the Machine or Sensor Reading lookup fields.');
        }

        List<String> createFields = new List<String>{
            'Machine__c', 'Reading_ID__c', 'Sensor_Value__c', 'Minimum_Threshold__c',
            'Maximum_Threshold__c', 'Reading_Timestamp__c'
        };
        for (ReadingInput reading : readings) {
            if (reading != null && !String.isBlank(reading.sensorType)) {
                createFields.add('Sensor_Type__c');
            }
            if (reading != null && !String.isBlank(reading.unit)) {
                createFields.add('Unit__c');
            }
            if (reading != null && !String.isBlank(reading.dataSource)) {
                createFields.add('Data_Source__c');
            }
        }

        Map<String, Schema.SObjectField> fieldsByName = Schema.sObjectType.Sensor_Reading__c.fields.getMap();
        for (String fieldName : createFields) {
            if (!fieldsByName.get(fieldName).getDescribe().isCreateable()) {
                return failure(403, 'FIELD_CREATE_DENIED', 'The current user lacks create access to one or more supplied fields.');
            }
        }
        return null;
    }

    private static IngestResult validateReading(ReadingInput reading, Set<String> seenReadingIds) {
        if (reading == null
            || String.isBlank(reading.readingId)
            || String.isBlank(reading.machineCode)
            || reading.sensorValue == null
            || reading.minimumThreshold == null
            || reading.maximumThreshold == null
            || reading.readingTimestamp == null) {
            return failure(400, 'REQUIRED_VALUE_MISSING', 'Each reading requires readingId, machineCode, sensorValue, minimumThreshold, maximumThreshold, and readingTimestamp.');
        }

        String readingId = reading.readingId.trim();
        String machineCode = reading.machineCode.trim();
        if (readingId.length() > 50 || machineCode.length() > 30) {
            return failure(400, 'VALUE_TOO_LONG', 'Reading ID or Machine Code exceeds its Salesforce field length.');
        }
        if (seenReadingIds.contains(readingId)) {
            return failure(400, 'DUPLICATE_BATCH_ID', 'A request cannot contain the same Reading ID more than once.');
        }
        if (reading.minimumThreshold > reading.maximumThreshold) {
            return failure(400, 'INVALID_THRESHOLDS', 'Minimum Threshold cannot exceed Maximum Threshold.');
        }
        if (!String.isBlank(reading.sensorType)
            && !isActivePicklistValue(Schema.sObjectType.Sensor_Reading__c.fields.Sensor_Type__c, reading.sensorType.trim())) {
            return failure(400, 'INVALID_SENSOR_TYPE', 'Sensor Type is not an active Salesforce picklist value.');
        }
        if (!String.isBlank(reading.unit)
            && !isActivePicklistValue(Schema.sObjectType.Sensor_Reading__c.fields.Unit__c, reading.unit.trim())) {
            return failure(400, 'INVALID_UNIT', 'Unit is not an active Salesforce picklist value.');
        }
        if (!String.isBlank(reading.dataSource)
            && !isActivePicklistValue(Schema.sObjectType.Sensor_Reading__c.fields.Data_Source__c, reading.dataSource.trim())) {
            return failure(400, 'INVALID_DATA_SOURCE', 'Data Source is not an active Salesforce picklist value.');
        }
        return null;
    }

    private static Boolean isActivePicklistValue(Schema.DescribeFieldResult fieldDescribe, String candidate) {
        for (Schema.PicklistEntry entry : fieldDescribe.getPicklistValues()) {
            if (entry.isActive() && entry.getValue() == candidate) {
                return true;
            }
        }
        return false;
    }

    private static IngestResult failure(Integer statusCode, String errorCode, String message) {
        IngestResult result = new IngestResult();
        result.success = false;
        result.httpStatusCode = statusCode;
        result.errorCode = errorCode;
        result.message = message;
        result.insertedCount = 0;
        result.skippedDuplicateCount = 0;
        return result;
    }
}
