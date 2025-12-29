# 🚀 Quick Testing Guide - Stats Visualization

## ✅ Build Status
- **Compilation**: ✅ SUCCESS
- **Packaging**: ✅ SUCCESS  
- **WAR Files**: ✅ Generated

## 🎯 Quick Start

### 1. Deploy the Application
```bash
cd "C:\Users\saad0\Downloads\Streaming_Analytics-main\Streaming_Analytics-main"
docker-compose up -d
```

### 2. Wait for Services
Wait about 30 seconds for all services to start properly.

### 3. Access the Application

#### Main Pages:
- **Home**: http://localhost:8080/analytics-dashboard/
- **Dashboard**: http://localhost:8080/analytics-dashboard/dashboard
- **Basic Stats**: http://localhost:8080/analytics-dashboard/stats
- **📊 NEW! Advanced Visualization**: http://localhost:8080/analytics-dashboard/stats-viz

## 🧪 Testing New Endpoints

### Global Statistics
```bash
curl http://localhost:8080/analytics-api/api/v1/analytics/stats
```
**Expected Response:**
```json
{
  "totalEvents": 100000,
  "totalVideos": 100,
  "totalUsers": 5000,
  "videosCatalog": 100
}
```

### Top Videos
```bash
curl http://localhost:8080/analytics-api/api/v1/analytics/videos/top?limit=5
```

### Video Specific Stats (NEW!)
```bash
# Replace {videoId} with an actual video ID from your data
curl http://localhost:8080/analytics-api/api/v1/analytics/videos/video001/stats
```
**Expected Response:**
```json
{
  "videoId": "video001",
  "totalViews": 1543,
  "totalDuration": 125430,
  "uniqueUsers": 892,
  "avgDuration": 81.3
}
```

### Device Statistics (NEW!)
```bash
curl http://localhost:8080/analytics-api/api/v1/analytics/devices/stats
```
**Expected Response:**
```json
[
  {"device": "mobile", "count": 45230, "avgDuration": 125.5},
  {"device": "desktop", "count": 32145, "avgDuration": 156.8}
]
```

### Quality Statistics (NEW!)
```bash
curl http://localhost:8080/analytics-api/api/v1/analytics/quality/stats
```

### Views Timeseries (NEW!)
```bash
curl http://localhost:8080/analytics-api/api/v1/analytics/views/timeseries
```

### User Activity (NEW!)
```bash
curl http://localhost:8080/analytics-api/api/v1/analytics/users/activity
```

## 🎨 Visual Testing

### 1. Open Advanced Visualization
Navigate to: http://localhost:8080/analytics-dashboard/stats-viz

### 2. Verify Charts Load
You should see 4 interactive charts:
- ✅ **Top Videos Bar Chart** (top-left)
- ✅ **Device Distribution Doughnut Chart** (top-right)
- ✅ **Quality Distribution Pie Chart** (bottom-left)
- ✅ **Views Timeline Line Chart** (bottom-right)

### 3. Check Statistics Cards
At the top, verify 4 stat cards display:
- Total Events
- Unique Videos
- Active Users
- Video Catalog

### 4. Test Interactions
- Hover over charts to see tooltips
- Click refresh button to reload data
- Verify auto-refresh works (30 seconds)
- Test navigation buttons

## 🛡️ Error Handling Tests

### Test Invalid Video ID
```bash
curl http://localhost:8080/analytics-api/api/v1/analytics/videos/invalid999/stats
```
**Expected**: 404 with error message

### Test Empty Video ID
```bash
curl http://localhost:8080/analytics-api/api/v1/analytics/videos//stats
```
**Expected**: 400 Bad Request

### Test When No Data
If no data exists, endpoints should return empty arrays or appropriate messages.

## 📱 Responsive Testing

### Desktop View
- Open in Chrome/Edge/Firefox at full screen
- All 4 charts should be visible in a 2x2 grid
- Navigation buttons aligned properly

### Tablet View (768px)
- Charts stack in single column
- Everything remains readable
- Touch interactions work

### Mobile View (480px)
- Single column layout
- Charts resize appropriately
- Buttons stack vertically

## 🔄 Data Flow Testing

### 1. Generate Data (if needed)
```bash
docker exec -it tomcat java -jar /usr/local/tomcat/data-generator.jar 1000
```

### 2. Verify Data in MongoDB
```bash
docker exec -it mongodb mongosh -u admin -p admin123 --authenticationDatabase admin
```
```javascript
use streaming_analytics
db.events.countDocuments()
db.videos.countDocuments()
```

### 3. Check API Returns Data
```bash
curl http://localhost:8080/analytics-api/api/v1/analytics/stats
```

### 4. Verify UI Shows Data
Open visualization page and verify charts populate with data.

## ✨ Feature Checklist

### New Endpoints (5):
- [x] `/videos/{id}/stats` - Video specific statistics
- [x] `/views/timeseries` - Views over time
- [x] `/users/activity` - User activity distribution
- [x] `/devices/stats` - Device breakdown
- [x] `/quality/stats` - Quality distribution

### UI Components (4 Charts):
- [x] Top Videos Bar Chart
- [x] Device Distribution Doughnut Chart
- [x] Quality Distribution Pie Chart
- [x] Views Timeline Line Chart

### Navigation Integration:
- [x] Link from home page
- [x] Link from dashboard
- [x] Link from stats page
- [x] Back navigation working

### Error Handling:
- [x] API input validation
- [x] Try-catch at all layers
- [x] User-friendly error messages
- [x] Graceful chart failures
- [x] Empty data handling

### Performance:
- [x] Efficient MongoDB aggregations
- [x] Asynchronous data loading
- [x] Chart instance management
- [x] Auto-refresh mechanism

## 📊 Expected Behavior

### On First Load:
1. "Loading statistics..." appears
2. Statistics cards populate first
3. Charts render one by one
4. Any failures show error message inline
5. Other charts continue loading

### On Refresh:
1. All data reloads
2. Charts destroy and recreate
3. Smooth transitions
4. No page flicker

### On Auto-Refresh (every 30s):
1. Automatic data reload
2. Charts update in place
3. No user disruption

## 🐛 Common Issues & Solutions

### Issue: Charts not loading
**Solution**: 
- Check browser console for errors
- Verify API endpoints are accessible
- Ensure Chart.js CDN is loading

### Issue: No data in charts
**Solution**:
- Run data generator
- Check MongoDB has data
- Verify API returns non-empty responses

### Issue: Styling issues
**Solution**:
- Clear browser cache
- Hard refresh (Ctrl+Shift+R)
- Check CSS is loading

### Issue: 404 errors
**Solution**:
- Verify Tomcat is running
- Check WAR files deployed
- Review docker-compose logs

## 🎯 Success Criteria

✅ Application builds without errors
✅ All endpoints return valid JSON
✅ Charts render with data
✅ Error handling works correctly
✅ Navigation between pages works
✅ Responsive design functions
✅ Auto-refresh operates
✅ Manual refresh works

## 📞 Need Help?

Check these files for detailed documentation:
- `STATS_VISUALIZATION_GUIDE.md` - Complete implementation guide
- `README.md` - General project documentation
- `GUIDE_COMPLET_FINAL.md` - Full setup guide

## 🎉 You're Done!

If all tests pass, your stats visualization is fully functional and ready for use!

Key URLs to remember:
- Visualization: http://localhost:8080/analytics-dashboard/stats-viz
- API Docs: Check STATS_VISUALIZATION_GUIDE.md
- Troubleshooting: See common issues section above

