package com.marketplace.service;

import com.marketplace.dao.ManageListingDAO;
import com.marketplace.service.pricing.ListingPriceValidator;
import java.math.BigDecimal;
import java.sql.SQLException;

/**
 * Handles validation and management of existing service listings.
 */
public final class ListingManagementService {
    private final ManageListingDAO dao = new ManageListingDAO();
    private final ListingPriceValidator priceValidator = new ListingPriceValidator();

    /**
     * Validates listing details and updates a listing owned by the user.
     * @param listingId the identifier of the service listing
     * @param userId the identifier of the authenticated user
     * @param title the submitted title
     * @param description the submitted description
     * @param category the submitted service category
     * @param priceType the selected pricing type
     * @param rawPrice the submitted price text
     * @return true if the listing was updated; false otherwise
     * @throws IllegalArgumentException if the supplied input is invalid
     * @throws SQLException if the database operation fails
     */
    public boolean update(int listingId, int userId, String title, String description,
                          String category, String priceType, String rawPrice) throws SQLException {
        title = required(title, 150);
        description = required(description, 10000);
        category = required(category, 100);
        BigDecimal price = priceValidator.validate(priceType, rawPrice);
        return dao.update(listingId, userId, title, description, category, price, priceType.trim());
    }

    /**
     * Activates or deactivates a listing owned by the user.
     * @param listingId the identifier of the service listing
     * @param userId the identifier of the authenticated user
     * @param active true to activate the listing; false to deactivate it
     * @return true if the status was updated; false otherwise
     * @throws SQLException if the database operation fails
     */
    public boolean setActive(int listingId, int userId, boolean active) throws SQLException {
        return dao.setActive(listingId, userId, active);
    }

    /**
     * Validates required text and removes surrounding whitespace.
     * @param value the submitted text
     * @param maxLength the maximum permitted length after trimming
     * @return the trimmed text
     * @throws IllegalArgumentException if the text is missing, blank or exceeds the maximum length
     */
    static String required(String value, int maxLength) {
        if (value == null || value.isBlank() || value.trim().length() > maxLength) {
            throw new IllegalArgumentException("Complete all required fields within their length limits.");
        }
        return value.trim();
    }
}
