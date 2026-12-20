@IsTest
private class SensorReadingIngestionRestTest {
    @TestSetup
    static void createMachine() {
        insert new Machine__c(
            Name = 'REST Test Machine',
            Machine_Code__c = 'MACH-REST-001',
            Machine_Type__c = 'CNC',
            Status__c = 'Operational'
        );
    }

    @IsTest
    static void insertsOneReadingAndLeavesFormulaToSalesforce() {
        List<SensorReadingIngestionService.ReadingInput> readings = new List<SensorReadingIngestionService.ReadingInput>{
            makeReading('REST-ONE', 75, 40, 90),
            makeReading('REST-ABNORMAL', 95, 40, 90)
        };

        Test.startTest();
        SensorReadingIngestionService.IngestResult result = post(readings);
        Test.stopTest();

        System.assertEquals(true, result.success);
        System.assertEquals(201, result.httpStatusCode);
        System.assertEquals(2, result.insertedCount);
        System.assertEquals(0, result.skippedDuplicateCount);

        List<Sensor_Reading__c> savedReadings = [
            SELECT Reading_ID__c, Machine__r.Machine_Code__c, Sensor_Status__c
            FROM Sensor_Reading__c
            WHERE Reading_ID__c IN ('REST-ONE', 'REST-ABNORMAL')
        ];
        Map<String, Sensor_Reading__c> readingByExternalId = new Map<String, Sensor_Reading__c>();
        for (Sensor_Reading__c savedReading : savedReadings) {
            readingByExternalId.put(savedReading.Reading_ID__c, savedReading);
        }
        System.assertEquals('MACH-REST-001', readingByExternalId.get('REST-ONE').Machine__r.Machine_Code__c);
        System.assertEquals('Normal', readingByExternalId.get('REST-ONE').Sensor_Status__c);
        System.assertEquals('Abnormal', readingByExternalId.get('REST-ABNORMAL').Sensor_Status__c);
    }

    @IsTest
    static void insertsBulkOfTwoHundredReadings() {
        List<SensorReadingIngestionService.ReadingInput> readings = new List<SensorReadingIngestionService.ReadingInput>();
        for (Integer indexValue = 0; indexValue < 200; indexValue++) {
            readings.add(makeReading('REST-BULK-' + String.valueOf(indexValue), 75, 40, 90));
        }

        Test.startTest();
        SensorReadingIngestionService.IngestResult result = post(readings);
        Test.stopTest();

        System.assertEquals(true, result.success);
        System.assertEquals(200, result.insertedCount);
        System.assertEquals(200, [SELECT COUNT() FROM Sensor_Reading__c]);
    }

    @IsTest
    static void skipsExistingReadingWithoutUpdatingIt() {
        SensorReadingIngestionService.IngestResult firstResult = post(
            new List<SensorReadingIngestionService.ReadingInput>{ makeReading('REST-DUP', 60, 40, 90) }
        );
        System.assertEquals(1, firstResult.insertedCount);

        SensorReadingIngestionService.IngestResult duplicateResult = post(
            new List<SensorReadingIngestionService.ReadingInput>{ makeReading('REST-DUP', 80, 40, 90) }
        );

        System.assertEquals(true, duplicateResult.success);
        System.assertEquals(200, duplicateResult.httpStatusCode);
        System.assertEquals(0, duplicateResult.insertedCount);
        System.assertEquals(1, duplicateResult.skippedDuplicateCount);
        Sensor_Reading__c savedReading = [
            SELECT Sensor_Value__c
            FROM Sensor_Reading__c
            WHERE Reading_ID__c = 'REST-DUP'
            LIMIT 1
        ];
        System.assertEquals(60, savedReading.Sensor_Value__c);
    }

    @IsTest
    static void rejectsInvalidThresholdsAndPicklists() {
        SensorReadingIngestionService.IngestResult thresholdResult = post(
            new List<SensorReadingIngestionService.ReadingInput>{ makeReading('REST-BAD-THRESH', 75, 95, 90) }
        );
        System.assertEquals(false, thresholdResult.success);
        System.assertEquals(400, thresholdResult.httpStatusCode);
        System.assertEquals('INVALID_THRESHOLDS', thresholdResult.errorCode);

        SensorReadingIngestionService.ReadingInput missingRequired = makeReading('REST-MISSING', 75, 40, 90);
        missingRequired.readingTimestamp = null;
        SensorReadingIngestionService.IngestResult requiredResult = post(
            new List<SensorReadingIngestionService.ReadingInput>{ missingRequired }
        );
        System.assertEquals('REQUIRED_VALUE_MISSING', requiredResult.errorCode);

        SensorReadingIngestionService.ReadingInput invalidPicklist = makeReading('REST-BAD-PICK', 75, 40, 90);
        invalidPicklist.sensorType = 'Invented Sensor';
        SensorReadingIngestionService.IngestResult picklistResult = post(
            new List<SensorReadingIngestionService.ReadingInput>{ invalidPicklist }
        );
        System.assertEquals(false, picklistResult.success);
        System.assertEquals('INVALID_SENSOR_TYPE', picklistResult.errorCode);
        System.assertEquals(0, [SELECT COUNT() FROM Sensor_Reading__c]);
    }

