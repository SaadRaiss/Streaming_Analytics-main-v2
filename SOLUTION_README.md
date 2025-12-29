# SOLUTION COMPLÈTE - STATISTIQUES AFFICHENT ZÉRO

## Problème Identifié

1. **API endpoint `/api/v1/analytics/videos/top` retourne "À implémenter"**
2. **Les statistiques sur la page affichent 0** car MongoDB n'a pas de données OU les endpoints ne sont pas implémentés

## Solution Appliquée

### ✅ Modifications du Code (DÉJÀ FAIT)

Les fichiers suivants ont été mis à jour:

1. **AnalyticsResource.java** - Tous les endpoints sont maintenant implémentés:
   - `POST /events` - Ingestion d'un événement
   - `POST /events/batch` - Ingestion par lot
   - `GET /videos/top` - Top vidéos les plus vues
   - `GET /stats` - Statistiques globales (NOUVEAU)

2. **EventProcessorService.java** - Ajout de la méthode `getGlobalStats()`

3. **EventRepository.java** - Ajout de la méthode `getGlobalStats()` qui calcule:
   - Total d'événements
   - Total de vidéos uniques
   - Total d'utilisateurs uniques
   - Total du catalogue vidéos

### 📦 Étapes pour Déployer et Tester

#### Étape 1: Rebuild du Projet
```powershell
cd C:\Users\saad0\Downloads\Streaming_Analytics-main\Streaming_Analytics-main
mvn clean package -DskipTests
```

#### Étape 2: Copier les WAR vers Tomcat
```powershell
docker cp analytics-api\target\analytics-api-1.0-SNAPSHOT.war streaming-tomcat:/usr/local/tomcat/webapps/analytics-api.war
docker cp analytics-dashboard\target\analytics-dashboard-1.0-SNAPSHOT.war streaming-tomcat:/usr/local/tomcat/webapps/analytics-dashboard.war
```

#### Étape 3: Redémarrer Tomcat
```powershell
docker restart streaming-tomcat
```

Attendre 30 secondes pour le redémarrage complet.

#### Étape 4: Importer les Données dans MongoDB

**Option A: Import des événements depuis le fichier JSON**
```powershell
# Copier le fichier
docker cp events_100k.json streaming-mongodb:/tmp/events_100k.json

# Importer
docker exec streaming-mongodb mongoimport --uri="mongodb://admin:admin123@localhost:27017/streaming_analytics?authSource=admin" --collection=events --file=/tmp/events_100k.json --jsonArray --drop
```

**Option B: Créer des données de test**
```powershell
docker exec streaming-mongodb mongosh -u admin -p admin123 --authenticationDatabase admin streaming_analytics --eval "db.videos.drop(); for (let i = 1; i <= 100; i++) { db.videos.insertOne({ videoId: 'video_' + i.toString().padStart(3, '0'), title: 'Video Title ' + i, category: ['Tech', 'Gaming', 'Music', 'Education', 'Entertainment'][i % 5], duration: Math.floor(Math.random() * 3600) + 300, uploadDate: new Date() }); }"
```

#### Étape 5: Vérifier les Données
```powershell
docker exec streaming-mongodb mongosh -u admin -p admin123 --authenticationDatabase admin streaming_analytics --eval "print('Events:', db.events.countDocuments()); print('Videos:', db.videos.countDocuments());"
```

#### Étape 6: Tester les Endpoints API

**Test 1: Health Check**
```
http://localhost:8080/analytics-api/api/v1/analytics/test
```
Devrait retourner: `API is working!`

**Test 2: Statistiques Globales (NOUVEAU)**
```
http://localhost:8080/analytics-api/api/v1/analytics/stats
```
Devrait retourner un JSON avec:
```json
{
  "totalEvents": 100000,
  "totalVideos": 100,
  "totalUsers": 5000,
  "videosCatalog": 100
}
```

**Test 3: Top Vidéos**
```
http://localhost:8080/analytics-api/api/v1/analytics/videos/top?limit=10
```
Devrait retourner un tableau JSON avec les vidéos les plus vues.

**Test 4: Page Statistiques**
```
http://localhost:8080/analytics-dashboard/stats
```
Les statistiques devraient maintenant afficher les vraies valeurs au lieu de 0.

### 🐛 Dépannage

#### Si les statistiques affichent toujours 0:

1. **Vérifier les données dans MongoDB**:
```powershell
docker exec streaming-mongodb mongosh -u admin -p admin123 --authenticationDatabase admin streaming_analytics --eval "db.events.countDocuments()"
```

2. **Vérifier les logs Tomcat**:
```powershell
docker logs streaming-tomcat --tail 100
```

3. **Vider le cache du navigateur**:
   - Appuyez sur `Ctrl + Shift + Delete`
   - Sélectionnez "Tout" comme période
   - Cochez "Images et fichiers en cache"
   - Cliquez sur "Effacer les données"

4. **Utiliser le mode incognito** pour éviter les problèmes de cache

5. **Attendre 1-2 minutes** après le redémarrage de Tomcat pour le démarrage complet

#### Si l'API retourne une erreur:

1. Vérifier que MongoDB est accessible:
```powershell
docker exec streaming-mongodb mongosh -u admin -p admin123 --authenticationDatabase admin --eval "db.version()"
```

2. Vérifier la connexion MongoDB dans EventRepository.java (ligne 24):
```java
this.mongoClient = MongoClients.create("mongodb://admin:admin123@mongodb:27017");
```

3. Si nécessaire, reconstruire et redéployer:
```powershell
mvn clean package -DskipTests
docker restart streaming-tomcat
```

### 📊 Endpoints API Disponibles

| Méthode | URL | Description |
|---------|-----|-------------|
| GET | `/api/v1/analytics/test` | Test simple |
| GET | `/api/v1/analytics/health` | Health check (HTML) |
| GET | `/api/v1/analytics/stats` | Statistiques globales (NOUVEAU) |
| GET | `/api/v1/analytics/videos/top?limit=N` | Top N vidéos |
| POST | `/api/v1/analytics/events` | Ingestion événement unique |
| POST | `/api/v1/analytics/events/batch` | Ingestion par lot |

### 🎯 Résultat Attendu

Après avoir suivi toutes les étapes:

1. ✅ L'API `/api/v1/analytics/stats` retourne les vraies statistiques
2. ✅ L'API `/api/v1/analytics/videos/top` retourne le top des vidéos
3. ✅ La page `/analytics-dashboard/stats` affiche les statistiques correctes
4. ✅ Toutes les valeurs ne sont plus à 0

### 📝 Note Importante

Le fichier **StatsServlet.java** accède directement à MongoDB pour récupérer les statistiques. Il devrait fonctionner dès que les données sont importées dans MongoDB. Si ça ne fonctionne pas, c'est probablement:
- Un problème de cache navigateur
- Tomcat n'a pas complètement redémarré
- La connexion MongoDB a échoué

### 🚀 Script Automatique

Un script PowerShell automatique a été créé: `IMPORT_DATA.ps1`

Pour l'exécuter:
```powershell
.\IMPORT_DATA.ps1
```

Il importe automatiquement toutes les données nécessaires.

---

## Besoin d'Aide?

Si le problème persiste, vérifiez:
1. Les logs Tomcat: `docker logs streaming-tomcat --tail 200`
2. Les logs MongoDB: `docker logs streaming-mongodb --tail 50`
3. Que tous les conteneurs sont démarrés: `docker ps`

