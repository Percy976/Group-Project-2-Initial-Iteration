package com.marketplace.service;

import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;
import java.util.Properties;

import jakarta.mail.Authenticator;
import jakarta.mail.Message;
import jakarta.mail.MessagingException;
import jakarta.mail.PasswordAuthentication;
import jakarta.mail.Session;
import jakarta.mail.Transport;
import jakarta.mail.internet.InternetAddress;
import jakarta.mail.internet.MimeMessage;

/**
 * Sends marketplace emails through SMTP.
 * Defaults to local Mailpit for development.
 */
public class EmailService {

    public void sendEmailVerification(
            String recipientEmail, String firstName, String token)
            throws MessagingException {

        String verificationLink = baseUrl()
                + "/verify-email?token="
                + URLEncoder.encode(token, StandardCharsets.UTF_8);

        String greeting = firstName == null || firstName.isBlank()
                ? "Hello" : "Hello " + firstName.trim();

        sendTextEmail(
                recipientEmail,
                "Verify Your Local Services Marketplace Email",
                greeting + ",\n\n"
                        + "Please verify your email address to activate "
                        + "your Local Services Marketplace account.\n\n"
                        + "Open this link:\n"
                        + verificationLink + "\n\n"
                        + "This link expires in 30 minutes and can "
                        + "only be used once.\n\n"
                        + "If you did not request this email, "
                        + "you can ignore it.\n\n"
                        + "Local Services Marketplace");
    }

    public void sendPasswordReset(String recipientEmail, String token)
            throws MessagingException {

        String resetLink = baseUrl()
                + "/reset-password?token="
                + URLEncoder.encode(token, StandardCharsets.UTF_8);

        sendTextEmail(
                recipientEmail,
                "Reset Your Local Services Marketplace Password",
                "We received a request to reset your password.\n\n"
                        + "Open this link to choose a new password:\n"
                        + resetLink + "\n\n"
                        + "This link expires in 30 minutes.\n\n"
                        + "If you did not request a password reset, "
                        + "you can ignore this email.");
    }

    public void sendRegistrationConfirmation(
            String recipientEmail, String firstName)
            throws MessagingException {

        String greeting = firstName == null || firstName.isBlank()
                ? "Hello" : "Hello " + firstName.trim();

        sendTextEmail(
                recipientEmail,
                "Welcome to Local Services Marketplace",
                greeting + ",\n\n"
                        + "Your Local Services Marketplace account "
                        + "has been created.\n"
                        + "Please complete email verification "
                        + "before logging in.\n\n"
                        + "Local Services Marketplace");
    }

    public void sendServiceRequestStatusNotification(
            String recipientEmail,
            int requestId,
            String listingTitle,
            String previousStatus,
            String newStatus) throws MessagingException {

        sendTextEmail(
                recipientEmail,
                "Service Request Status Updated",
                "A service request for \"" + listingTitle
                        + "\" has been updated.\n\n"
                        + "Request ID: " + requestId + "\n"
                        + "Previous status: " + previousStatus + "\n"
                        + "New status: " + newStatus + "\n\n"
                        + "Local Services Marketplace");
    }

    private void sendTextEmail(
            String recipientEmail, String subject, String body)
            throws MessagingException {

        String host = envOrDefault(
                "MARKETPLACE_SMTP_HOST", "127.0.0.1");
        String port = envOrDefault(
                "MARKETPLACE_SMTP_PORT", "1025");
        String sender = envOrDefault(
                "MARKETPLACE_SMTP_FROM",
                "no-reply@marketplace.test");

        String username = System.getenv("MARKETPLACE_SMTP_USER");
        String password = System.getenv("MARKETPLACE_SMTP_PASSWORD");

        boolean authenticated =
                username != null && !username.isBlank()
                && password != null && !password.isBlank();

        boolean startTls = Boolean.parseBoolean(
                envOrDefault(
                        "MARKETPLACE_SMTP_STARTTLS",
                        authenticated ? "true" : "false"));

        Properties properties = new Properties();
        properties.put("mail.smtp.host", host);
        properties.put("mail.smtp.port", port);
        properties.put("mail.smtp.auth",
                Boolean.toString(authenticated));
        properties.put("mail.smtp.starttls.enable",
                Boolean.toString(startTls));
        properties.put("mail.smtp.starttls.required",
                Boolean.toString(startTls));
        properties.put("mail.smtp.ssl.checkserveridentity", "true");
        properties.put("mail.smtp.connectiontimeout", "10000");
        properties.put("mail.smtp.timeout", "10000");
        properties.put("mail.smtp.writetimeout", "10000");

        Session session;

        if (authenticated) {
            session = Session.getInstance(
                    properties, new Authenticator() {
                        @Override
                        protected PasswordAuthentication
                                getPasswordAuthentication() {
                            return new PasswordAuthentication(
                                    username, password);
                        }
                    });
        } else {
            session = Session.getInstance(properties);
        }

        MimeMessage message = new MimeMessage(session);
        message.setFrom(new InternetAddress(sender));
        message.setRecipient(
                Message.RecipientType.TO,
                new InternetAddress(recipientEmail));
        message.setSubject(subject, "UTF-8");
        message.setText(body, "UTF-8");

        Transport.send(message);
    }

    private static String baseUrl() {
        return envOrDefault(
                "MARKETPLACE_BASE_URL",
                "http://localhost:8080/local-services-marketplace")
                .replaceAll("/+$", "");
    }

    private static String envOrDefault(
            String name, String fallback) {

        String value = System.getenv(name);
        return value == null || value.isBlank()
                ? fallback : value.trim();
    }
}