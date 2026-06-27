/**
 * Service class for user search operations.
 * Provides methods to search users by various criteria.
 */
public with sharing class UserSearchService {

    public class UserSearchException extends Exception {}

    /**
     * Searches for users whose Name contains the given search term.
     * @param searchTerm The text to search for within user names
     * @return List of matching User records
     */
    public static List<User> searchUsersByName(String searchTerm) {
        if (String.isBlank(searchTerm)) {
            throw new UserSearchException('Search term cannot be blank.');
        }

        String sanitized = sanitizeSearchTerm(searchTerm);
        String likePattern = '%' + sanitized + '%';

        return [
            SELECT Id, Name, FederationIdentifier, Email, Username, IsActive
            FROM User
            WHERE Name LIKE :likePattern
            AND IsActive = true
            ORDER BY Name ASC
            LIMIT 200
        ];
    }

    /**
     * Searches for users by Federation Identifier.
     * @param federationId The federation identifier to match
     * @return List of matching User records
     */
    public static List<User> searchUsersByFederationId(String federationId) {
        if (String.isBlank(federationId)) {
            throw new UserSearchException('Federation ID cannot be blank.');
        }

        String sanitized = sanitizeSearchTerm(federationId);
        String likePattern = '%' + sanitized + '%';

        return [
            SELECT Id, Name, FederationIdentifier, Email, Username, IsActive
            FROM User
            WHERE FederationIdentifier LIKE :likePattern
            AND IsActive = true
            ORDER BY Name ASC
            LIMIT 200
        ];
    }

    /**
     * Gets users by a list of IDs.
     * @param userIds Set of User IDs to retrieve
     * @return List of User records
     */
    public static List<User> getUsersByIds(Set<Id> userIds) {
        if (userIds == null || userIds.isEmpty()) {
            throw new UserSearchException('User IDs set cannot be null or empty.');
        }

        return [
            SELECT Id, Name, FederationIdentifier, Email, Username, IsActive
            FROM User
            WHERE Id IN :userIds
            ORDER BY Name ASC
        ];
    }

    /**
     * Gets all active users in the org (with limit for safety).
     * @return List of active User records
     */
    public static List<User> getActiveUsers() {
        return [
            SELECT Id, Name, FederationIdentifier, Email, Username, IsActive
            FROM User
            WHERE IsActive = true
            ORDER BY Name ASC
            LIMIT 1000
        ];
    }

    /**
     * Validates whether a list of User IDs exist and are active.
     * @param userIds List of User IDs to validate
     * @return Map of User ID to whether the user is valid (exists and active)
     */
    public static Map<Id, Boolean> validateUserIds(List<Id> userIds) {
        if (userIds == null || userIds.isEmpty()) {
            throw new UserSearchException('User IDs list cannot be null or empty.');
        }

        Map<Id, Boolean> validationResults = new Map<Id, Boolean>();
        for (Id uid : userIds) {
            validationResults.put(uid, false);
        }

        List<User> activeUsers = [
            SELECT Id
            FROM User
            WHERE Id IN :userIds
            AND IsActive = true
        ];

        for (User u : activeUsers) {
            validationResults.put(u.Id, true);
        }
        return validationResults;
    }

    /**
     * Sanitizes search input to prevent SOQL injection.
     * @param input The raw search input
     * @return Sanitized string safe for LIKE queries
     */
    @TestVisible
    private static String sanitizeSearchTerm(String input) {
        if (input == null) {
            return '';
        }
        return String.escapeSingleQuotes(input.trim());
    }
}
