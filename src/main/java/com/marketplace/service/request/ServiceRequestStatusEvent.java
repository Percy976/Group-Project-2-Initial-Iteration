package com.marketplace.service.request;

public class ServiceRequestStatusEvent {

    private final int requestId;
    private final String previousStatus;
    private final String newStatus;

    public ServiceRequestStatusEvent(
            int requestId,
            String previousStatus,
            String newStatus) {
        this.requestId = requestId;
        this.previousStatus = previousStatus;
        this.newStatus = newStatus;
    }

    public int getRequestId() {
        return requestId;
    }

    public String getPreviousStatus() {
        return previousStatus;
    }

    public String getNewStatus() {
        return newStatus;
    }
}