    @IsTest
    static void rejectsEmptyBatchesAndOverlengthIdentifiers() {
        SensorReadingIngestionService.IngestResult emptyResult = post(
            new List<SensorReadingIngestionService.ReadingInput>()
        );
        System.assertEquals('EMPTY_BATCH', emptyResult.errorCode);
        System.assertEquals(400, emptyResult.httpStatusCode);

        String longReadingId = '';
        String longMachineCode = '';
        for (Integer i = 0; i < 51; i++) {
            longReadingId += 'R';
        }
        for (Integer i = 0; i < 31; i++) {
            longMachineCode += 'M';
        }

        SensorReadingIngestionService.ReadingInput tooLongId = makeReading(longReadingId, 75, 40, 90);
        SensorReadingIngestionService.IngestResult readingIdResult = post(
            new List<SensorReadingIngestionService.ReadingInput>{ tooLongId }
        );
        System.assertEquals('VALUE_TOO_LONG', readingIdResult.errorCode);

        SensorReadingIngestionService.ReadingInput tooLongMachine = makeReading('REST-LONG-MACHINE', 75, 40, 90);
        tooLongMachine.machineCode = longMachineCode;
        SensorReadingIngestionService.IngestResult machineCodeResult = post(
            new List<SensorReadingIngestionService.ReadingInput>{ tooLongMachine }
        );
        System.assertEquals('VALUE_TOO_LONG', machineCodeResult.errorCode);
    }

    @IsTest
    static void rejectsNullReadingAndInvalidOptionalPicklists() {
        SensorReadingIngestionService.IngestResult nullReadingResult = SensorReadingIngestionService.ingest(
            new List<SensorReadingIngestionService.ReadingInput>{ null }
        );
        System.assertEquals('REQUIRED_VALUE_MISSING', nullReadingResult.errorCode);

        SensorReadingIngestionService.ReadingInput invalidUnit = makeReading('REST-BAD-UNIT', 75, 40, 90);
        invalidUnit.unit = 'Invented Unit';
        System.assertEquals('INVALID_UNIT', post(
            new List<SensorReadingIngestionService.ReadingInput>{ invalidUnit }
        ).errorCode);

        SensorReadingIngestionService.ReadingInput invalidSource = makeReading('REST-BAD-SOURCE', 75, 40, 90);
        invalidSource.dataSource = 'Invented Source';
        System.assertEquals('INVALID_DATA_SOURCE', post(
            new List<SensorReadingIngestionService.ReadingInput>{ invalidSource }
        ).errorCode);
        System.assertEquals(0, [SELECT COUNT() FROM Sensor_Reading__c]);
    }

    @IsTest
    static void rejectsNumericPrecisionOverflowWithoutSaving() {
        SensorReadingIngestionService.ReadingInput outOfRange = makeReading(
            'REST-NUMBER-OVERFLOW',
            Decimal.valueOf('999999999999999'),
            0,
            1
        );

        Test.startTest();
        SensorReadingIngestionService.IngestResult result = post(
            new List<SensorReadingIngestionService.ReadingInput>{ outOfRange }
        );
        Test.stopTest();

        System.assertEquals(false, result.success);
        System.assertEquals('SAVE_REJECTED', result.errorCode);
        System.assertEquals(400, result.httpStatusCode);
        System.assertEquals(0, [SELECT COUNT() FROM Sensor_Reading__c]);
    }

    @IsTest
    static void returnsDuplicateConflictForCaseVariantUniqueIds() {
        SensorReadingIngestionService.IngestResult result = post(
            new List<SensorReadingIngestionService.ReadingInput>{
                makeReading('REST-CASE-CONFLICT', 70, 40, 90),
                makeReading('rest-case-conflict', 71, 40, 90)
            }
        );

        System.assertEquals(false, result.success);
        System.assertEquals('DUPLICATE_CONFLICT', result.errorCode);
        System.assertEquals(409, result.httpStatusCode);
        System.assertEquals(0, [SELECT COUNT() FROM Sensor_Reading__c]);
    }

    @IsTest
    static void rejectsUnknownMachineAndRepeatedIdsInBatch() {
        SensorReadingIngestionService.ReadingInput missingMachine = makeReading('REST-NO-MACHINE', 75, 40, 90);
        missingMachine.machineCode = 'MACH-DOES-NOT-EXIST';
        SensorReadingIngestionService.IngestResult missingMachineResult = post(
            new List<SensorReadingIngestionService.ReadingInput>{ missingMachine }
        );
        System.assertEquals('MACHINE_NOT_FOUND', missingMachineResult.errorCode);

        SensorReadingIngestionService.IngestResult duplicateBatchResult = post(
            new List<SensorReadingIngestionService.ReadingInput>{
                makeReading('REST-SAME', 70, 40, 90),
                makeReading('REST-SAME', 71, 40, 90)
            }
        );
        System.assertEquals('DUPLICATE_BATCH_ID', duplicateBatchResult.errorCode);
        System.assertEquals(0, [SELECT COUNT() FROM Sensor_Reading__c]);
    }

