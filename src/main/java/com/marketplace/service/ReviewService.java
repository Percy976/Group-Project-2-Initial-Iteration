package com.marketplace.service;

import com.marketplace.dao.JdbcReviewDAO;
import java.sql.SQLException;

/** Encapsulates review validation and persistence operations. */
public final class ReviewService {
    private final JdbcReviewDAO dao = new JdbcReviewDAO();

    /** Creates a review if the customer has an eligible completed request. */
    public boolean create(int listingId, int customerId, String title,
                          String description, int rating) throws SQLException {
        validate(title, description, rating);
        return dao.createForEligibleRequest(listingId, customerId,
                title.trim(), description.trim(), rating);
    }

    /** Updates a review belonging to the customer. */
    public boolean update(int reviewId, int listingId, int customerId,
                          String title, String description, int rating) throws SQLException {
        validate(title, description, rating);
        return dao.update(reviewId, listingId, customerId,
                title.trim(), description.trim(), rating);
    }

    /** Deletes a review belonging to the customer. */
    public boolean delete(int reviewId, int listingId, int customerId) throws SQLException {
        return dao.delete(reviewId, listingId, customerId);
    }

    /** Validates review content before persistence. */
    static void validate(String title, String description, int rating) {
        if (rating < 1 || rating > 5 || title == null || description == null) {
            throw new IllegalArgumentException("Invalid review fields");
        }
        if (title.trim().isEmpty() || title.trim().length() > 150
                || description.trim().isEmpty()) {
            throw new IllegalArgumentException("Invalid review length");
        }
    }
}
