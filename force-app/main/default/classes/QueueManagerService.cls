/**
 * Service class for managing queue membership operations.
 * Provides methods to add/remove users and permission set groups from queues.
 */
public with sharing class QueueManagerService {

    public class QueueManagerException extends Exception {}

    /**
     * Adds a list of users to one or more queues.
     * @param userIds List of User IDs to add
     * @param queueIds List of Queue (Group) IDs to add users to
     * @return List of created GroupMember records
     */
    public static List<GroupMember> addUsersToQueues(List<Id> userIds, List<Id> queueIds) {
        if (userIds == null || userIds.isEmpty()) {
            throw new QueueManagerException('User IDs list cannot be null or empty.');
        }
        if (queueIds == null || queueIds.isEmpty()) {
            throw new QueueManagerException('Queue IDs list cannot be null or empty.');
        }

        Set<String> existingMemberships = getExistingMemberships(userIds, queueIds);

        List<GroupMember> membersToInsert = new List<GroupMember>();
        for (Id userId : userIds) {
            for (Id queueId : queueIds) {
                String key = String.valueOf(userId) + '_' + String.valueOf(queueId);
                if (!existingMemberships.contains(key)) {
                    GroupMember gm = new GroupMember();
                    gm.UserOrGroupId = userId;
                    gm.GroupId = queueId;
                    membersToInsert.add(gm);
                }
            }
        }

        if (!membersToInsert.isEmpty()) {
            insert membersToInsert;
        }
        return membersToInsert;
    }

    /**
     * Removes users from specified queues.
     * @param userIds List of User IDs to remove
     * @param queueIds List of Queue (Group) IDs to remove users from
     * @return Number of records deleted
     */
    public static Integer removeUsersFromQueues(List<Id> userIds, List<Id> queueIds) {
        if (userIds == null || userIds.isEmpty()) {
            throw new QueueManagerException('User IDs list cannot be null or empty.');
        }
        if (queueIds == null || queueIds.isEmpty()) {
            throw new QueueManagerException('Queue IDs list cannot be null or empty.');
        }

        List<GroupMember> membersToDelete = [
            SELECT Id
            FROM GroupMember
            WHERE UserOrGroupId IN :userIds
            AND GroupId IN :queueIds
        ];

        Integer count = membersToDelete.size();
        if (!membersToDelete.isEmpty()) {
            delete membersToDelete;
        }
        return count;
    }

    /**
     * Adds members of a permission set group to specified queues.
     * @param permissionSetGroupId The ID of the Permission Set Group
     * @param queueIds List of Queue (Group) IDs to add users to
     * @return List of created GroupMember records
     */
    public static List<GroupMember> addPermissionSetGroupToQueues(Id permissionSetGroupId, List<Id> queueIds) {
        if (permissionSetGroupId == null) {
            throw new QueueManagerException('Permission Set Group ID cannot be null.');
        }
        if (queueIds == null || queueIds.isEmpty()) {
            throw new QueueManagerException('Queue IDs list cannot be null or empty.');
        }

        List<Id> userIds = getUserIdsFromPermissionSetGroup(permissionSetGroupId);
        if (userIds.isEmpty()) {
            return new List<GroupMember>();
        }
        return addUsersToQueues(userIds, queueIds);
    }

    /**
     * Gets User IDs that are assigned to a given Permission Set Group.
     * @param permissionSetGroupId The Permission Set Group ID
     * @return List of User IDs
     */
    public static List<Id> getUserIdsFromPermissionSetGroup(Id permissionSetGroupId) {
        List<Id> userIds = new List<Id>();

        List<PermissionSetAssignment> assignments = [
            SELECT AssigneeId
            FROM PermissionSetAssignment
            WHERE PermissionSetGroupId = :permissionSetGroupId
        ];

        Set<Id> uniqueUserIds = new Set<Id>();
        for (PermissionSetAssignment psa : assignments) {
            uniqueUserIds.add(psa.AssigneeId);
        }
        userIds.addAll(uniqueUserIds);
        return userIds;
    }

    /**
     * Gets the list of queues a user belongs to.
     * @param userId The User ID
     * @return List of Group records representing queues
     */
    public static List<Group> getQueuesForUser(Id userId) {
        if (userId == null) {
            throw new QueueManagerException('User ID cannot be null.');
        }

        List<GroupMember> memberships = [
            SELECT GroupId, Group.Name, Group.Type
            FROM GroupMember
            WHERE UserOrGroupId = :userId
            AND Group.Type = 'Queue'
        ];

        List<Group> queues = new List<Group>();
        for (GroupMember gm : memberships) {
            queues.add(gm.Group);
        }
        return queues;
    }

    /**
     * Gets existing membership keys to prevent duplicates.
     */
    private static Set<String> getExistingMemberships(List<Id> userIds, List<Id> queueIds) {
        Set<String> existingKeys = new Set<String>();
        List<GroupMember> existing = [
            SELECT UserOrGroupId, GroupId
            FROM GroupMember
            WHERE UserOrGroupId IN :userIds
            AND GroupId IN :queueIds
        ];
        for (GroupMember gm : existing) {
            existingKeys.add(String.valueOf(gm.UserOrGroupId) + '_' + String.valueOf(gm.GroupId));
        }
        return existingKeys;
    }
}