    @IsTest
    static void rejectsBatchOverLimitAndMalformedJson() {
        List<SensorReadingIngestionService.ReadingInput> oversized = new List<SensorReadingIngestionService.ReadingInput>();
        for (Integer indexValue = 0; indexValue < 201; indexValue++) {
            oversized.add(makeReading('REST-LIMIT-' + String.valueOf(indexValue), 75, 40, 90));
        }
        SensorReadingIngestionService.IngestResult tooLargeResult = post(oversized);
        System.assertEquals(413, tooLargeResult.httpStatusCode);
        System.assertEquals('BATCH_TOO_LARGE', tooLargeResult.errorCode);

        setRequestBody('{"readings":[');
        Test.startTest();
        SensorReadingIngestionRest.handlePost();
        Test.stopTest();
        System.assertEquals(400, RestContext.response.statusCode);
    }

    @IsTest
    static void returnsInvalidRequestWhenRestRequestIsMissing() {
        RestContext.request = null;
        RestContext.response = null;

        Test.startTest();
        SensorReadingIngestionRest.handlePost();
        Test.stopTest();

        System.assertEquals(400, RestContext.response.statusCode);
        SensorReadingIngestionService.IngestResult result =
            (SensorReadingIngestionService.IngestResult) JSON.deserialize(
                RestContext.response.responseBody.toString(),
                SensorReadingIngestionService.IngestResult.class
            );
        System.assertEquals('INVALID_REQUEST', result.errorCode);
        System.assertEquals(0, result.insertedCount);
    }

    @IsTest
    static void rejectsUserWithoutSensorCreatePermission() {
        Profile standardProfile = [SELECT Id FROM Profile WHERE Name = 'Standard User' LIMIT 1];
        User restrictedUser = new User(
            Alias = 'resttest',
            Email = 'rest-test@example.invalid',
            EmailEncodingKey = 'UTF-8',
            LastName = 'REST Test',
            LanguageLocaleKey = 'en_US',
            LocaleSidKey = 'en_US',
            ProfileId = standardProfile.Id,
            TimeZoneSidKey = 'Asia/Kolkata',
            Username = 'rest-test-' + String.valueOf(DateTime.now().getTime()) + '@example.invalid'
        );
        insert restrictedUser;

        setRequestBody(JSON.serialize(new SensorReadingIngestionService.RequestBody()));
        SensorReadingIngestionService.RequestBody requestBody = new SensorReadingIngestionService.RequestBody();
        requestBody.readings = new List<SensorReadingIngestionService.ReadingInput>{ makeReading('REST-NO-ACCESS', 75, 40, 90) };
        setRequestBody(JSON.serialize(requestBody));

        System.runAs(restrictedUser) {
            Test.startTest();
            SensorReadingIngestionRest.handlePost();
            Test.stopTest();
            System.assertEquals(403, RestContext.response.statusCode);
        }
        System.assertEquals(0, [SELECT COUNT() FROM Sensor_Reading__c]);
    }

    private static SensorReadingIngestionService.IngestResult post(
        List<SensorReadingIngestionService.ReadingInput> readings
    ) {
        SensorReadingIngestionService.RequestBody requestBody = new SensorReadingIngestionService.RequestBody();
        requestBody.readings = readings;
        setRequestBody(JSON.serialize(requestBody));
        SensorReadingIngestionRest.handlePost();
        return (SensorReadingIngestionService.IngestResult) JSON.deserialize(
            RestContext.response.responseBody.toString(),
            SensorReadingIngestionService.IngestResult.class
        );
    }

    private static void setRequestBody(String body) {
        RestContext.request = new RestRequest();
        RestContext.request.requestURI = '/services/apexrest/v1/sensor-readings';
        RestContext.request.httpMethod = 'POST';
        RestContext.request.requestBody = Blob.valueOf(body);
        RestContext.response = new RestResponse();
    }

    private static SensorReadingIngestionService.ReadingInput makeReading(
        String readingId,
        Decimal value,
        Decimal minimumThreshold,
        Decimal maximumThreshold
    ) {
        SensorReadingIngestionService.ReadingInput reading = new SensorReadingIngestionService.ReadingInput();
        reading.readingId = readingId;
        reading.machineCode = 'MACH-REST-001';
        reading.sensorType = 'Temperature';
        reading.sensorValue = value;
        reading.unit = 'Celsius';
        reading.minimumThreshold = minimumThreshold;
        reading.maximumThreshold = maximumThreshold;
        reading.readingTimestamp = Datetime.newInstanceGmt(2026, 12, 18, 10, 30, 0);
        reading.dataSource = 'API';
        return reading;
    }
}
