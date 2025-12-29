# 🆘 DÉPANNAGE RAPIDE - Génération de Données

## ❌ Problème : Erreur lors de la génération des données

### Solution 1 : Utiliser le script automatique ⭐
```powershell
.\GENERER_DONNEES.ps1
```

### Solution 2 : Étapes manuelles

#### A) Vérifier Java
```powershell
java -version
```
Si erreur → Installez Java : https://adoptium.net/

#### B) Compiler le générateur (si nécessaire)
```powershell
mvn clean package -pl data-generator
```

#### C) Générer les fichiers
```powershell
java -jar data-generator/target/data-generator-1.0-SNAPSHOT.jar
```

Vous devriez voir :
```
🎬 Génération de 100000 événements...
  ✓ 10000 événements générés
  ✓ 20000 événements générés
  ...
✅ 100000 événements générés avec succès dans events_100k.json
```

#### D) Copier dans MongoDB
```powershell
docker cp events_100k.json streaming-mongodb:/tmp/events_100k.json
docker cp videos_catalog.json streaming-mongodb:/tmp/videos_catalog.json
```

#### E) Importer dans MongoDB
```powershell
# Importer les événements
docker exec streaming-mongodb mongoimport --db streaming_analytics --collection events --file /tmp/events_100k.json --jsonArray --username admin --password admin123 --authenticationDatabase admin

# Importer les vidéos
docker exec streaming-mongodb mongoimport --db streaming_analytics --collection videos --file /tmp/videos_catalog.json --jsonArray --username admin --password admin123 --authenticationDatabase admin
```

#### F) Vérifier
```powershell
docker exec streaming-mongodb mongosh --username admin --password admin123 --authenticationDatabase admin --eval "use streaming_analytics; db.events.countDocuments()"
```

Résultat attendu : `100000`

---

## ❌ Erreur : "Cannot find or load main class"

**Solution** :
```powershell
# Recompiler avec Maven
mvn clean package -pl data-generator

# Relancer
java -jar data-generator/target/data-generator-1.0-SNAPSHOT.jar
```

---

## ❌ Erreur : "mongoimport: error connecting to host"

**Cause** : MongoDB n'est pas démarré

**Solution** :
```powershell
# Démarrer MongoDB
docker-compose up -d mongodb

# Attendre 10 secondes
Start-Sleep -Seconds 10

# Vérifier
docker ps | findstr mongodb
```

---

## ❌ Erreur : "No such file or directory: /data-generator/events_100k.json"

**Cause** : Le fichier n'est pas copié dans le conteneur

**Solution** :
```powershell
# Copier dans /tmp/ au lieu de /data-generator/
docker cp events_100k.json streaming-mongodb:/tmp/events_100k.json

# Importer depuis /tmp/
docker exec streaming-mongodb mongoimport --db streaming_analytics --collection events --file /tmp/events_100k.json --jsonArray --username admin --password admin123 --authenticationDatabase admin
```

---

## ✅ Vérification Complète

Après l'importation, vérifiez tout :

```powershell
# 1. Compter les événements
docker exec streaming-mongodb mongosh --username admin --password admin123 --authenticationDatabase admin --eval "use streaming_analytics; db.events.countDocuments()"

# 2. Compter les vidéos
docker exec streaming-mongodb mongosh --username admin --password admin123 --authenticationDatabase admin --eval "use streaming_analytics; db.videos.countDocuments()"

# 3. Voir un exemple d'événement
docker exec streaming-mongodb mongosh --username admin --password admin123 --authenticationDatabase admin --eval "use streaming_analytics; db.events.findOne()"
```

Résultats attendus :
- Events : `100000`
- Videos : `10000`

---

## 📞 Besoin d'Aide ?

Consultez le fichier `GUIDE_COMPLET.md` pour plus de détails.

