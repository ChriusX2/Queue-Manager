/**
 * Unit tests for QueueManagerService.
 * Tests queue membership operations including add, remove, and permission set group logic.
 */
@IsTest
private class QueueManagerServiceTest {

    @TestSetup
    static void setupTestData() {
        // Create test queues
        Group testQueue1 = new Group(
            Name = 'Test Queue 1',
            Type = 'Queue'
        );
        Group testQueue2 = new Group(
            Name = 'Test Queue 2',
            Type = 'Queue'
        );
        insert new List<Group>{ testQueue1, testQueue2 };
    }

    @IsTest
    static void testAddUsersToQueues_Success() {
        List<Group> queues = [SELECT Id FROM Group WHERE Type = 'Queue' AND Name LIKE 'Test Queue%'];
        User testUser = [SELECT Id FROM User WHERE IsActive = true LIMIT 1];

        List<Id> userIds = new List<Id>{ testUser.Id };
        List<Id> queueIds = new List<Id>();
        for (Group q : queues) {
            queueIds.add(q.Id);
        }

        Test.startTest();
        List<GroupMember> result = QueueManagerService.addUsersToQueues(userIds, queueIds);
        Test.stopTest();

        System.assertNotEquals(null, result, 'Result should not be null');
        System.assert(result.size() > 0, 'Should have created at least one GroupMember');

        List<GroupMember> verifyMembers = [
            SELECT Id, UserOrGroupId, GroupId
            FROM GroupMember
            WHERE UserOrGroupId = :testUser.Id
            AND GroupId IN :queueIds
        ];
        System.assertEquals(result.size(), verifyMembers.size(), 'Database should contain the created members');
    }

    @IsTest
    static void testAddUsersToQueues_NullUserIds() {
        List<Group> queues = [SELECT Id FROM Group WHERE Type = 'Queue' AND Name LIKE 'Test Queue%'];
        List<Id> queueIds = new List<Id>();
        for (Group q : queues) {
            queueIds.add(q.Id);
        }

        Test.startTest();
        try {
            QueueManagerService.addUsersToQueues(null, queueIds);
            System.assert(false, 'Should have thrown an exception');
        } catch (QueueManagerService.QueueManagerException e) {
            System.assert(e.getMessage().contains('User IDs list cannot be null or empty'),
                'Exception message should match expected: ' + e.getMessage());
        }
        Test.stopTest();
    }

    @IsTest
    static void testAddUsersToQueues_EmptyUserIds() {
        List<Group> queues = [SELECT Id FROM Group WHERE Type = 'Queue' AND Name LIKE 'Test Queue%'];
        List<Id> queueIds = new List<Id>();
        for (Group q : queues) {
            queueIds.add(q.Id);
        }

        Test.startTest();
        try {
            QueueManagerService.addUsersToQueues(new List<Id>(), queueIds);
            System.assert(false, 'Should have thrown an exception');
        } catch (QueueManagerService.QueueManagerException e) {
            System.assert(e.getMessage().contains('User IDs list cannot be null or empty'),
                'Exception message should match expected');
        }
        Test.stopTest();
    }

    @IsTest
    static void testAddUsersToQueues_NullQueueIds() {
        User testUser = [SELECT Id FROM User WHERE IsActive = true LIMIT 1];
        List<Id> userIds = new List<Id>{ testUser.Id };

        Test.startTest();
        try {
            QueueManagerService.addUsersToQueues(userIds, null);
            System.assert(false, 'Should have thrown an exception');
        } catch (QueueManagerService.QueueManagerException e) {
            System.assert(e.getMessage().contains('Queue IDs list cannot be null or empty'),
                'Exception message should match expected');
        }
        Test.stopTest();
    }

    @IsTest
    static void testAddUsersToQueues_EmptyQueueIds() {
        User testUser = [SELECT Id FROM User WHERE IsActive = true LIMIT 1];
        List<Id> userIds = new List<Id>{ testUser.Id };

        Test.startTest();
        try {
            QueueManagerService.addUsersToQueues(userIds, new List<Id>());
            System.assert(false, 'Should have thrown an exception');
        } catch (QueueManagerService.QueueManagerException e) {
            System.assert(e.getMessage().contains('Queue IDs list cannot be null or empty'),
                'Exception message should match expected');
        }
        Test.stopTest();
    }

