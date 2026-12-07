package com.marketplace.service.request;

import java.util.logging.Logger;

public class ServiceRequestAuditObserver implements ServiceRequestObserver {

    private static final Logger LOGGER =
            Logger.getLogger(ServiceRequestAuditObserver.class.getName());

    @Override
    public void onStatusChanged(ServiceRequestStatusEvent event) {
        LOGGER.info(
                "Service request " + event.getRequestId()
                + " changed from " + event.getPreviousStatus()
                + " to " + event.getNewStatus()
        );
    }
}
