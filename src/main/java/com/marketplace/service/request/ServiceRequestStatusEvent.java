package com.marketplace.service.request;

public class ServiceRequestStatusEvent {

    private final int requestId;
    private final String previousStatus;
    private final String newStatus;
    private final String recipientEmail;
    private final String listingTitle;

    public ServiceRequestStatusEvent(
            int requestId,
            String previousStatus,
            String newStatus,
            String recipientEmail,
            String listingTitle) {
        this.requestId = requestId;
        this.previousStatus = previousStatus;
        this.newStatus = newStatus;
        this.recipientEmail = recipientEmail;
        this.listingTitle = listingTitle;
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

    public String getRecipientEmail() {
        return recipientEmail;
    }

    public String getListingTitle() {
        return listingTitle;
    }
}