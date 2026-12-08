package com.marketplace.service;

import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.security.NoSuchAlgorithmException;
import java.security.SecureRandom;
import java.sql.SQLException;
import java.util.HexFormat;
import java.util.Locale;
import java.util.Objects;
import java.util.Optional;

import com.marketplace.dao.EmailVerificationDAO;
import com.marketplace.dao.JdbcUserDAO;
import com.marketplace.dao.UserDAO;
import com.marketplace.model.User;

import jakarta.mail.MessagingException;

/**
 * Handles verification token generation, email delivery, and validation.
 * Raw tokens are sent by email; only SHA-256 hashes are stored.
 */
public class EmailVerificationService {

    private final EmailVerificationDAO verificationDAO;
    private final UserDAO userDAO;
    private final EmailService emailService;
    private final SecureRandom random = new SecureRandom();

    public EmailVerificationService() {
        this(
                new EmailVerificationDAO(),
                new JdbcUserDAO(),
                new EmailService());
    }

    public EmailVerificationService(
            EmailVerificationDAO verificationDAO,
            UserDAO userDAO,
            EmailService emailService) {

        this.verificationDAO =
                Objects.requireNonNull(verificationDAO);
        this.userDAO = Objects.requireNonNull(userDAO);
        this.emailService = Objects.requireNonNull(emailService);
    }

    /**
     * Sends verification to the email stored for this account.
     * A replacement token invalidates the previous link.
     */
    public void sendVerification(int userId)
            throws SQLException, MessagingException {

        Optional<User> result = userDAO.findById(userId);

        if (result.isEmpty()) {
            throw new IllegalArgumentException(
                    "The account could not be found.");
        }

        User user = result.get();

        if (user.isEmailVerified()) {
            return;
        }

        byte[] tokenBytes = new byte[32];
        random.nextBytes(tokenBytes);

        String token = HexFormat.of().formatHex(tokenBytes);

        verificationDAO.saveToken(userId, hashToken(token));

        emailService.sendEmailVerification(
                user.getEmail(),
                user.getFirstName(),
                token);
    }

    /**
     * Requests another verification email.
     * Callers should show the same response for unknown or verified accounts.
     */
    public void resendVerification(String email)
            throws SQLException, MessagingException {

        if (email == null || email.isBlank()
                || email.length() > 255) {
            return;
        }

        String cleanedEmail =
                email.trim().toLowerCase(Locale.ROOT);

        Optional<User> result =
                userDAO.findByEmail(cleanedEmail);

        if (result.isPresent()
                && !result.get().isEmailVerified()) {
            sendVerification(result.get().getUserId());
        }
    }

    /**
     * Rejects malformed tokens before accessing the database.
     * The DAO checks expiry and consumes valid tokens atomically.
     */
    public boolean verify(String token) throws SQLException {

        if (token == null || !token.matches("[0-9a-f]{64}")) {
            return false;
        }

        return verificationDAO.verifyToken(hashToken(token));
    }

    private static String hashToken(String token) {
        try {
            MessageDigest digest =
                    MessageDigest.getInstance("SHA-256");

            byte[] hash = digest.digest(
                    token.getBytes(StandardCharsets.UTF_8));

            return HexFormat.of().formatHex(hash);

        } catch (NoSuchAlgorithmException e) {
            throw new IllegalStateException(
                    "SHA-256 is unavailable.", e);
        }
    }
}