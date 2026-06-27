/**
 * Unit tests for UserSearchService.
 * Tests user search functionality including name search, federation ID search, and validation.
 */
@IsTest
private class UserSearchServiceTest {

    @IsTest
    static void testSearchUsersByName_Success() {
        // Get a known user to search for
        User currentUser = [SELECT Id, Name FROM User WHERE Id = :UserInfo.getUserId()];
        String searchPart = currentUser.Name.substring(0, Math.min(3, currentUser.Name.length()));

        Test.startTest();
        List<User> results = UserSearchService.searchUsersByName(searchPart);
        Test.stopTest();

        System.assertNotEquals(null, results, 'Results should not be null');
        System.assert(results.size() > 0, 'Should find at least one user matching: ' + searchPart);

        Boolean foundCurrentUser = false;
        for (User u : results) {
            if (u.Id == currentUser.Id) {
                foundCurrentUser = true;
                break;
            }
        }
        System.assert(foundCurrentUser, 'Should find the current user in results');
    }

    @IsTest
    static void testSearchUsersByName_NoResults() {
        Test.startTest();
        List<User> results = UserSearchService.searchUsersByName('ZZZZNONEXISTENTUSER99999');
        Test.stopTest();

        System.assertNotEquals(null, results, 'Results should not be null');
        System.assertEquals(0, results.size(), 'Should find no users with nonsense search term');
    }

    @IsTest
    static void testSearchUsersByName_BlankInput() {
        Test.startTest();
        try {
            UserSearchService.searchUsersByName('');
            System.assert(false, 'Should have thrown an exception');
        } catch (UserSearchService.UserSearchException e) {
            System.assert(e.getMessage().contains('Search term cannot be blank'),
                'Exception message should match expected: ' + e.getMessage());
        }
        Test.stopTest();
    }

    @IsTest
    static void testSearchUsersByName_NullInput() {
        Test.startTest();
        try {
            UserSearchService.searchUsersByName(null);
            System.assert(false, 'Should have thrown an exception');
        } catch (UserSearchService.UserSearchException e) {
            System.assert(e.getMessage().contains('Search term cannot be blank'),
                'Exception message should match expected');
        }
        Test.stopTest();
    }

    @IsTest
    static void testSearchUsersByName_SpecialCharacters() {
        Test.startTest();
        // Should not throw - special characters should be sanitized
        List<User> results = UserSearchService.searchUsersByName('O\'Brien');
        Test.stopTest();

        System.assertNotEquals(null, results, 'Results should not be null even with special chars');
    }

    @IsTest
    static void testSearchUsersByFederationId_BlankInput() {
        Test.startTest();
        try {
            UserSearchService.searchUsersByFederationId('');
            System.assert(false, 'Should have thrown an exception');
        } catch (UserSearchService.UserSearchException e) {
            System.assert(e.getMessage().contains('Federation ID cannot be blank'),
                'Exception message should match expected');
        }
        Test.stopTest();
    }

    @IsTest
    static void testSearchUsersByFederationId_NullInput() {
        Test.startTest();
        try {
            UserSearchService.searchUsersByFederationId(null);
            System.assert(false, 'Should have thrown an exception');
        } catch (UserSearchService.UserSearchException e) {
            System.assert(e.getMessage().contains('Federation ID cannot be blank'),
                'Exception message should match expected');
        }
        Test.stopTest();
    }

    @IsTest
    static void testSearchUsersByFederationId_NoResults() {
        Test.startTest();
        List<User> results = UserSearchService.searchUsersByFederationId('ZZZZNONEXISTENT99999');
        Test.stopTest();

        System.assertNotEquals(null, results, 'Results should not be null');
        System.assertEquals(0, results.size(), 'Should find no users');
    }

    @IsTest
    static void testSearchUsersByFederationId_Success() {
        // Find a user with a federation ID
        List<User> usersWithFedId = [
            SELECT Id, FederationIdentifier
            FROM User
            WHERE FederationIdentifier != null
            AND IsActive = true
            LIMIT 1
        ];

        if (usersWithFedId.isEmpty()) {
            // Skip if no users have federation IDs - just test the method runs
            Test.startTest();
            List<User> results = UserSearchService.searchUsersByFederationId('test');
            Test.stopTest();
            System.assertNotEquals(null, results, 'Results should not be null');
        } else {
            String fedId = usersWithFedId[0].FederationIdentifier;
            Test.startTest();
            List<User> results = UserSearchService.searchUsersByFederationId(fedId);
            Test.stopTest();
            System.assert(results.size() > 0, 'Should find at least one user');
        }
    }

    @IsTest
    static void testGetUsersByIds_Success() {
        User currentUser = [SELECT Id FROM User WHERE Id = :UserInfo.getUserId()];
        Set<Id> userIds = new Set<Id>{ currentUser.Id };

        Test.startTest();
        List<User> results = UserSearchService.getUsersByIds(userIds);
        Test.stopTest();

        System.assertEquals(1, results.size(), 'Should return exactly one user');
        System.assertEquals(currentUser.Id, results[0].Id, 'Should return the correct user');
    }

