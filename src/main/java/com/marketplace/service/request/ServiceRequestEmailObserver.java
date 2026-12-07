package com.marketplace.service.request;

import java.util.logging.Logger;

import com.marketplace.service.EmailService;

public class ServiceRequestEmailObserver implements ServiceRequestObserver {

    private static final Logger LOGGER =
            Logger.getLogger(ServiceRequestEmailObserver.class.getName());

    private final EmailService emailService;

    public ServiceRequestEmailObserver(EmailService emailService) {
        this.emailService = emailService;
    }

    @Override
    public void onStatusChanged(ServiceRequestStatusEvent event) {
        LOGGER.info(
                "Email notification requested for service request "
                + event.getRequestId()
                + " with new status "
                + event.getNewStatus()
        );
    }
}
