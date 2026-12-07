package com.marketplace.service;

import com.marketplace.dao.JdbcServiceRequestDAO;
import java.sql.SQLException;
import java.util.Set;

/**
 * Validates service request submissions and coordinates request status changes.
 */
public final class ServiceRequestService {
    private final JdbcServiceRequestDAO dao = new JdbcServiceRequestDAO();
    private static final Set<String> ACTIONS = Set.of("accept", "decline", "complete", "cancel");

    /**
     * Checks whether an action is supported for a status change.
     * @param action the requested status action
     * @return true if the action is accept, decline, complete or cancel; false otherwise
     */
    public boolean isStatusAction(String action) {
        return action != null && ACTIONS.contains(action);
    }

    /**
     * Submits a validated request for an active listing owned by another user.
     * @param listingId the identifier of the service listing
     * @param customerId the identifier of the customer
     * @param message the submitted customer message
     * @return true if the request was created; false otherwise
     * @throws IllegalArgumentException if the supplied input is invalid
     * @throws SQLException if the database operation fails
     */
    public boolean create(int listingId, int customerId, String message) throws SQLException {
        return dao.create(listingId, customerId, validateMessage(message));
    }

    /**
     * Updates a request subject to ownership and permitted status transitions.
     * @param requestId the identifier of the service request
     * @param userId the identifier of the authenticated user
     * @param action the requested status action
     * @param providerResponse the optional response from the provider
     * @return true if the status was updated; false otherwise
     * @throws IllegalArgumentException if the action is unsupported or the response exceeds the length limit
     * @throws SQLException if the database operation fails
     */
    public boolean updateStatus(int requestId, int userId, String action,
                                String providerResponse) throws SQLException {
        if (!isStatusAction(action)) throw new IllegalArgumentException("Invalid action");
        return dao.updateStatus(requestId, userId, action, validateResponse(providerResponse));
    }

    /**
     * Validates and trims a customer request message.
     * @param message the submitted message
     * @return the trimmed message
     * @throws IllegalArgumentException if the message is missing, blank or longer than 2000 characters after trimming
     */
    static String validateMessage(String message) {
        if (message == null || message.isBlank() || message.trim().length() > 2000) {
            throw new IllegalArgumentException("Invalid request message");
        }
        return message.trim();
    }

    /**
     * Normalizes an optional provider response and validates its length.
     * @param response the submitted response
     * @return the trimmed response, or an empty string if null
     * @throws IllegalArgumentException if the trimmed response exceeds 2000 characters
     */
    static String validateResponse(String response) {
        String cleaned = response == null ? "" : response.trim();
        if (cleaned.length() > 2000) throw new IllegalArgumentException("Invalid response");
        return cleaned;
    }
}
