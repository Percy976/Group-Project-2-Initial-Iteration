package com.marketplace.service.request;

import java.util.List;
import java.util.concurrent.CopyOnWriteArrayList;

public class ServiceRequestEventPublisher {

    private final List<ServiceRequestObserver> observers =
            new CopyOnWriteArrayList<>();

    public void addObserver(ServiceRequestObserver observer) {
        observers.add(observer);
    }

    public void removeObserver(ServiceRequestObserver observer) {
        observers.remove(observer);
    }

    public void notifyObservers(ServiceRequestStatusEvent event) {
        for (ServiceRequestObserver observer : observers) {
            observer.onStatusChanged(event);
        }
    }
}
