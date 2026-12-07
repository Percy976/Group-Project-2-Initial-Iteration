package com.marketplace.service;

import com.marketplace.dao.JdbcServiceRequestDAO;
import java.sql.SQLException;
import java.util.Set;

/** Validates service requests and coordinates permitted status changes. */
public final class ServiceRequestService {
    private final JdbcServiceRequestDAO dao = new JdbcServiceRequestDAO();
    private static final Set<String> ACTIONS = Set.of("accept", "decline", "complete", "cancel");

    /** Returns whether the action represents a supported status transition. */
    public boolean isStatusAction(String action) {
        return action != null && ACTIONS.contains(action);
    }

    /** Submits a validated request for an available listing. */
    public boolean create(int listingId, int customerId, String message) throws SQLException {
        return dao.create(listingId, customerId, validateMessage(message));
    }

    /** Updates status subject to the DAO's ownership and transition checks. */
    public boolean updateStatus(int requestId, int userId, String action,
                                String providerResponse) throws SQLException {
        if (!isStatusAction(action)) throw new IllegalArgumentException("Invalid action");
        return dao.updateStatus(requestId, userId, action, validateResponse(providerResponse));
    }

    /** Normalizes and validates a customer message. */
    static String validateMessage(String message) {
        if (message == null || message.isBlank() || message.trim().length() > 2000) {
            throw new IllegalArgumentException("Invalid request message");
        }
        return message.trim();
    }

    /** Normalizes and validates an optional provider response. */
    static String validateResponse(String response) {
        String cleaned = response == null ? "" : response.trim();
        if (cleaned.length() > 2000) throw new IllegalArgumentException("Invalid response");
        return cleaned;
    }
}
