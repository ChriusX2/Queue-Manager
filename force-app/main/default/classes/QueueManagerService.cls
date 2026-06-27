public with sharing class QueueManagerService {

    @AuraEnabled(cacheable=true)
    public static List<User> searchUsers(String searchTerm) {
        if (String.isBlank(searchTerm)) {
            return new List<User>();
        }
        String term = '%' + String.escapeSingleQuotes(searchTerm) + '%';
        return [
            SELECT Id, Name, FederationIdentifier
            FROM User
            WHERE Name LIKE :term
        ];
    }

    @AuraEnabled(cacheable=true)
    public static List<Group> getQueues() {
        return [
            SELECT Id, Name
            FROM Group
            WHERE Type = 'Queue'
        ];
    }

    @AuraEnabled
    public static void addUsersToQueues(List<Id> userIds, List<Id> queueIds) {
        List<GroupMember> members = new List<GroupMember>();
        for (Id userId : userIds) {
            for (Id queueId : queueIds) {
                members.add(new GroupMember(
                    GroupId = queueId,
                    UserOrGroupId = userId
                ));
            }
        }
        insert members;
    }

    @AuraEnabled
    public static void removeUsersFromQueues(List<Id> userIds, List<Id> queueIds) {
        List<GroupMember> members = [
            SELECT Id
            FROM GroupMember
            WHERE UserOrGroupId IN :userIds
            AND GroupId IN :queueIds
        ];
        delete members;
    }

    @AuraEnabled(cacheable=true)
    public static List<PermissionSetGroup> getPermissionSetGroups() {
        return [
            SELECT Id, DeveloperName, MasterLabel, Description
            FROM PermissionSetGroup
        ];
    }

    @AuraEnabled(cacheable=true)
    public static List<PermissionSetGroupComponent> getPermissionSetGroupComponents(List<Id> psgIds) {
        return [
            SELECT Id, PermissionSetGroupId, PermissionSetId
            FROM PermissionSetGroupComponent
            WHERE PermissionSetGroupId IN :psgIds
        ];
    }
}