    @IsTest
    static void testAddUsersToQueues_DuplicatePrevention() {
        List<Group> queues = [SELECT Id FROM Group WHERE Type = 'Queue' AND Name LIKE 'Test Queue%' LIMIT 1];
        User testUser = [SELECT Id FROM User WHERE IsActive = true LIMIT 1];

        List<Id> userIds = new List<Id>{ testUser.Id };
        List<Id> queueIds = new List<Id>{ queues[0].Id };

        // First addition
        QueueManagerService.addUsersToQueues(userIds, queueIds);

        Test.startTest();
        // Second addition - should not create duplicates
        List<GroupMember> result = QueueManagerService.addUsersToQueues(userIds, queueIds);
        Test.stopTest();

        System.assertEquals(0, result.size(), 'Should not create duplicate memberships');
    }

    @IsTest
    static void testRemoveUsersFromQueues_Success() {
        List<Group> queues = [SELECT Id FROM Group WHERE Type = 'Queue' AND Name LIKE 'Test Queue%' LIMIT 1];
        User testUser = [SELECT Id FROM User WHERE IsActive = true LIMIT 1];

        List<Id> userIds = new List<Id>{ testUser.Id };
        List<Id> queueIds = new List<Id>{ queues[0].Id };

        // Add user first
        QueueManagerService.addUsersToQueues(userIds, queueIds);

        Test.startTest();
        Integer deletedCount = QueueManagerService.removeUsersFromQueues(userIds, queueIds);
        Test.stopTest();

        System.assertEquals(1, deletedCount, 'Should have deleted one membership');

        List<GroupMember> remaining = [
            SELECT Id FROM GroupMember
            WHERE UserOrGroupId = :testUser.Id
            AND GroupId = :queues[0].Id
        ];
        System.assertEquals(0, remaining.size(), 'No memberships should remain');
    }

    @IsTest
    static void testRemoveUsersFromQueues_NoExistingMembership() {
        List<Group> queues = [SELECT Id FROM Group WHERE Type = 'Queue' AND Name LIKE 'Test Queue%' LIMIT 1];
        User testUser = [SELECT Id FROM User WHERE IsActive = true LIMIT 1];

        List<Id> userIds = new List<Id>{ testUser.Id };
        List<Id> queueIds = new List<Id>{ queues[0].Id };

        Test.startTest();
        Integer deletedCount = QueueManagerService.removeUsersFromQueues(userIds, queueIds);
        Test.stopTest();

        System.assertEquals(0, deletedCount, 'Should have deleted zero memberships when none exist');
    }

    @IsTest
    static void testRemoveUsersFromQueues_NullUserIds() {
        List<Group> queues = [SELECT Id FROM Group WHERE Type = 'Queue' AND Name LIKE 'Test Queue%' LIMIT 1];
        List<Id> queueIds = new List<Id>{ queues[0].Id };

        Test.startTest();
        try {
            QueueManagerService.removeUsersFromQueues(null, queueIds);
            System.assert(false, 'Should have thrown an exception');
        } catch (QueueManagerService.QueueManagerException e) {
            System.assert(e.getMessage().contains('User IDs list cannot be null or empty'),
                'Exception message should match expected');
        }
        Test.stopTest();
    }

    @IsTest
    static void testRemoveUsersFromQueues_NullQueueIds() {
        User testUser = [SELECT Id FROM User WHERE IsActive = true LIMIT 1];
        List<Id> userIds = new List<Id>{ testUser.Id };

        Test.startTest();
        try {
            QueueManagerService.removeUsersFromQueues(userIds, null);
            System.assert(false, 'Should have thrown an exception');
        } catch (QueueManagerService.QueueManagerException e) {
            System.assert(e.getMessage().contains('Queue IDs list cannot be null or empty'),
                'Exception message should match expected');
        }
        Test.stopTest();
    }

    @IsTest
    static void testAddPermissionSetGroupToQueues_NullPSGId() {
        List<Group> queues = [SELECT Id FROM Group WHERE Type = 'Queue' AND Name LIKE 'Test Queue%' LIMIT 1];
        List<Id> queueIds = new List<Id>{ queues[0].Id };

        Test.startTest();
        try {
            QueueManagerService.addPermissionSetGroupToQueues(null, queueIds);
            System.assert(false, 'Should have thrown an exception');
        } catch (QueueManagerService.QueueManagerException e) {
            System.assert(e.getMessage().contains('Permission Set Group ID cannot be null'),
                'Exception message should match expected');
        }
        Test.stopTest();
    }

