package com.marketplace.service;

import com.marketplace.dao.JdbcReviewDAO;
import java.sql.SQLException;

/**
 * Handles review validation and coordinates review creation, updates and deletion.
 */
public final class ReviewService {
    private final JdbcReviewDAO dao = new JdbcReviewDAO();

    /**
     * Creates a review for an eligible, unreviewed completed service request.
     * @param listingId the identifier of the service listing
     * @param customerId the identifier of the customer
     * @param title the submitted title
     * @param description the submitted description
     * @param rating the rating from 1 to 5
     * @return true if a review was created; false if no eligible request was found
     * @throws IllegalArgumentException if the supplied input is invalid
     * @throws SQLException if the database operation fails
     */
    public boolean create(int listingId, int customerId, String title,
                          String description, int rating) throws SQLException {
        validate(title, description, rating);
        return dao.createForEligibleRequest(listingId, customerId,
                title.trim(), description.trim(), rating);
    }

    /**
     * Validates and updates a review belonging to the customer and listing.
     * @param reviewId the identifier of the review
     * @param listingId the identifier of the service listing
     * @param customerId the identifier of the customer
     * @param title the submitted title
     * @param description the submitted description
     * @param rating the rating from 1 to 5
     * @return true if the review was updated; false otherwise
     * @throws IllegalArgumentException if the supplied input is invalid
     * @throws SQLException if the database operation fails
     */
    public boolean update(int reviewId, int listingId, int customerId,
                          String title, String description, int rating) throws SQLException {
        validate(title, description, rating);
        return dao.update(reviewId, listingId, customerId,
                title.trim(), description.trim(), rating);
    }

    /**
     * Deletes a review belonging to the specified customer and listing.
     * @param reviewId the identifier of the review
     * @param listingId the identifier of the service listing
     * @param customerId the identifier of the customer
     * @return true if the review was deleted; false otherwise
     * @throws SQLException if the database operation fails
     */
    public boolean delete(int reviewId, int listingId, int customerId) throws SQLException {
        return dao.delete(reviewId, listingId, customerId);
    }

    /**
     * Validates the title, description and rating of a review.
     * @param title the submitted title
     * @param description the submitted description
     * @param rating the rating from 1 to 5
     * @throws IllegalArgumentException if the rating is outside 1 to 5, the title or description is missing or blank, or the trimmed title exceeds 150 characters
     */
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
