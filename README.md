# 📊 Streaming Analytics Platform

> **Plateforme d'analyse Big Data pour streaming vidéo en temps réel**

## 📖 Documentation Complète

**👉 LISEZ LE GUIDE COMPLET : [GUIDE_COMPLET.md](GUIDE_COMPLET.md) 👈**

Le fichier `GUIDE_COMPLET.md` contient **TOUT** ce dont vous avez besoin :
- ✅ Explication du projet (c'est quoi et à quoi ça sert)
- ✅ Comment lancer le projet (étape par étape)
- ✅ Toutes les URLs et liens
- ✅ Comment modifier le design CSS
- ✅ Solutions aux problèmes courants
- ✅ Commandes utiles

---

## 🚀 Démarrage Ultra-Rapide

### Méthode 1 : Scripts Automatiques ⭐ RECOMMANDÉ

```powershell
# 1. Démarrer les services Docker
docker-compose up -d

# 2. Générer et importer les données (script automatique)
.\GENERER_DONNEES.ps1
# OU double-cliquez sur : GENERER_DONNEES.bat

# 3. Compiler et déployer
mvn clean package
docker-compose restart tomcat

# 4. Ouvrir dans le navigateur
# http://localhost:8080/analytics-dashboard/
```

### Méthode 2 : Commandes Manuelles

```powershell
# 1. Démarrer les services Docker
docker-compose up -d

# 2. Générer les données
java -jar data-generator/target/data-generator-1.0-SNAPSHOT.jar

# 3. Copier et importer dans MongoDB
docker cp events_100k.json streaming-mongodb:/tmp/events_100k.json
docker exec streaming-mongodb mongoimport --db streaming_analytics --collection events --file /tmp/events_100k.json --jsonArray --username admin --password admin123 --authenticationDatabase admin

# 4. Compiler et déployer
mvn clean package
docker-compose restart tomcat

# 5. Ouvrir dans le navigateur
# http://localhost:8080/analytics-dashboard/
```

---

## 🔗 URLs Principales

| Page | URL |
|------|-----|
| **Page d'Accueil** | http://localhost:8080/analytics-dashboard/ |
| **Dashboard** | http://localhost:8080/analytics-dashboard/dashboard |
| **Statistiques** | http://localhost:8080/analytics-dashboard/stats |
| **API Health** | http://localhost:8080/analytics-api/api/v1/analytics/health |

---

## 📚 Structure du Projet

```
Streaming_Analytics-main/
├── GUIDE_COMPLET.md           ← LISEZ CE FICHIER!
├── docker-compose.yml          ← Configuration Docker
├── pom.xml                     ← Configuration Maven
├── analytics-api/              ← API REST (Backend)
├── analytics-dashboard/        ← Interface Web (Frontend)
└── data-generator/             ← Générateur de données de test
```

---

## 💡 Besoin d'Aide?

**Consultez le [GUIDE_COMPLET.md](GUIDE_COMPLET.md)** qui contient :
- Instructions détaillées pas à pas
- Explications pour débutants
- Solutions à tous les problèmes courants
- Comment modifier le CSS
- Toutes les commandes utiles

---

## 🛠️ Technologies

- **Java 11** + **Jakarta EE 10**
- **Maven** + **Docker**
- **Tomcat** + **MongoDB**
- **JSP/Servlet** + **JAX-RS**

---

**📖 Documentation complète → [GUIDE_COMPLET.md](GUIDE_COMPLET.md)**

- Database connection: MongoDB at localhost:27017/streaming
- Web server: Tomcat at localhost:8080
- Admin interface: Mongo Express at localhost:8081

## Data Model

- Events: User video interactions (views, likes, shares)
- Videos: Content metadata
- Analytics: Aggregated statistics and recommendations