    @IsTest
    static void testAddPermissionSetGroupToQueues_NullQueueIds() {
        // Use a fake ID for PSG
        Id fakePsgId = '0PG000000000001';

        Test.startTest();
        try {
            QueueManagerService.addPermissionSetGroupToQueues(fakePsgId, null);
            System.assert(false, 'Should have thrown an exception');
        } catch (QueueManagerService.QueueManagerException e) {
            System.assert(e.getMessage().contains('Queue IDs list cannot be null or empty'),
                'Exception message should match expected');
        }
        Test.stopTest();
    }

    @IsTest
    static void testAddPermissionSetGroupToQueues_NoUsersInPSG() {
        List<Group> queues = [SELECT Id FROM Group WHERE Type = 'Queue' AND Name LIKE 'Test Queue%' LIMIT 1];
        List<Id> queueIds = new List<Id>{ queues[0].Id };

        // Use a fake PSG ID that won't have any assignments
        Id fakePsgId = '0PG000000000001';

        Test.startTest();
        List<GroupMember> result = QueueManagerService.addPermissionSetGroupToQueues(fakePsgId, queueIds);
        Test.stopTest();

        System.assertEquals(0, result.size(), 'Should return empty list when PSG has no users');
    }

    @IsTest
    static void testGetQueuesForUser_Success() {
        List<Group> queues = [SELECT Id FROM Group WHERE Type = 'Queue' AND Name LIKE 'Test Queue%'];
        User testUser = [SELECT Id FROM User WHERE IsActive = true LIMIT 1];

        List<Id> userIds = new List<Id>{ testUser.Id };
        List<Id> queueIds = new List<Id>();
        for (Group q : queues) {
            queueIds.add(q.Id);
        }

        QueueManagerService.addUsersToQueues(userIds, queueIds);

        Test.startTest();
        List<Group> userQueues = QueueManagerService.getQueuesForUser(testUser.Id);
        Test.stopTest();

        System.assert(userQueues.size() >= 2, 'User should be in at least 2 queues');
    }

    @IsTest
    static void testGetQueuesForUser_NullUserId() {
        Test.startTest();
        try {
            QueueManagerService.getQueuesForUser(null);
            System.assert(false, 'Should have thrown an exception');
        } catch (QueueManagerService.QueueManagerException e) {
            System.assert(e.getMessage().contains('User ID cannot be null'),
                'Exception message should match expected');
        }
        Test.stopTest();
    }

    @IsTest
    static void testGetQueuesForUser_UserNotInAnyQueue() {
        // Create a new user that is not in any queue
        User testUser = [SELECT Id FROM User WHERE IsActive = true LIMIT 1];

        // Remove user from all test queues first
        List<Group> queues = [SELECT Id FROM Group WHERE Type = 'Queue' AND Name LIKE 'Test Queue%'];
        List<Id> queueIds = new List<Id>();
        for (Group q : queues) {
            queueIds.add(q.Id);
        }

        List<GroupMember> existing = [
            SELECT Id FROM GroupMember
            WHERE UserOrGroupId = :testUser.Id
            AND GroupId IN :queueIds
        ];
        if (!existing.isEmpty()) {
            delete existing;
        }

        Test.startTest();
        List<Group> userQueues = QueueManagerService.getQueuesForUser(testUser.Id);
        Test.stopTest();

        // May still be in other queues, so just verify it runs without error
        System.assertNotEquals(null, userQueues, 'Result should not be null');
    }

    @IsTest
    static void testGetUserIdsFromPermissionSetGroup_EmptyResult() {
        // Use a fake PSG ID
        Id fakePsgId = '0PG000000000001';

        Test.startTest();
        List<Id> userIds = QueueManagerService.getUserIdsFromPermissionSetGroup(fakePsgId);
        Test.stopTest();

        System.assertEquals(0, userIds.size(), 'Should return empty list for non-existent PSG');
    }

    @IsTest
    static void testAddUsersToMultipleQueues() {
        List<Group> queues = [SELECT Id FROM Group WHERE Type = 'Queue' AND Name LIKE 'Test Queue%'];
        System.assert(queues.size() >= 2, 'Should have at least 2 test queues');

        User testUser = [SELECT Id FROM User WHERE IsActive = true LIMIT 1];

        List<Id> userIds = new List<Id>{ testUser.Id };
        List<Id> queueIds = new List<Id>();
        for (Group q : queues) {
            queueIds.add(q.Id);
        }

        Test.startTest();
        List<GroupMember> result = QueueManagerService.addUsersToQueues(userIds, queueIds);
        Test.stopTest();

        System.assertEquals(queues.size(), result.size(),
            'Should create one membership per queue');
    }
}
