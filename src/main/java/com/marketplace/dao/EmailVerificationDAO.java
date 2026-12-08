package com.marketplace.dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;

import com.marketplace.util.DatabaseConnection;

/**
 * Stores verification token hashes and verifies accounts using JDBC.
 */
public class EmailVerificationDAO {

    /**
     * Replaces any previous token for this user.
     * The account remains unverified until the link is used.
     */
    public void saveToken(int userId, String tokenHash)
            throws SQLException {

        String sql = """
                INSERT INTO email_verification_tokens
                    (user_id, token_hash, expires_at)
                VALUES (?, ?, DATE_ADD(NOW(), INTERVAL 30 MINUTE))
                ON DUPLICATE KEY UPDATE
                    token_hash = VALUES(token_hash),
                    expires_at = VALUES(expires_at),
                    created_at = CURRENT_TIMESTAMP
                """;

        try (Connection connection = DatabaseConnection.getConnection();
             PreparedStatement statement =
                     connection.prepareStatement(sql)) {

            statement.setInt(1, userId);
            statement.setString(2, tokenHash);
            statement.executeUpdate();
        }
    }

    /**
     * Verifies an account and consumes its token in one transaction.
     * Expired, unknown, and previously consumed tokens are rejected.
     */
    public boolean verifyToken(String tokenHash) throws SQLException {

        String findToken = """
                SELECT user_id
                FROM email_verification_tokens
                WHERE token_hash = ?
                  AND expires_at > NOW()
                FOR UPDATE
                """;

        String verifyUser = """
                UPDATE users
                SET email_verified = TRUE
                WHERE user_id = ?
                  AND email_verified = FALSE
                """;

        String deleteToken = """
                DELETE FROM email_verification_tokens
                WHERE user_id = ?
                """;

        try (Connection connection = DatabaseConnection.getConnection()) {
            connection.setAutoCommit(false);

            try {
                int userId;

                try (PreparedStatement statement =
                             connection.prepareStatement(findToken)) {

                    statement.setString(1, tokenHash);

                    try (ResultSet result = statement.executeQuery()) {
                        if (!result.next()) {
                            connection.rollback();
                            return false;
                        }

                        userId = result.getInt("user_id");
                    }
                }

                boolean verified;

                try (PreparedStatement statement =
                             connection.prepareStatement(verifyUser)) {

                    statement.setInt(1, userId);
                    verified = statement.executeUpdate() == 1;
                }

                try (PreparedStatement statement =
                             connection.prepareStatement(deleteToken)) {

                    statement.setInt(1, userId);
                    statement.executeUpdate();
                }

                connection.commit();
                return verified;

            } catch (SQLException e) {
                try {
                    connection.rollback();
                } catch (SQLException rollbackError) {
                    e.addSuppressed(rollbackError);
                }

                throw e;
            }
        }
    }
}