# 🔧 COMMANDES MONGODB - AIDE-MÉMOIRE

## ✅ Vérifier que MongoDB fonctionne

```powershell
# Vérifier si le conteneur est démarré
docker ps | findstr mongodb

# Voir les logs de MongoDB
docker logs streaming-mongodb

# Tester la connexion
docker exec streaming-mongodb mongosh --username admin --password admin123 --authenticationDatabase admin --eval "db.version()"
```

---

## 📥 Importer les Données (Méthode Correcte)

### Étape 1 : Copier les fichiers dans le conteneur
```powershell
docker cp events_100k.json streaming-mongodb:/tmp/events_100k.json
docker cp videos_catalog.json streaming-mongodb:/tmp/videos_catalog.json
```

### Étape 2 : Vérifier que les fichiers sont copiés
```powershell
docker exec streaming-mongodb ls -lh /tmp/*.json
```

### Étape 3 : Importer dans MongoDB
```powershell
# Importer les événements
docker exec streaming-mongodb mongoimport `
  --db streaming_analytics `
  --collection events `
  --file /tmp/events_100k.json `
  --jsonArray `
  --username admin `
  --password admin123 `
  --authenticationDatabase admin

# Importer les vidéos
docker exec streaming-mongodb mongoimport `
  --db streaming_analytics `
  --collection videos `
  --file /tmp/videos_catalog.json `
  --jsonArray `
  --username admin `
  --password admin123 `
  --authenticationDatabase admin
```

---

## 🔍 Vérifier les Données Importées

```powershell
# Compter les événements
docker exec streaming-mongodb mongosh `
  --username admin --password admin123 --authenticationDatabase admin `
  --eval "use streaming_analytics; db.events.countDocuments()"

# Compter les vidéos
docker exec streaming-mongodb mongosh `
  --username admin --password admin123 --authenticationDatabase admin `
  --eval "use streaming_analytics; db.videos.countDocuments()"

# Voir un exemple d'événement
docker exec streaming-mongodb mongosh `
  --username admin --password admin123 --authenticationDatabase admin `
  --eval "use streaming_analytics; db.events.findOne()"

# Voir un exemple de vidéo
docker exec streaming-mongodb mongosh `
  --username admin --password admin123 --authenticationDatabase admin `
  --eval "use streaming_analytics; db.videos.findOne()"
```

Résultats attendus :
- **Events** : 100000
- **Videos** : 10000

---

## 🗑️ Supprimer les Données (pour recommencer)

```powershell
# Supprimer tous les événements
docker exec streaming-mongodb mongosh `
  --username admin --password admin123 --authenticationDatabase admin `
  --eval "use streaming_analytics; db.events.deleteMany({})"

# Supprimer toutes les vidéos
docker exec streaming-mongodb mongosh `
  --username admin --password admin123 --authenticationDatabase admin `
  --eval "use streaming_analytics; db.videos.deleteMany({})"

# Supprimer toute la base de données
docker exec streaming-mongodb mongosh `
  --username admin --password admin123 --authenticationDatabase admin `
  --eval "use streaming_analytics; db.dropDatabase()"
```

---

## 🔄 Redémarrer MongoDB

```powershell
# Redémarrer le conteneur
docker-compose restart mongodb

# Arrêter puis redémarrer
docker-compose stop mongodb
docker-compose start mongodb

# Voir les logs pendant le démarrage
docker logs -f streaming-mongodb
```

---

## 🐛 Dépannage Erreurs Courantes

### ❌ Erreur : "Authentication failed"
**Cause** : Mauvais identifiants
**Solution** : Utilisez toujours :
- Username : `admin`
- Password : `admin123`
- Auth DB : `admin`

### ❌ Erreur : "No such file or directory"
**Cause** : Le fichier n'est pas dans le conteneur
**Solution** :
```powershell
# Copier d'abord dans /tmp/
docker cp events_100k.json streaming-mongodb:/tmp/events_100k.json
# Puis importer depuis /tmp/
docker exec ... --file /tmp/events_100k.json ...
```

### ❌ Erreur : "Connection refused"
**Cause** : MongoDB n'est pas démarré
**Solution** :
```powershell
docker-compose up -d mongodb
Start-Sleep -Seconds 10
```

### ❌ Erreur : "JSONArray option is set but input is not an array"
**Cause** : Le fichier JSON n'est pas un tableau
**Solution** : Vérifiez que le fichier commence par `[` et finit par `]`

---

## 📊 Requêtes Utiles

### Top 10 des vidéos les plus vues
```powershell
docker exec streaming-mongodb mongosh `
  --username admin --password admin123 --authenticationDatabase admin `
  --eval "use streaming_analytics; db.events.aggregate([
    { \$match: { action: 'WATCH' } },
    { \$group: { _id: '\$videoId', count: { \$sum: 1 } } },
    { \$sort: { count: -1 } },
    { \$limit: 10 }
  ])"
```

### Nombre d'événements par action
```powershell
docker exec streaming-mongodb mongosh `
  --username admin --password admin123 --authenticationDatabase admin `
  --eval "use streaming_analytics; db.events.aggregate([
    { \$group: { _id: '\$action', count: { \$sum: 1 } } }
  ])"
```

### Nombre d'utilisateurs uniques
```powershell
docker exec streaming-mongodb mongosh `
  --username admin --password admin123 --authenticationDatabase admin `
  --eval "use streaming_analytics; db.events.distinct('userId').length"
```

---

## 🔗 Accès Web à MongoDB

Ouvrez **Mongo Express** dans votre navigateur :
```
http://localhost:8081/
```

Navigation :
1. Cliquez sur `streaming_analytics`
2. Cliquez sur `events` ou `videos`
3. Explorez les données visuellement

---

## 💡 Commandes Rapides (Copy-Paste)

### Tout en une commande (Importation complète)
```powershell
# Copier les fichiers
docker cp events_100k.json streaming-mongodb:/tmp/events_100k.json; docker cp videos_catalog.json streaming-mongodb:/tmp/videos_catalog.json

# Importer tout
docker exec streaming-mongodb mongoimport --db streaming_analytics --collection events --file /tmp/events_100k.json --jsonArray --username admin --password admin123 --authenticationDatabase admin; docker exec streaming-mongodb mongoimport --db streaming_analytics --collection videos --file /tmp/videos_catalog.json --jsonArray --username admin --password admin123 --authenticationDatabase admin

# Vérifier
docker exec streaming-mongodb mongosh --username admin --password admin123 --authenticationDatabase admin --eval "use streaming_analytics; print('Events:', db.events.countDocuments()); print('Videos:', db.videos.countDocuments())"
```

---

## 📞 Informations de Connexion

| Paramètre | Valeur |
|-----------|--------|
| **Host** | localhost |
| **Port** | 27017 |
| **Database** | streaming_analytics |
| **Username** | admin |
| **Password** | admin123 |
| **Auth DB** | admin |
| **Collections** | events, videos |

---

## ✅ Checklist Validation

- [ ] MongoDB démarre sans erreur : `docker ps | findstr mongodb`
- [ ] Fichiers JSON copiés : `docker exec streaming-mongodb ls /tmp/*.json`
- [ ] Données importées : 100000 events, 10000 videos
- [ ] Connexion fonctionne : Mongo Express accessible sur port 8081
- [ ] Requêtes fonctionnent : L'API peut lire les données

---

📖 Pour plus d'aide, consultez : **GUIDE_COMPLET.md**

