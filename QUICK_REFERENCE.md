# 🎯 QUICK REFERENCE - Stats Visualization

## 📍 Key URLs

| Page | URL |
|------|-----|
| **Home** | http://localhost:8080/analytics-dashboard/ |
| **Dashboard** | http://localhost:8080/analytics-dashboard/dashboard |
| **Basic Stats** | http://localhost:8080/analytics-dashboard/stats |
| **🆕 Charts & Graphs** | http://localhost:8080/analytics-dashboard/stats-viz |
| **API Health** | http://localhost:8080/analytics-api/api/v1/analytics/health |

## 🔌 New API Endpoints

### 1. Video Stats
```
GET /api/v1/analytics/videos/{videoId}/stats
```
Returns: views, duration, unique users, avg duration

### 2. Timeline Data
```
GET /api/v1/analytics/views/timeseries
```
Returns: views grouped by date (30 days)

### 3. User Activity
```
GET /api/v1/analytics/users/activity
```
Returns: top 10 active users

### 4. Device Stats
```
GET /api/v1/analytics/devices/stats
```
Returns: breakdown by device type

### 5. Quality Stats
```
GET /api/v1/analytics/quality/stats
```
Returns: breakdown by video quality

## 📊 Chart Types

| Chart | Type | Endpoint |
|-------|------|----------|
| Top Videos | Bar | `/videos/top` |
| Devices | Doughnut | `/devices/stats` |
| Quality | Pie | `/quality/stats` |
| Timeline | Line | `/views/timeseries` |

## 🚀 Quick Deploy

```bash
# Navigate to project
cd "C:\Users\saad0\Downloads\Streaming_Analytics-main\Streaming_Analytics-main"

# Build
mvn clean package -DskipTests

# Deploy
docker-compose up -d

# Wait 30 seconds, then access:
# http://localhost:8080/analytics-dashboard/stats-viz
```

## 🧪 Quick Test

```bash
# Test global stats
curl http://localhost:8080/analytics-api/api/v1/analytics/stats

# Test device stats (NEW)
curl http://localhost:8080/analytics-api/api/v1/analytics/devices/stats
```

## ✅ Features Checklist

- [x] 5 new API endpoints
- [x] 4 interactive charts
- [x] Error handling at all layers
- [x] Auto-refresh (30s)
- [x] Manual refresh button
- [x] Responsive design
- [x] Navigation integration
- [x] Statistics summary cards

## 🛡️ Error Handling

All endpoints return appropriate HTTP status codes:
- **200** - Success
- **400** - Bad Request (invalid input)
- **404** - Not Found (no data)
- **500** - Internal Server Error

## 📚 Documentation Files

1. **IMPLEMENTATION_SUMMARY.md** - Complete overview
2. **STATS_VISUALIZATION_GUIDE.md** - Detailed guide
3. **TESTING_GUIDE.md** - Testing instructions
4. **QUICK_REFERENCE.md** - This file

## 🎨 UI Navigation

```
Home Page
  ├─ Dashboard
  │   └─ Stats
  │       └─ Advanced Visualization ⭐
  └─ View Charts (Direct) ⭐
```

## 💡 Key Technologies

- **Backend**: Jakarta EE, JAX-RS
- **Database**: MongoDB
- **Charts**: Chart.js 4.4.0
- **Design**: Modern glassmorphism UI
- **Deployment**: Docker Compose

## ⚡ Performance

- **Auto-refresh**: Every 30 seconds
- **Data loading**: Asynchronous
- **Chart updates**: Non-blocking
- **MongoDB**: Optimized aggregations

## 🔧 Troubleshooting

### Charts not loading?
1. Check API endpoints respond
2. Open browser console
3. Verify MongoDB has data

### No data in charts?
1. Run data generator
2. Check MongoDB collections
3. Test API endpoints

### 404 errors?
1. Check Tomcat is running
2. Verify WAR files deployed
3. Review docker logs

## 📞 Quick Help

- **Detailed Guide**: See STATS_VISUALIZATION_GUIDE.md
- **Testing**: See TESTING_GUIDE.md
- **Overview**: See IMPLEMENTATION_SUMMARY.md

## ✨ What's New?

✅ **Video-specific statistics endpoint**
✅ **Device distribution visualization**
✅ **Quality distribution chart**
✅ **Timeline views chart**
✅ **User activity tracking**
✅ **Auto-refresh functionality**
✅ **Comprehensive error handling**
✅ **Mobile-responsive design**

---

**Status**: ✅ Production Ready
**Build**: ✅ Successful
**Deployment**: Ready via docker-compose

