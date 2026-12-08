package com.marketplace.service;

import static org.junit.jupiter.api.Assertions.*;

import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.sql.SQLException;
import java.util.HexFormat;
import java.util.Optional;

import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;

import com.marketplace.dao.EmailVerificationDAO;
import com.marketplace.dao.JdbcUserDAO;
import com.marketplace.model.User;

import jakarta.mail.MessagingException;

class EmailVerificationServiceTest {

    private RecordingVerificationDAO verificationDAO;
    private RecordingUserDAO userDAO;
    private RecordingEmailService emailService;
    private EmailVerificationService service;

    @BeforeEach
    void setUp() {
        verificationDAO = new RecordingVerificationDAO();
        userDAO = new RecordingUserDAO();
        emailService = new RecordingEmailService();

        service = new EmailVerificationService(
                verificationDAO, userDAO, emailService);
    }

    @Test
    void sendsTokenButStoresOnlyItsHash() throws Exception {
        service.sendVerification(7);

        assertEquals(7, verificationDAO.savedUserId);
        assertEquals("customer@example.test", emailService.recipient);
        assertTrue(emailService.token.matches("[0-9a-f]{64}"));

        String expectedHash = HexFormat.of().formatHex(
                MessageDigest.getInstance("SHA-256").digest(
                        emailService.token.getBytes(
                                StandardCharsets.UTF_8)));

        assertEquals(expectedHash, verificationDAO.savedHash);
        assertNotEquals(emailService.token, verificationDAO.savedHash);
    }

    @Test
    void verifiedAccountDoesNotReceiveAnotherToken() throws Exception {
        userDAO.user.setEmailVerified(true);

        service.sendVerification(7);

        assertEquals(0, verificationDAO.saves);
        assertEquals(0, emailService.sends);
    }

    @Test
    void missingAccountIsRejected() {
        userDAO.exists = false;

        assertThrows(IllegalArgumentException.class,
                () -> service.sendVerification(7));

        assertEquals(0, verificationDAO.saves);
    }

    @Test
    void malformedTokensNeverReachDatabase() throws Exception {
        for (String token : new String[] {
                null, "", "invalid", "a".repeat(63),
                "a".repeat(65), "G".repeat(64) }) {
            assertFalse(service.verify(token));
        }

        assertEquals(0, verificationDAO.checks);
    }

    @Test
    void validTokenIsHashedBeforeChecking() throws Exception {
        verificationDAO.accept = true;
        String token = "a".repeat(64);

        assertTrue(service.verify(token));

        String expectedHash = HexFormat.of().formatHex(
                MessageDigest.getInstance("SHA-256").digest(
                        token.getBytes(StandardCharsets.UTF_8)));

        assertEquals(expectedHash, verificationDAO.checkedHash);
        assertEquals(1, verificationDAO.checks);
    }

    @Test
    void databaseRejectionIsReturned() throws Exception {
        verificationDAO.accept = false;

        assertFalse(service.verify("a".repeat(64)));
    }

    @Test
    void databaseFailureIsPropagated() {
        verificationDAO.fail = true;

        assertThrows(SQLException.class,
                () -> service.verify("a".repeat(64)));
    }

    @Test
    void resendNormalizesEmail() throws Exception {
        service.resendVerification("  CUSTOMER@EXAMPLE.TEST  ");

        assertEquals("customer@example.test", userDAO.lookupEmail);
        assertEquals(1, emailService.sends);
    }

    @Test
    void unknownEmailDoesNotSendAnything() throws Exception {
        userDAO.exists = false;

        service.resendVerification("unknown@example.test");

        assertEquals(0, verificationDAO.saves);
        assertEquals(0, emailService.sends);
    }

    @Test
    void emailFailureIsPropagatedForRecovery() {
        emailService.fail = true;

        assertThrows(MessagingException.class,
                () -> service.sendVerification(7));

        assertEquals(1, verificationDAO.saves);
    }

    private static class RecordingVerificationDAO
            extends EmailVerificationDAO {

        int savedUserId;
        int saves;
        int checks;
        String savedHash;
        String checkedHash;
        boolean accept;
        boolean fail;

        @Override
        public void saveToken(int userId, String hash) {
            savedUserId = userId;
            savedHash = hash;
            saves++;
        }

        @Override
        public boolean verifyToken(String hash) throws SQLException {
            checks++;
            checkedHash = hash;

            if (fail) {
                throw new SQLException("Simulated database failure");
            }

            return accept;
        }
    }

    private static class RecordingUserDAO extends JdbcUserDAO {

        final User user = new User();
        boolean exists = true;
        String lookupEmail;

        RecordingUserDAO() {
            user.setUserId(7);
            user.setEmail("customer@example.test");
            user.setFirstName("Customer");
            user.setEmailVerified(false);
        }

        @Override
        public Optional<User> findById(int id) {
            return exists ? Optional.of(user) : Optional.empty();
        }

        @Override
        public Optional<User> findByEmail(String email) {
            lookupEmail = email;
            return exists ? Optional.of(user) : Optional.empty();
        }
    }

    private static class RecordingEmailService extends EmailService {

        String recipient;
        String token;
        int sends;
        boolean fail;

        @Override
        public void sendEmailVerification(
                String email, String name, String rawToken)
                throws MessagingException {

            if (fail) {
                throw new MessagingException("Simulated SMTP failure");
            }

            recipient = email;
            token = rawToken;
            sends++;
        }
    }
}