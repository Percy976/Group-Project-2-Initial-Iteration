package com.marketplace.service;

import com.marketplace.dao.JdbcUserDAO;
import com.marketplace.model.User;
import java.sql.SQLException;
import java.util.Optional;

/**
 * Validates account profile information and coordinates updates to existing accounts.
 */
public final class UserProfileService {
    private final JdbcUserDAO userDAO = new JdbcUserDAO();

    /**
     * Represents the possible outcomes of an account profile update.
     */
    public enum Status {
        /** The profile was updated successfully. */
        UPDATED,
        /** The submitted profile information failed validation. */
        INVALID,
        /** The submitted email address belongs to another account. */
        EMAIL_IN_USE,
        /** The account could not be found. */
        NOT_FOUND
    }

    /**
     * Represents the outcome of an account profile update.
     * @param status the outcome of the update
     * @param user the updated user if successful; null otherwise
     */
    public record Result(Status status, User user) {}

    /**
     * Validates and updates the profile of the authenticated user.
     * @param userId the identifier of the authenticated user
     * @param firstName the submitted first name
     * @param lastName the submitted last name
     * @param email the submitted email address
     * @param phone the optional phone number
     * @param bio the optional profile biography
     * @return the outcome of the update and the refreshed user on success
     * @throws SQLException if the database operation fails
     */
    public Result update(int userId, String firstName, String lastName, String email,
                         String phone, String bio) throws SQLException {
        firstName = trimmed(firstName);
        lastName = trimmed(lastName);
        email = trimmed(email);
        phone = trimmed(phone);
        bio = trimmed(bio);
        if (firstName.isEmpty() || firstName.length() > 100
                || lastName.isEmpty() || lastName.length() > 100
                || email.isEmpty() || email.length() > 255
                || !email.matches("^[^\\s@]+@[^\\s@]+\\.[^\\s@]+$")
                || phone.length() > 30
                || bio.length() > 2000) {

            return new Result(Status.INVALID, null);
        }
        try {
            Optional<User> existingUser = userDAO.findByEmail(email);

            if (existingUser.isPresent()
                    && existingUser.get().getUserId()
                    != userId) {

                return new Result(Status.EMAIL_IN_USE, null);
            }

            Optional<User> result =
                    userDAO.findById(userId);

            if (result.isEmpty()) {
                return new Result(Status.NOT_FOUND, null);
            }

            User updatedUser = result.get();

            updatedUser.setFirstName(firstName);
            updatedUser.setLastName(lastName);
            updatedUser.setEmail(email);
            updatedUser.setPhoneNumber(
                    phone.isEmpty() ? null : phone
            );
            updatedUser.setBio(bio);

            if (!userDAO.updateProfile(updatedUser)) {
                throw new SQLException(
                        "Profile update did not affect a user record."
                );
            }

            return new Result(Status.UPDATED, updatedUser);
        } catch (SQLException e) {
            if (e.getErrorCode() == 1062) return new Result(Status.EMAIL_IN_USE, null);
            throw e;
        }
    }

    /**
     * Normalizes optional text input.
     * @param value the submitted text
     * @return the trimmed text, or an empty string if null
     */
    private static String trimmed(String value) {
        return value == null ? "" : value.trim();
    }
}
