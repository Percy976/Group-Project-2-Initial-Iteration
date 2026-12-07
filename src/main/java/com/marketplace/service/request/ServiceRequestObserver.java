package com.marketplace.service.request;

public interface ServiceRequestObserver {

    void onStatusChanged(ServiceRequestStatusEvent event);
}
