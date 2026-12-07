package com.marketplace.service.request;

import java.util.logging.Level;
import java.util.logging.Logger;

import com.marketplace.service.EmailService;

import jakarta.mail.MessagingException;

public class ServiceRequestEmailObserver implements ServiceRequestObserver {

    private static final Logger LOGGER =
            Logger.getLogger(ServiceRequestEmailObserver.class.getName());

    private final EmailService emailService;

    public ServiceRequestEmailObserver(EmailService emailService) {
        this.emailService = emailService;
    }

    @Override
    public void onStatusChanged(ServiceRequestStatusEvent event) {

        if (event.getRecipientEmail() == null
                || event.getRecipientEmail().isBlank()) {
            LOGGER.warning("No notification email address was found for request "
                    + event.getRequestId());
            return;
        }

        try {
            emailService.sendServiceRequestStatusNotification(
                    event.getRecipientEmail(),
                    event.getRequestId(),
                    event.getListingTitle(),
                    event.getPreviousStatus(),
                    event.getNewStatus());
        } catch (MessagingException e) {
            LOGGER.log(Level.WARNING,
                    "Could not send notification for request "
                            + event.getRequestId(), e);
        }
    }
}