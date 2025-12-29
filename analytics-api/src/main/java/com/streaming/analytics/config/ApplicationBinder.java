package com.streaming.analytics.config;

import com.streaming.analytics.repository.EventRepository;
import com.streaming.analytics.service.EventProcessorService;
import org.glassfish.jersey.internal.inject.AbstractBinder;
import jakarta.inject.Singleton;
import java.util.function.Supplier;

/**
 * Configuration HK2 pour l'injection de dépendances
 */
public class ApplicationBinder extends AbstractBinder {

    @Override
    protected void configure() {
        // Bind using suppliers/lambdas
        bindFactory(new Supplier<EventRepository>() {
            private final EventRepository instance = new EventRepository();
            @Override
            public EventRepository get() {
                return instance;
            }
        }).to(EventRepository.class).in(Singleton.class);

        bindFactory(new Supplier<EventProcessorService>() {
            private EventProcessorService instance;
            @Override
            public EventProcessorService get() {
                if (instance == null) {
                    EventRepository repository = new EventRepository();
                    instance = new EventProcessorService();
                    // Manually inject repository
                    try {
                        java.lang.reflect.Field field = EventProcessorService.class.getDeclaredField("eventRepository");
                        field.setAccessible(true);
                        field.set(instance, repository);
                    } catch (Exception e) {
                        throw new RuntimeException("Failed to inject EventRepository", e);
                    }
                }
                return instance;
            }
        }).to(EventProcessorService.class).in(Singleton.class);
    }
}

