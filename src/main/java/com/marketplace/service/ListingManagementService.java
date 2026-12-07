package com.marketplace.service;

import com.marketplace.dao.ManageListingDAO;
import com.marketplace.service.pricing.ListingPriceValidator;
import java.math.BigDecimal;
import java.sql.SQLException;

/** Encapsulates listing edit validation and activation operations. */
public final class ListingManagementService {
    private final ManageListingDAO dao = new ManageListingDAO();
    private final ListingPriceValidator priceValidator = new ListingPriceValidator();

    /** Validates and updates a listing owned by the user. */
    public boolean update(int listingId, int userId, String title, String description,
                          String category, String priceType, String rawPrice) throws SQLException {
        title = required(title, 150);
        description = required(description, 10000);
        category = required(category, 100);
        BigDecimal price = priceValidator.validate(priceType, rawPrice);
        return dao.update(listingId, userId, title, description, category, price, priceType.trim());
    }

    /** Changes the active status of an owned listing. */
    public boolean setActive(int listingId, int userId, boolean active) throws SQLException {
        return dao.setActive(listingId, userId, active);
    }

    /** Validates required text and normalizes surrounding whitespace. */
    static String required(String value, int maxLength) {
        if (value == null || value.isBlank() || value.trim().length() > maxLength) {
            throw new IllegalArgumentException("Complete all required fields within their length limits.");
        }
        return value.trim();
    }
}
