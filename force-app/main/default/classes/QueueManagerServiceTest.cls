@IsTest
private class QueueManagerServiceTest {

    @TestSetup
    static void setup() {
        Group testQueue = new Group(
            Name = 'Test Queue',
            Type = 'Queue'
        );
        insert testQueue;
    }

    @IsTest
    static void testSearchUsersWithResults() {
        User currentUser = [SELECT Name FROM User WHERE Id = :UserInfo.getUserId()];
        String namePart = currentUser.Name.substring(0, 2);

        Test.startTest();
        List<User> results = QueueManagerService.searchUsers(namePart);
        Test.stopTest();

        System.assertNotEquals(0, results.size(), 'Should find at least the current user');
        for (User u : results) {
            System.assert(
                u.Name.containsIgnoreCase(namePart),
                'Each result Name should contain the search term'
            );
        }
    }

    @IsTest
    static void testSearchUsersBlankInput() {
        Test.startTest();
        List<User> results = QueueManagerService.searchUsers('');
        Test.stopTest();

        System.assertEquals(0, results.size(), 'Blank search should return empty list');
    }

    @IsTest
    static void testSearchUsersNullInput() {
        Test.startTest();
        List<User> results = QueueManagerService.searchUsers(null);
        Test.stopTest();

        System.assertEquals(0, results.size(), 'Null search should return empty list');
    }

    @IsTest
    static void testGetQueues() {
        Test.startTest();
        List<Group> queues = QueueManagerService.getQueues();
        Test.stopTest();

        System.assertNotEquals(0, queues.size(), 'Should return at least one queue');
        for (Group g : queues) {
            System.assertEquals('Queue', g.Type, 'All results should be queues');
        }
    }

    @IsTest
    static void testAddUsersToQueues() {
        Group testQueue = [SELECT Id FROM Group WHERE Name = 'Test Queue' AND Type = 'Queue' LIMIT 1];
        Id userId = UserInfo.getUserId();

        Test.startTest();
        QueueManagerService.addUsersToQueues(
            new List<Id>{ userId },
            new List<Id>{ testQueue.Id }
        );
        Test.stopTest();

        List<GroupMember> members = [
            SELECT Id FROM GroupMember
            WHERE UserOrGroupId = :userId AND GroupId = :testQueue.Id
        ];
        System.assertEquals(1, members.size(), 'Should have created one GroupMember');
    }

    @IsTest
    static void testRemoveUsersFromQueues() {
        Group testQueue = [SELECT Id FROM Group WHERE Name = 'Test Queue' AND Type = 'Queue' LIMIT 1];
        Id userId = UserInfo.getUserId();

        insert new GroupMember(GroupId = testQueue.Id, UserOrGroupId = userId);

        Test.startTest();
        QueueManagerService.removeUsersFromQueues(
            new List<Id>{ userId },
            new List<Id>{ testQueue.Id }
        );
        Test.stopTest();

        List<GroupMember> members = [
            SELECT Id FROM GroupMember
            WHERE UserOrGroupId = :userId AND GroupId = :testQueue.Id
        ];
        System.assertEquals(0, members.size(), 'GroupMember should have been removed');
    }

    @IsTest
    static void testGetPermissionSetGroups() {
        Test.startTest();
        List<PermissionSetGroup> groups = QueueManagerService.getPermissionSetGroups();
        Test.stopTest();

        System.assertNotEquals(null, groups, 'Should return a list (possibly empty)');
    }

    @IsTest
    static void testGetPermissionSetGroupComponents() {
        Test.startTest();
        List<PermissionSetGroupComponent> components =
            QueueManagerService.getPermissionSetGroupComponents(new List<Id>());
        Test.stopTest();

        System.assertEquals(0, components.size(), 'Empty input should return empty list');
    }
}
