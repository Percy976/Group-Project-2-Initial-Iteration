package com.marketplace.service;

import com.marketplace.dao.JdbcUserDAO;
import com.marketplace.model.User;
import java.sql.SQLException;
import java.util.Optional;

/** Validates profile information and persists changes to an existing account. */
public final class UserProfileService {
    private final JdbcUserDAO userDAO = new JdbcUserDAO();

    /** Possible outcomes of a profile update. */
    public enum Status { UPDATED, INVALID, EMAIL_IN_USE, NOT_FOUND }

    /** Carries the outcome and refreshed user on success. */
    public record Result(Status status, User user) {}

    /** Updates the account identified by the authenticated user's ID. */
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
            // Check whether another account uses this email.
            Optional<User> existingUser = userDAO.findByEmail(email);

            if (existingUser.isPresent()
                    && existingUser.get().getUserId()
                    != userId) {

                return new Result(Status.EMAIL_IN_USE, null);
            }

            // Load a fresh copy of the account.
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

            // Save the changes to MySQL.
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

    private static String trimmed(String value) {
        return value == null ? "" : value.trim();
    }
}
