@IsTest
private with sharing class ManufacturingRecordSharingTest {
    @IsTest
    static void currentReadWriteOwdAllowsPeerRoleAccess() {
        Map<String, UserRole> rolesByDeveloperName = new Map<String, UserRole>();
        for (UserRole roleRecord : [
            SELECT Id, DeveloperName
            FROM UserRole
            WHERE DeveloperName IN ('Maintenance_Technician', 'Maintenance_Manager', 'Production_Manager')
        ]) {
            rolesByDeveloperName.put(roleRecord.DeveloperName, roleRecord);
        }
        System.assertEquals(3, rolesByDeveloperName.size(), 'Expected manufacturing roles must exist.');

        Profile standardProfile = [SELECT Id FROM Profile WHERE Name = 'Standard User' LIMIT 1];
        User technician = createUser(standardProfile.Id, rolesByDeveloperName.get('Maintenance_Technician').Id, 'tech');
        User manager = createUser(standardProfile.Id, rolesByDeveloperName.get('Maintenance_Manager').Id, 'mgr');
        User productionManager = createUser(standardProfile.Id, rolesByDeveloperName.get('Production_Manager').Id, 'prod');
        insert new List<User>{ technician, manager, productionManager };

        Map<String, PermissionSet> permissionSetsByName = new Map<String, PermissionSet>();
        for (PermissionSet permissionSetRecord : [
            SELECT Id, Name
            FROM PermissionSet
            WHERE Name IN ('Maintenance_Technician_Access', 'Maintenance_Manager_Access', 'Production_Manager_Access')
        ]) {
            permissionSetsByName.put(permissionSetRecord.Name, permissionSetRecord);
        }
        System.assertEquals(3, permissionSetsByName.size(), 'All three manufacturing Permission Sets must exist.');
        insert new List<PermissionSetAssignment>{
            new PermissionSetAssignment(AssigneeId = technician.Id,
                PermissionSetId = permissionSetsByName.get('Maintenance_Technician_Access').Id),
            new PermissionSetAssignment(AssigneeId = manager.Id,
                PermissionSetId = permissionSetsByName.get('Maintenance_Manager_Access').Id),
            new PermissionSetAssignment(AssigneeId = productionManager.Id,
                PermissionSetId = permissionSetsByName.get('Production_Manager_Access').Id)
        };

        User adminUser = [SELECT Id FROM User WHERE Id = :UserInfo.getUserId()];
        Id requestId;
        System.runAs(adminUser) {
            Machine__c machine = new Machine__c(
                Name = 'Sharing Test Machine',
                Machine_Code__c = 'MACH-SHARE-001',
                Machine_Type__c = 'CNC',
                Status__c = 'Operational',
                OwnerId = technician.Id
            );
            insert machine;
            Maintenance_Request__c requestRecord = new Maintenance_Request__c(
                Machine__c = machine.Id,
                Request_Date__c = Datetime.now(),
                Request_Type__c = 'Corrective Maintenance',
                Status__c = 'New',
                OwnerId = technician.Id
            );
            insert requestRecord;
            requestId = requestRecord.Id;
        }

        Test.startTest();
        System.runAs(technician) {
            System.assertEquals(1, [SELECT COUNT() FROM Maintenance_Request__c WHERE Id = :requestId]);
        }
        System.runAs(manager) {
            System.assertEquals(1, [SELECT COUNT() FROM Maintenance_Request__c WHERE Id = :requestId],
                'The Maintenance Manager should see the record. This alone is not proof of hierarchy sharing because current OWD is ReadWrite.');
        }
        System.runAs(productionManager) {
            System.assertEquals(0, [SELECT COUNT() FROM Maintenance_Request__c WHERE Id = :requestId],
                'Maintenance_Request__c is Private; a sibling Production Manager has no request share.');
        }
        Test.stopTest();
    }

    private static User createUser(Id profileId, Id roleId, String aliasValue) {
        String uniqueValue = String.valueOf(DateTime.now().getTime()) + String.valueOf(Crypto.getRandomInteger()).replace('-', '');
        return new User(
            Alias = aliasValue,
            Email = aliasValue + '@example.invalid',
            EmailEncodingKey = 'UTF-8',
            LastName = 'Sharing Test ' + aliasValue,
            LanguageLocaleKey = 'en_US',
            LocaleSidKey = 'en_US',
            ProfileId = profileId,
            TimeZoneSidKey = 'Asia/Kolkata',
            UserRoleId = roleId,
            Username = 'sharing-' + uniqueValue + '@example.invalid'
        );
    }
}
