# 📊 Streaming Analytics Platform - Guide Complet

## 🎯 C'est quoi ce projet ?

**Streaming Analytics Platform** est une application web de Big Data qui analyse les données de streaming vidéo en temps réel. C'est un projet académique qui simule une plateforme comme Netflix ou YouTube pour analyser :
- Les vidéos les plus regardées
- Les statistiques par vidéo (nombre de vues, durée moyenne)
- Les recommandations personnalisées pour chaque utilisateur
- L'analyse en temps réel des événements de visualisation

## 🏗️ Architecture du Projet

Le projet est composé de **3 modules principaux** :

### 1. **data-generator** 📦
- Génère des données de test (événements de visualisation)
- Simule 100 000 événements de visionnage
- Crée un fichier JSON avec des données réalistes

### 2. **analytics-api** 🔌
- API REST (backend)
- Gère l'ingestion des événements
- Calcule les statistiques
- Fournit les données au dashboard
- URL : `http://localhost:8080/analytics-api/`

### 3. **analytics-dashboard** 🎨
- Interface web (frontend)
- Dashboard avec graphiques
- Page de statistiques
- Design moderne et professionnel
- URL : `http://localhost:8080/analytics-dashboard/`

## 🛠️ Technologies Utilisées

| Technologie | Utilisation |
|-------------|-------------|
| **Java 11** | Langage de programmation |
| **Jakarta EE 10** | Framework pour applications d'entreprise |
| **Maven** | Gestion des dépendances et build |
| **Docker** | Conteneurisation des services |
| **Tomcat** | Serveur d'application |
| **MongoDB** | Base de données NoSQL |
| **JSP/Servlet** | Pages web dynamiques |
| **JAX-RS** | API REST |

## 📋 Prérequis

