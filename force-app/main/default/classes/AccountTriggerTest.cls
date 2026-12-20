@IsTest
private class AccountTriggerTest {
    @IsTest
    static void defaultsIndustryAfterBeforeSaveFlowRuns() {
        Account accountRecord = new Account(Name = 'F1 Account Default Industry');

        Test.startTest();
        insert accountRecord;
        Test.stopTest();

        Account savedAccount = [
            SELECT Industry, Description
            FROM Account
            WHERE Id = :accountRecord.Id
        ];
        System.assertEquals('Banking', savedAccount.Industry,
            'AccountTriggerHandler should default a blank Industry to Banking.');
        System.assertEquals('No description selected', savedAccount.Description,
            'Industry_flow runs before the Apex before-insert trigger and evaluates the originally blank Industry.');
    }

    @IsTest
    static void industryFlowSetsDescriptionsForSupportedIndustries() {
        List<Account> accounts = new List<Account>{
            new Account(Name = 'F1 Banking', Industry = 'Banking'),
            new Account(Name = 'F1 Technology', Industry = 'Technology'),
            new Account(Name = 'F1 Education', Industry = 'Education'),
            new Account(Name = 'F1 Other Industry', Industry = 'Agriculture')
        };

        Test.startTest();
        insert accounts;
        Test.stopTest();

        Map<Id, Account> savedById = new Map<Id, Account>([
            SELECT Id, Industry, Description
            FROM Account
            WHERE Id IN :accounts
        ]);
        System.assertEquals('Banking', savedById.get(accounts[0].Id).Industry);
        System.assertEquals('The account industry is banking', savedById.get(accounts[0].Id).Description);
        System.assertEquals('Technology', savedById.get(accounts[1].Id).Industry);
        System.assertEquals('The account industry is IT', savedById.get(accounts[1].Id).Description);
        System.assertEquals('Education', savedById.get(accounts[2].Id).Industry);
        System.assertEquals('The account industry is education', savedById.get(accounts[2].Id).Description);
        System.assertEquals('No description selected', savedById.get(accounts[3].Id).Description);
    }

    @IsTest
    static void updateDescriptionReflectsWhetherPhoneChanged() {
        Account accountRecord = new Account(
            Name = 'F1 Account Phone Update',
            Industry = 'Banking',
            Phone = '555-0100'
        );
        insert accountRecord;

        Test.startTest();
        accountRecord.Phone = '555-0101';
        update accountRecord;
        Account changedPhone = [SELECT Phone, Description FROM Account WHERE Id = :accountRecord.Id];
        System.assertEquals('555-0101', changedPhone.Phone);
        System.assertEquals('Account is Updated', changedPhone.Description);

        accountRecord = changedPhone;
        accountRecord.Name = 'F1 Account Other Field Update';
        update accountRecord;
        Test.stopTest();

        Account unchangedPhone = [SELECT Phone, Description FROM Account WHERE Id = :accountRecord.Id];
        System.assertEquals('555-0101', unchangedPhone.Phone);
        System.assertEquals('Account phone is not Updated', unchangedPhone.Description);
    }

    @IsTest
    static void coldAccountDeleteIsRejectedAndWarmDeleteSucceeds() {
        Account coldAccount = new Account(Name = 'F1 Cold Account', Rating = 'Cold');
        Account warmAccount = new Account(Name = 'F1 Warm Account', Rating = 'Warm');
        insert new List<Account>{ coldAccount, warmAccount };

        Test.startTest();
        List<Database.DeleteResult> results = Database.delete(
            new List<Account>{ coldAccount, warmAccount }, false
        );
        Test.stopTest();

        System.assertEquals(false, results[0].isSuccess(), 'Cold Account deletion should be blocked.');
        System.assertEquals(StatusCode.FIELD_CUSTOM_VALIDATION_EXCEPTION, results[0].getErrors()[0].getStatusCode());
        System.assertEquals('You cannot delete cold rating records', results[0].getErrors()[0].getMessage());
        System.assertEquals(true, results[1].isSuccess(), 'A non-Cold Account should be deletable.');
        System.assertEquals(1, [SELECT COUNT() FROM Account WHERE Id = :coldAccount.Id]);
        System.assertEquals(0, [SELECT COUNT() FROM Account WHERE Id = :warmAccount.Id]);
    }

    @IsTest
    static void triggerAndFlowHandleBulkInsertAndUpdates() {
        List<Account> accounts = new List<Account>();
        for (Integer indexValue = 0; indexValue < 200; indexValue++) {
            Account accountRecord = new Account(
                Name = 'F1 Bulk Account ' + indexValue,
                Phone = '555-0200'
            );
            if (indexValue >= 50 && indexValue < 100) {
                accountRecord.Industry = 'Banking';
            } else if (indexValue >= 100 && indexValue < 150) {
                accountRecord.Industry = 'Technology';
            } else if (indexValue >= 150) {
                accountRecord.Industry = 'Education';
            }
            accounts.add(accountRecord);
        }

        Test.startTest();
        insert accounts;
        for (Account accountRecord : accounts) {
            accountRecord.Phone = '555-0201';
        }
        update accounts;
        for (Account accountRecord : accounts) {
            accountRecord.Name += ' Updated';
        }
        update accounts;
        Test.stopTest();

        List<Account> savedAccounts = [
            SELECT Industry, Phone, Description
            FROM Account
            WHERE Id IN :accounts
        ];
        System.assertEquals(200, savedAccounts.size());
        for (Account savedAccount : savedAccounts) {
            System.assertEquals('555-0201', savedAccount.Phone);
            System.assertEquals('Account phone is not Updated', savedAccount.Description);
            System.assertNotEquals(null, savedAccount.Industry,
                'The handler should default every blank Industry in a bulk insert.');
        }
    }
}
