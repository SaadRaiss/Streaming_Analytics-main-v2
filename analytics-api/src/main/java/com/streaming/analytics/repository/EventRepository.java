package com.streaming.analytics.repository;

import com.mongodb.client.MongoClient;
import com.mongodb.client.MongoClients;
import com.mongodb.client.MongoCollection;
import com.mongodb.client.MongoDatabase;
import com.streaming.analytics.model.ViewEvent;
import jakarta.inject.Singleton;
import org.bson.Document;

import java.util.ArrayList;
import java.util.List;

/**
 * Repository pour les événements de visualisation utilisant MongoDB driver
 */
@Singleton
public class EventRepository {

    private final MongoClient mongoClient;
    private final MongoDatabase database;
    private final MongoCollection<Document> collection;

    public EventRepository() {
        // TODO: Configurer via properties
        this.mongoClient = MongoClients.create("mongodb://admin:admin123@mongodb:27017");
        this.database = mongoClient.getDatabase("streaming_analytics");
        this.collection = database.getCollection("events");
    }

    /**
     * Sauvegarde un événement
     */
    public void save(ViewEvent event) {
        Document doc = new Document()
                .append("eventId", event.getEventId())
                .append("userId", event.getUserId())
                .append("videoId", event.getVideoId())
                .append("timestamp", event.getTimestamp())
                .append("action", event.getAction())
                .append("duration", event.getDuration())
                .append("quality", event.getQuality())
                .append("deviceType", event.getDeviceType());

        collection.insertOne(doc);
    }

    /**
     * Sauvegarde plusieurs événements
     */
    public void saveAll(List<ViewEvent> events) {
        List<Document> docs = new ArrayList<>();
        for (ViewEvent event : events) {
            Document doc = new Document()
                    .append("eventId", event.getEventId())
                    .append("userId", event.getUserId())
                    .append("videoId", event.getVideoId())
                    .append("timestamp", event.getTimestamp())
                    .append("action", event.getAction())
                    .append("duration", event.getDuration())
                    .append("quality", event.getQuality())
                    .append("deviceType", event.getDeviceType());
            docs.add(doc);
        }
        collection.insertMany(docs);
    }

    /**
     * Trouve un événement par ID
     */
    public ViewEvent findById(String eventId) {
        Document doc = collection.find(new Document("eventId", eventId)).first();
        if (doc != null) {
            return documentToViewEvent(doc);
        }
        return null;
    }

    /**
     * Récupère tous les événements
     */
    public List<ViewEvent> findAll() {
        List<ViewEvent> events = new ArrayList<>();
        for (Document doc : collection.find()) {
            events.add(documentToViewEvent(doc));
        }
        return events;
    }

    /**
     * Récupère les événements pour une vidéo
     */
    public List<ViewEvent> findByVideoId(String videoId) {
        List<ViewEvent> events = new ArrayList<>();
        for (Document doc : collection.find(new Document("videoId", videoId))) {
            events.add(documentToViewEvent(doc));
        }
        return events;
    }

    /**
     * Récupère les événements pour un utilisateur
     */
    public List<ViewEvent> findByUserId(String userId) {
        List<ViewEvent> events = new ArrayList<>();
        for (Document doc : collection.find(new Document("userId", userId))) {
            events.add(documentToViewEvent(doc));
        }
        return events;
    }

    private ViewEvent documentToViewEvent(Document doc) {
        ViewEvent event = new ViewEvent();
        event.setEventId(doc.getString("eventId"));
        event.setUserId(doc.getString("userId"));
        event.setVideoId(doc.getString("videoId"));
        event.setTimestamp(doc.getString("timestamp"));
        event.setAction(doc.getString("action"));
        event.setDuration(doc.getInteger("duration"));
        event.setQuality(doc.getString("quality"));
        event.setDeviceType(doc.getString("deviceType"));
        return event;
    }

    /**
     * Récupère les vidéos les plus vues
     */
    public List<Object> getTopVideos(int limit) {
        List<Object> results = new ArrayList<>();

        // Aggrégation MongoDB pour compter les vues par vidéo
        List<Document> pipeline = List.of(
            new Document("$group", new Document("_id", "$videoId")
                .append("viewCount", new Document("$sum", 1))
                .append("totalDuration", new Document("$sum", "$duration"))
                .append("uniqueUsers", new Document("$addToSet", "$userId"))),
            new Document("$project", new Document("videoId", "$_id")
                .append("viewCount", 1)
                .append("totalDuration", 1)
                .append("uniqueUsers", new Document("$size", "$uniqueUsers"))
                .append("_id", 0)),
            new Document("$sort", new Document("viewCount", -1)),
            new Document("$limit", limit)
        );

        for (Document doc : collection.aggregate(pipeline)) {
            results.add(doc);
        }

        return results;
    }

    /**
     * Récupère les statistiques globales
     */
    public java.util.Map<String, Object> getGlobalStats() {
        java.util.Map<String, Object> stats = new java.util.HashMap<>();

        try {
            // Compter les événements
            long totalEvents = collection.countDocuments();
            stats.put("totalEvents", totalEvents);

            // Compter les vidéos uniques
            List<String> distinctVideos = collection.distinct("videoId", String.class).into(new ArrayList<>());
            stats.put("totalVideos", distinctVideos.size());

            // Compter les utilisateurs uniques
            List<String> distinctUsers = collection.distinct("userId", String.class).into(new ArrayList<>());
            stats.put("totalUsers", distinctUsers.size());

            // Compter les vidéos dans la collection videos
            MongoCollection<Document> videosCollection = database.getCollection("videos");
            long videosCatalog = videosCollection.countDocuments();
            stats.put("videosCatalog", videosCatalog);

        } catch (Exception e) {
            e.printStackTrace();
            stats.put("error", e.getMessage());
        }

        return stats;
    }
}