Avant de commencer, vous devez avoir installé sur votre PC :
- ✅ **Java JDK 11 ou supérieur** ([Télécharger](https://adoptium.net/))
- ✅ **Maven 3.6+** ([Télécharger](https://maven.apache.org/download.cgi))
- ✅ **Docker Desktop** ([Télécharger](https://www.docker.com/products/docker-desktop))
- ✅ **Git** (optionnel) ([Télécharger](https://git-scm.com/))

### Vérifier l'installation :
```powershell
java -version
mvn -version
docker --version
docker-compose --version
```

---

## 🚀 Comment Lancer le Projet ? (Étape par Étape)

### **ÉTAPE 1 : Démarrer les Services Docker** 🐳

Ouvrez PowerShell dans le dossier du projet et lancez :

```powershell
docker-compose up -d
```

Cette commande lance :
- **MongoDB** (base de données) sur le port 27017
- **Tomcat** (serveur web) sur le port 8080
- **Mongo Express** (interface MongoDB) sur le port 8081

⏱️ Attendez 30 secondes que tout démarre.

### **ÉTAPE 2 : Générer les Données de Test** 📊

#### Option 1 : Utiliser le script automatique (RECOMMANDÉ) ⭐
```powershell
# Lancer le script qui fait tout automatiquement
.\GENERER_DONNEES.ps1
```

Ce script va :
- ✅ Vérifier Java
- ✅ Compiler le générateur si nécessaire
- ✅ Générer 100 000 événements
- ✅ Créer le catalogue de 10 000 vidéos
- ✅ Copier les fichiers dans le conteneur MongoDB
- ✅ Proposer d'importer automatiquement

#### Option 2 : Commandes manuelles
```powershell
# 1. Générer les données
java -jar data-generator/target/data-generator-1.0-SNAPSHOT.jar

# 2. Copier les fichiers dans le conteneur
docker cp events_100k.json streaming-mongodb:/tmp/events_100k.json
docker cp videos_catalog.json streaming-mongodb:/tmp/videos_catalog.json
```

Cela crée deux fichiers :
- `events_100k.json` (100 000 événements de visualisation)
- `videos_catalog.json` (10 000 vidéos)

### **ÉTAPE 3 : Importer les Données dans MongoDB** 💾

```powershell
# Importer les événements
docker exec streaming-mongodb mongoimport --db streaming_analytics --collection events --file /tmp/events_100k.json --jsonArray --username admin --password admin123 --authenticationDatabase admin

# Importer le catalogue vidéo
docker exec streaming-mongodb mongoimport --db streaming_analytics --collection videos --file /tmp/videos_catalog.json --jsonArray --username admin --password admin123 --authenticationDatabase admin

# Vérifier l'importation
docker exec streaming-mongodb mongosh --username admin --password admin123 --authenticationDatabase admin --eval "use streaming_analytics; db.events.countDocuments()"
```

✅ Vous devriez voir "100000" comme résultat.

### **ÉTAPE 4 : Compiler et Déployer l'Application** 🔨

```powershell
# Compiler tous les modules
mvn clean package

# Redémarrer Tomcat pour déployer
docker-compose restart tomcat
```

⏱️ Attendez 15-20 secondes que Tomcat redémarre.

### **ÉTAPE 5 : Accéder à l'Application** 🌐

Ouvrez votre navigateur et visitez :

| Page | URL | Description |
|------|-----|-------------|
| **Page d'Accueil** | http://localhost:8080/analytics-dashboard/ | Page d'accueil avec menu |
| **Dashboard** | http://localhost:8080/analytics-dashboard/dashboard | Tableau de bord principal |
| **Statistiques** | http://localhost:8080/analytics-dashboard/stats | Page des statistiques détaillées |
| **API Health** | http://localhost:8080/analytics-api/api/v1/analytics/health | Vérifier que l'API fonctionne |

---

## 🔗 Toutes les URLs du Projet

### 📱 Interface Web (Frontend)
```
http://localhost:8080/analytics-dashboard/              → Page d'accueil
http://localhost:8080/analytics-dashboard/dashboard     → Dashboard principal
http://localhost:8080/analytics-dashboard/stats         → Page statistiques
```

### 🔌 API REST (Backend)
```
http://localhost:8080/analytics-api/api/v1/analytics/health
  → Vérifier que l'API fonctionne

http://localhost:8080/analytics-api/api/v1/analytics/videos/top?limit=10
  → Top 10 des vidéos les plus vues

http://localhost:8080/analytics-api/api/v1/analytics/videos/VIDEO_ID/stats
  → Statistiques d'une vidéo spécifique

http://localhost:8080/analytics-api/api/v1/analytics/users/USER_ID/recommendations?limit=5
  → Recommandations pour un utilisateur
```

### 🗄️ Base de Données
```
http://localhost:8081/
  → Mongo Express (interface web pour MongoDB)
  → Login automatique (pas de mot de passe requis)
```

---

## 🔄 Commandes Utiles

### Redémarrer le Projet
```powershell
# Redémarrer uniquement Tomcat
docker-compose restart tomcat

# Redémarrer tous les services
docker-compose restart

# Arrêter tout
docker-compose down

# Tout relancer
docker-compose up -d
```

### Recompiler et Redéployer
```powershell
# Recompiler tout le projet
mvn clean package

# Recompiler seulement le dashboard
mvn clean package -pl analytics-dashboard

# Recompiler seulement l'API
mvn clean package -pl analytics-api

# Après compilation, toujours redémarrer Tomcat
docker-compose restart tomcat
```

### Voir les Logs
```powershell
# Logs de Tomcat
docker logs streaming-tomcat

# Logs en temps réel
docker logs -f streaming-tomcat

# Logs de MongoDB
docker logs streaming-mongodb
```

### Nettoyer le Cache du Navigateur
Si vos modifications CSS ne s'affichent pas :
```
1. Appuyez sur Ctrl + Shift + Delete
2. Sélectionnez "Images et fichiers en cache"
3. Cliquez sur "Effacer les données"
4. OU utilisez Ctrl + F5 pour recharger
```

---

## 📁 Structure des Fichiers Importants

```
Streaming_Analytics-main/
│
├── docker-compose.yml          → Configuration Docker
├── pom.xml                     → Configuration Maven principale
├── GUIDE_COMPLET.md           → CE FICHIER (documentation complète)
│
├── analytics-api/              → Module API REST
│   ├── src/main/java/         → Code Java de l'API
│   │   └── com/streaming/analytics/
│   │       ├── model/         → Classes de données (Event, Video, etc.)
│   │       ├── repository/    → Accès à MongoDB
│   │       └── resource/      → Endpoints REST
│   └── target/                → WAR compilé (après mvn package)
│
├── analytics-dashboard/        → Module Dashboard Web
│   ├── src/main/java/         → Code Java (Servlets)
│   │   └── com/streaming/dashboard/
│   │       └── servlet/       → DashboardServlet, StatsServlet, etc.
│   ├── src/main/webapp/       → Pages web
│   │   ├── index.jsp          → Page d'accueil
│   │   ├── dashboard.jsp      → Page dashboard
│   │   ├── stats.jsp          → Page statistiques
│   │   └── WEB-INF/
│   │       └── web.xml        → Configuration web
│   └── target/                → WAR compilé
│
└── data-generator/             → Module générateur de données
    ├── src/main/java/         → Code Java du générateur
    └── target/                → JAR compilé
```

---

## 🎨 Modifier le Design (CSS)

Tous les styles CSS sont **directement dans les fichiers JSP** :

### Pour modifier le Dashboard :
1. Ouvrez : `analytics-dashboard/src/main/webapp/dashboard.jsp`
2. Trouvez la section `<style>` au début du fichier
3. Modifiez les couleurs, polices, etc.
4. Sauvegardez
5. Recompilez : `mvn clean package -pl analytics-dashboard`
6. Redéployez : `docker-compose restart tomcat`
7. Videz le cache du navigateur : **Ctrl + F5**

### Pour modifier la page Stats :
1. Ouvrez : `analytics-dashboard/src/main/webapp/stats.jsp`
2. Suivez les mêmes étapes

### Pour modifier la page d'accueil :
1. Ouvrez : `analytics-dashboard/src/main/webapp/index.jsp`
2. Suivez les mêmes étapes

---

## 🐛 Problèmes Courants et Solutions

### ❌ Problème : "Erreur lors de la génération des données"
**Causes possibles** :
1. Java n'est pas installé
2. Le JAR n'est pas compilé
3. Problème de permissions

**Solutions** :
```powershell
# Solution 1 : Vérifier Java
java -version
# Si erreur, installez Java : https://adoptium.net/

# Solution 2 : Utiliser le script automatique
.\GENERER_DONNEES.ps1

# Solution 3 : Recompiler le générateur
mvn clean package -pl data-generator

# Solution 4 : Lancer manuellement
java -jar data-generator/target/data-generator-1.0-SNAPSHOT.jar
```

### ❌ Problème : "mongoimport: command not found" ou erreur d'importation
**Cause** : Le fichier n'est pas au bon endroit dans le conteneur
**Solution** :
```powershell
# 1. Copier les fichiers dans le conteneur
docker cp events_100k.json streaming-mongodb:/tmp/events_100k.json

# 2. Importer depuis /tmp/ (pas /data-generator/)
docker exec streaming-mongodb mongoimport --db streaming_analytics --collection events --file /tmp/events_100k.json --jsonArray --username admin --password admin123 --authenticationDatabase admin

# 3. Vérifier que c'est importé
docker exec streaming-mongodb mongosh --username admin --password admin123 --authenticationDatabase admin --eval "use streaming_analytics; db.events.countDocuments()"
```

### ❌ Problème : "Le conteneur MongoDB n'existe pas"
**Cause** : Docker n'est pas démarré
**Solution** :
```powershell
# Démarrer Docker Desktop
# Puis lancer les services
docker-compose up -d

# Vérifier que MongoDB tourne
docker ps | findstr mongodb
```

### ❌ Problème : "Page 404 Not Found"
**Cause** : Le WAR n'est pas déployé correctement
**Solution** :
```powershell
mvn clean package
docker-compose restart tomcat
# Attendez 30 secondes
```

### ❌ Problème : "Mes modifications CSS n'apparaissent pas"
**Cause** : Cache du navigateur
**Solution** :
1. Appuyez sur **Ctrl + Shift + Delete**
2. Effacez le cache
3. Ou appuyez sur **Ctrl + F5**
4. Ou utilisez le mode navigation privée
5. Ou changez de navigateur

### ❌ Problème : "Connection refused - MongoDB"
**Cause** : MongoDB n'est pas démarré
**Solution** :
```powershell
docker-compose up -d mongodb
```

### ❌ Problème : "Port 8080 already in use"
**Cause** : Tomcat déjà lancé ailleurs
**Solution** :
```powershell
# Arrêtez tous les conteneurs
docker-compose down
# Relancez
docker-compose up -d
```

### ❌ Problème : "No events found in database"
**Cause** : Les données ne sont pas importées
**Solution** :
```powershell
# Re-générez et importez les données
java -jar data-generator/target/data-generator-1.0-SNAPSHOT.jar
docker exec streaming-mongodb mongoimport --db streaming_analytics --collection events --file /data-generator/events_100k.json --jsonArray --username admin --password admin123 --authenticationDatabase admin
```

---

## 📊 Comprendre les Données

### Structure d'un Événement
Chaque événement dans MongoDB ressemble à :
```json
{
  "eventId": "evt_12345",
  "userId": "user_789",
  "videoId": "video_456",
  "timestamp": "2024-01-15T14:30:00Z",
  "action": "WATCH",
  "duration": 245,
  "quality": "1080p",
  "deviceType": "mobile"
}
```

### Types d'Actions
- **WATCH** : L'utilisateur regarde une vidéo
- **PAUSE** : L'utilisateur met en pause
- **STOP** : L'utilisateur arrête
- **LIKE** : L'utilisateur aime
- **SHARE** : L'utilisateur partage

---

## 🧪 Tester l'API avec PowerShell

### Vérifier le statut de l'API
```powershell
Invoke-WebRequest -Uri "http://localhost:8080/analytics-api/api/v1/analytics/health" | Select-Object -Expand Content
```

### Obtenir le top 10 des vidéos
```powershell
Invoke-RestMethod -Uri "http://localhost:8080/analytics-api/api/v1/analytics/videos/top?limit=10" | ConvertTo-Json
```

### Obtenir les stats d'une vidéo
```powershell
Invoke-RestMethod -Uri "http://localhost:8080/analytics-api/api/v1/analytics/videos/video_001/stats" | ConvertTo-Json
```

---

## 🎓 Concepts Techniques

### Qu'est-ce que Jakarta EE ?
Jakarta EE (anciennement Java EE) est une plateforme pour développer des applications d'entreprise en Java. Elle fournit :
- **JAX-RS** : Pour créer des API REST
- **CDI** : Injection de dépendances
- **Servlet/JSP** : Pour les pages web dynamiques
- **JPA** : Pour la persistance des données

### Qu'est-ce que Maven ?
Maven est un outil de gestion de projet qui :
- Gère les dépendances (bibliothèques)
- Compile le code
- Crée des packages (WAR, JAR)
- Lance les tests

### Qu'est-ce qu'un WAR ?
Un fichier WAR (Web Application Archive) est un package qui contient :
- Classes Java compilées
- Pages JSP/HTML
- CSS/JavaScript
- Configuration (web.xml)

C'est ce fichier qu'on déploie sur Tomcat.

### Qu'est-ce que Docker ?
Docker permet d'exécuter des applications dans des conteneurs isolés. Dans ce projet :
- Un conteneur pour MongoDB
- Un conteneur pour Tomcat
- Un conteneur pour Mongo Express

---

## 📝 Workflow de Développement

1. **Modifier le code** (fichiers .java ou .jsp)
2. **Compiler** : `mvn clean package`
3. **Redéployer** : `docker-compose restart tomcat`
4. **Vider le cache** : Ctrl + F5
5. **Tester** : Ouvrir le navigateur

---

## 🌟 Fonctionnalités du Projet

### Page d'Accueil
- Menu de navigation
- Design moderne avec gradient violet
- Liens vers Dashboard et Statistiques
- Description du projet

### Dashboard
- Top 10 des vidéos les plus regardées
- Graphique en barres
- Nombre total d'événements
- Design professionnel unifié

### Page Statistiques
- Recherche de statistiques par vidéo
- Affichage du nombre de vues
- Durée moyenne de visionnage
- Durée totale
- Design cohérent avec le reste du site

---

## 🔒 Informations de Connexion

### MongoDB
- **Host** : localhost:27017
- **Username** : admin
- **Password** : admin123
- **Database** : streaming_analytics
- **Collection** : events

### Mongo Express
- **URL** : http://localhost:8081/
- **Authentification** : Désactivée (accès direct)

---

## 📞 Support et Documentation

### Documentation Officielle
- [Jakarta EE](https://jakarta.ee/)
- [Maven](https://maven.apache.org/guides/)
- [MongoDB](https://docs.mongodb.com/)
- [Docker](https://docs.docker.com/)
- [Tomcat](https://tomcat.apache.org/tomcat-10.0-doc/)

### Fichiers Utiles
- `docker-compose.yml` : Configuration des services
- `pom.xml` : Configuration Maven
- `web.xml` : Configuration web

---

## 🎯 Objectif Pédagogique

Ce projet vous permet d'apprendre :
- ✅ Développement d'API REST avec JAX-RS
- ✅ Utilisation de MongoDB (NoSQL)
- ✅ Architecture multi-modules avec Maven
- ✅ Déploiement avec Docker
- ✅ Création d'interfaces web avec JSP/Servlet
- ✅ Big Data et analyse de données
- ✅ Gestion d'événements en temps réel

---

## 🚀 Aller Plus Loin

### Améliorations Possibles
- Ajouter Kafka pour le streaming en temps réel
- Implémenter un système de cache avec Redis
- Ajouter des tests unitaires
- Créer une vraie page de login
- Ajouter plus de graphiques (Chart.js, D3.js)
- Implémenter des WebSockets pour les mises à jour en temps réel
- Ajouter une API de recherche
- Créer des tableaux de bord personnalisés par utilisateur

---

## ✅ Checklist de Démarrage Rapide

- [ ] Java 11+ installé
- [ ] Maven installé
- [ ] Docker Desktop installé et démarré
- [ ] `docker-compose up -d` exécuté
- [ ] Données générées avec data-generator
- [ ] Données importées dans MongoDB
- [ ] Projet compilé avec `mvn clean package`
- [ ] Tomcat redémarré
- [ ] http://localhost:8080/analytics-dashboard/ accessible
- [ ] Cache du navigateur vidé (Ctrl + F5)

---

## 📧 Informations sur le Projet

- **Type** : Projet académique Big Data
- **Langage** : Java 11
- **Framework** : Jakarta EE 10
- **Base de données** : MongoDB
- **Serveur** : Apache Tomcat 10
- **Build** : Maven
- **Conteneurisation** : Docker

---

**Bon développement ! 🚀**

Si vous avez des questions, consultez les sections "Problèmes Courants" et "Commandes Utiles" ci-dessus.

