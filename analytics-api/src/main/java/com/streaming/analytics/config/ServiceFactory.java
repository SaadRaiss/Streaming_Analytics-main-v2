package com.streaming.analytics.config;

import com.streaming.analytics.repository.EventRepository;
import com.streaming.analytics.service.EventProcessorService;

/**
 * Factory pour créer et gérer les instances des services (Pattern Singleton)
 * Cette approche évite les problèmes d'injection de dépendances avec HK2/CDI
 */
public class ServiceFactory {
    private static EventRepository repositoryInstance;
    private static EventProcessorService serviceInstance;

    /**
     * Obtient l'instance singleton du EventRepository
     */
    public static synchronized EventRepository getEventRepository() {
        if (repositoryInstance == null) {
            repositoryInstance = new EventRepository();
        }
        return repositoryInstance;
    }

    /**
     * Obtient l'instance singleton du EventProcessorService
     */
    public static synchronized EventProcessorService getEventProcessorService() {
        if (serviceInstance == null) {
            EventRepository repo = getEventRepository();
            serviceInstance = new EventProcessorService();

            // Injection manuelle du repository dans le service
            try {
                java.lang.reflect.Field field = EventProcessorService.class.getDeclaredField("eventRepository");
                field.setAccessible(true);
                field.set(serviceInstance, repo);
            } catch (Exception e) {
                throw new RuntimeException("Failed to initialize EventProcessorService", e);
            }
        }
        return serviceInstance;
    }
}

