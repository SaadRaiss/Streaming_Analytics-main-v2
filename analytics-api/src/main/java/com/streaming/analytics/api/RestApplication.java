package com.streaming.analytics.api;

import jakarta.ws.rs.ApplicationPath;
import org.glassfish.jersey.server.ResourceConfig;

/**
 * Configuration JAX-RS pour l'API REST
 * Utilise le pattern Singleton via ServiceFactory au lieu de l'injection HK2
 */
@ApplicationPath("/")
public class RestApplication extends ResourceConfig {

    public RestApplication() {
        // Enregistrer automatiquement toutes les ressources du package
        packages("com.streaming.analytics.api");
    }
}