    @IsTest
    static void testGetUsersByIds_MultipleIds() {
        List<User> users = [SELECT Id FROM User WHERE IsActive = true LIMIT 3];
        Set<Id> userIds = new Set<Id>();
        for (User u : users) {
            userIds.add(u.Id);
        }

        Test.startTest();
        List<User> results = UserSearchService.getUsersByIds(userIds);
        Test.stopTest();

        System.assertEquals(userIds.size(), results.size(),
            'Should return the same number of users as IDs provided');
    }

    @IsTest
    static void testGetUsersByIds_NullInput() {
        Test.startTest();
        try {
            UserSearchService.getUsersByIds(null);
            System.assert(false, 'Should have thrown an exception');
        } catch (UserSearchService.UserSearchException e) {
            System.assert(e.getMessage().contains('User IDs set cannot be null or empty'),
                'Exception message should match expected');
        }
        Test.stopTest();
    }

    @IsTest
    static void testGetUsersByIds_EmptyInput() {
        Test.startTest();
        try {
            UserSearchService.getUsersByIds(new Set<Id>());
            System.assert(false, 'Should have thrown an exception');
        } catch (UserSearchService.UserSearchException e) {
            System.assert(e.getMessage().contains('User IDs set cannot be null or empty'),
                'Exception message should match expected');
        }
        Test.stopTest();
    }

    @IsTest
    static void testGetActiveUsers() {
        Test.startTest();
        List<User> results = UserSearchService.getActiveUsers();
        Test.stopTest();

        System.assertNotEquals(null, results, 'Results should not be null');
        System.assert(results.size() > 0, 'Should find at least one active user');
        System.assert(results.size() <= 1000, 'Should respect the LIMIT of 1000');

        for (User u : results) {
            System.assertEquals(true, u.IsActive, 'All returned users should be active');
        }
    }

    @IsTest
    static void testValidateUserIds_AllValid() {
        List<User> activeUsers = [SELECT Id FROM User WHERE IsActive = true LIMIT 2];
        List<Id> userIds = new List<Id>();
        for (User u : activeUsers) {
            userIds.add(u.Id);
        }

        Test.startTest();
        Map<Id, Boolean> results = UserSearchService.validateUserIds(userIds);
        Test.stopTest();

        System.assertEquals(userIds.size(), results.size(), 'Should have a result for each ID');
        for (Id uid : userIds) {
            System.assertEquals(true, results.get(uid), 'Active user should be valid');
        }
    }

    @IsTest
    static void testValidateUserIds_NullInput() {
        Test.startTest();
        try {
            UserSearchService.validateUserIds(null);
            System.assert(false, 'Should have thrown an exception');
        } catch (UserSearchService.UserSearchException e) {
            System.assert(e.getMessage().contains('User IDs list cannot be null or empty'),
                'Exception message should match expected');
        }
        Test.stopTest();
    }

    @IsTest
    static void testValidateUserIds_EmptyInput() {
        Test.startTest();
        try {
            UserSearchService.validateUserIds(new List<Id>());
            System.assert(false, 'Should have thrown an exception');
        } catch (UserSearchService.UserSearchException e) {
            System.assert(e.getMessage().contains('User IDs list cannot be null or empty'),
                'Exception message should match expected');
        }
        Test.stopTest();
    }

    @IsTest
    static void testSanitizeSearchTerm_NullInput() {
        Test.startTest();
        String result = UserSearchService.sanitizeSearchTerm(null);
        Test.stopTest();

        System.assertEquals('', result, 'Null input should return empty string');
    }

    @IsTest
    static void testSanitizeSearchTerm_WhitespaceInput() {
        Test.startTest();
        String result = UserSearchService.sanitizeSearchTerm('  hello  ');
        Test.stopTest();

        System.assertEquals('hello', result, 'Should trim whitespace');
    }

    @IsTest
    static void testSanitizeSearchTerm_SpecialChars() {
        Test.startTest();
        String result = UserSearchService.sanitizeSearchTerm("O'Brien");
        Test.stopTest();

        System.assert(result.contains('O'), 'Should still contain the name part');
        System.assert(!result.contains("'") || result.contains("\\'"),
            'Single quotes should be escaped');
    }

    @IsTest
    static void testSearchUsersByName_ResultFieldsPopulated() {
        User currentUser = [SELECT Id, Name FROM User WHERE Id = :UserInfo.getUserId()];
        String searchPart = currentUser.Name.substring(0, Math.min(3, currentUser.Name.length()));

        Test.startTest();
        List<User> results = UserSearchService.searchUsersByName(searchPart);
        Test.stopTest();

        if (!results.isEmpty()) {
            User firstResult = results[0];
            System.assertNotEquals(null, firstResult.Id, 'Id should be populated');
            System.assertNotEquals(null, firstResult.Name, 'Name should be populated');
            System.assertNotEquals(null, firstResult.Username, 'Username should be populated');
        }
    }

    @IsTest
    static void testGetActiveUsers_OrderedByName() {
        Test.startTest();
        List<User> results = UserSearchService.getActiveUsers();
        Test.stopTest();

        if (results.size() > 1) {
            for (Integer i = 0; i < results.size() - 1; i++) {
                System.assert(
                    results[i].Name.compareTo(results[i + 1].Name) <= 0,
                    'Results should be ordered by Name ASC'
                );
            }
        }
    }
}
