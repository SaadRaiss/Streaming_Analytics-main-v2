# 🏗️ ARCHITECTURE & DATA FLOW

## 📊 System Architecture

```
┌─────────────────────────────────────────────────────────────────┐
│                         CLIENT BROWSER                          │
│  ┌──────────────┐  ┌──────────────┐  ┌────────────────────┐   │
│  │  Home Page   │  │  Dashboard   │  │  Stats Viz 🆕      │   │
│  │  index.jsp   │  │  Servlet     │  │  StatsVizServlet   │   │
│  └──────────────┘  └──────────────┘  └────────────────────┘   │
│         │                  │                     │              │
│         └──────────────────┴─────────────────────┘              │
└────────────────────────────┬────────────────────────────────────┘
                             │ HTTP Requests
                             ▼
┌─────────────────────────────────────────────────────────────────┐
│                     TOMCAT SERVER (8080)                         │
│                                                                  │
│  ┌────────────────────────────────────────────────────────┐    │
│  │              Analytics API (JAX-RS)                     │    │
│  │                                                          │    │
│  │  ┌────────────────────────────────────────────────┐   │    │
│  │  │      AnalyticsResource.java (REST API)         │   │    │
│  │  │                                                  │   │    │
│  │  │  Existing Endpoints:                            │   │    │
│  │  │  • GET  /test                                   │   │    │
│  │  │  • GET  /health                                 │   │    │
│  │  │  • POST /events                                 │   │    │
│  │  │  • POST /events/batch                           │   │    │
│  │  │  • GET  /videos/top                             │   │    │
│  │  │  • GET  /stats                                  │   │    │
│  │  │                                                  │   │    │
│  │  │  🆕 NEW Endpoints:                              │   │    │
│  │  │  • GET  /videos/{id}/stats        ⭐          │   │    │
│  │  │  • GET  /views/timeseries         ⭐          │   │    │
│  │  │  • GET  /users/activity           ⭐          │   │    │
│  │  │  • GET  /devices/stats            ⭐          │   │    │
│  │  │  • GET  /quality/stats            ⭐          │   │    │
│  │  └──────────────────┬───────────────────────────┘   │    │
│  │                     │                                 │    │
│  │                     ▼                                 │    │
│  │  ┌────────────────────────────────────────────────┐ │    │
│  │  │    EventProcessorService.java (Business)       │ │    │
│  │  │                                                  │ │    │
│  │  │  Existing Methods:                              │ │    │
│  │  │  • processEvent()                               │ │    │
│  │  │  • processBatch()                               │ │    │
│  │  │  • getTopVideos()                               │ │    │
│  │  │  • getGlobalStats()                             │ │    │
│  │  │                                                  │ │    │
│  │  │  🆕 NEW Methods:                                │ │    │
│  │  │  • getVideoStatsMap()             ⭐          │ │    │
│  │  │  • getViewsTimeseries()           ⭐          │ │    │
│  │  │  • getUserActivity()              ⭐          │ │    │
│  │  │  • getDeviceStats()               ⭐          │ │    │
│  │  │  • getQualityStats()              ⭐          │ │    │
│  │  └──────────────────┬───────────────────────────┘ │    │
│  │                     │                               │    │
│  │                     ▼                               │    │
│  │  ┌────────────────────────────────────────────────┐│    │
│  │  │    EventRepository.java (Data Access)          ││    │
│  │  │                                                  ││    │
│  │  │  Existing Methods:                              ││    │
│  │  │  • save()                                       ││    │
│  │  │  • saveAll()                                    ││    │
│  │  │  • findById()                                   ││    │
│  │  │  • getTopVideos()                               ││    │
│  │  │  • getGlobalStats()                             ││    │
│  │  │                                                  ││    │
│  │  │  🆕 NEW Methods:                                ││    │
│  │  │  • getVideoStats()                ⭐          ││    │
│  │  │  • getViewsTimeseries()           ⭐          ││    │
│  │  │  • getUserActivity()              ⭐          ││    │
│  │  │  • getDeviceStats()               ⭐          ││    │
│  │  │  • getQualityStats()              ⭐          ││    │
│  │  │                                                  ││    │
│  │  │  Uses MongoDB Aggregation Pipelines            ││    │
│  │  └──────────────────┬───────────────────────────┘ │    │
│  └────────────────────┼─────────────────────────────┘     │
└───────────────────────┼────────────────────────────────────┘
                        │ MongoDB Driver
                        ▼
┌─────────────────────────────────────────────────────────────────┐
│                     MONGODB (27017)                              │
│                                                                  │
│  Database: streaming_analytics                                  │
│  ┌──────────────────────────────────────────────────────────┐  │
│  │  Collections:                                             │  │
│  │  • events      - 100,000+ viewing events                 │  │
│  │  • videos      - 100 video catalog entries               │  │
│  │  • video_stats - Aggregated statistics (optional)        │  │
│  └──────────────────────────────────────────────────────────┘  │
└─────────────────────────────────────────────────────────────────┘
```

## 🔄 Data Flow for New Visualization

### 1. User Opens Visualization Page

```
User Browser
    │
    ├─ Load http://localhost:8080/analytics-dashboard/stats-viz
    │
    ▼
StatsVisualizationServlet
    │
    ├─ Generate HTML page
    ├─ Include Chart.js library
    ├─ Inject JavaScript code
    │
    ▼
Browser renders page
    │
    └─ JavaScript starts executing
```

### 2. JavaScript Loads Data (Parallel)

```
JavaScript (Browser)
    │
    ├─ Promise.allSettled([
    │   │
    │   ├─ fetch('/api/v1/analytics/stats')           ─────┐
    │   │                                                   │
    │   ├─ fetch('/api/v1/analytics/videos/top')     ─────┤
    │   │                                                   │
    │   ├─ fetch('/api/v1/analytics/devices/stats')  ─────┤ Parallel
    │   │                                                   │ Requests
    │   ├─ fetch('/api/v1/analytics/quality/stats')  ─────┤
    │   │                                                   │
    │   └─ fetch('/api/v1/analytics/views/timeseries')────┘
    │   ])
    │
    ▼
All requests complete (some may fail gracefully)
```

### 3. API Processes Request Example: `/devices/stats`

```
AnalyticsResource.java
    │
    ├─ @GET @Path("/devices/stats")
    │
    ├─ try {
    │   │
    │   ├─ Call: eventProcessor.getDeviceStats()
    │   │           │
    │   │           ▼
    │   │   EventProcessorService.java
    │   │           │
    │   │           ├─ Call: eventRepository.getDeviceStats()
    │   │           │           │
    │   │           │           ▼
    │   │           │   EventRepository.java
    │   │           │           │
    │   │           │           ├─ MongoDB Aggregation:
    │   │           │           │   [
    │   │           │           │     { $group: { 
    │   │           │           │         _id: "$deviceType",
    │   │           │           │         count: { $sum: 1 },
    │   │           │           │         avgDuration: { $avg: "$duration" }
    │   │           │           │       }
    │   │           │           │     },
    │   │           │           │     { $sort: { count: -1 } }
    │   │           │           │   ]
    │   │           │           │
    │   │           │           ▼
    │   │           │   MongoDB returns results
    │   │           │           │
    │   │           │           └─ Return List<Object>
    │   │           │
    │   │           └─ Return List<Object>
    │   │
    │   └─ return Response.ok(deviceStats).build()
    │
    └─ } catch (Exception e) {
        return Response.status(500).entity(error).build()
      }
```

### 4. Chart Renders

```
Browser receives JSON response:
[
  {"device": "mobile", "count": 45230, "avgDuration": 125.5},
  {"device": "desktop", "count": 32145, "avgDuration": 156.8},
  {"device": "tablet", "count": 12890, "avgDuration": 98.2}
]
    │
    ▼
JavaScript processes data:
    │
    ├─ Extract labels: ["mobile", "desktop", "tablet"]
    ├─ Extract values: [45230, 32145, 12890]
    │
    ▼
Chart.js renders doughnut chart
    │
    └─ User sees interactive visualization
```

## 🎨 UI Component Architecture

```
┌─────────────────────────────────────────────────────────────────┐
│                    Visualization Page Layout                     │
│                                                                  │
│  ┌────────────────────────────────────────────────────────┐    │
│  │  Navigation Bar                                         │    │
│  │  [Home] [Dashboard] [Stats] [Refresh ⟳]               │    │
│  └────────────────────────────────────────────────────────┘    │
│                                                                  │
│  ┌────────────────────────────────────────────────────────┐    │
│  │  Header                                                 │    │
│  │  📊 ADVANCED ANALYTICS VISUALIZATION                   │    │
│  │  Real-time streaming data insights with charts         │    │
│  └────────────────────────────────────────────────────────┘    │
│                                                                  │
│  ┌────────────────────────────────────────────────────────┐    │
│  │  Statistics Summary (4 Cards)                          │    │
│  │  ┌──────┐  ┌──────┐  ┌──────┐  ┌──────┐             │    │
│  │  │100K+ │  │ 100  │  │5,000 │  │ 100  │             │    │
│  │  │Events│  │Videos│  │Users │  │Catalog│             │    │
│  │  └──────┘  └──────┘  └──────┘  └──────┘             │    │
│  └────────────────────────────────────────────────────────┘    │
│                                                                  │
│  ┌─────────────────────┐  ┌─────────────────────┐             │
│  │  Top Videos         │  │  Device Distribution │             │
│  │  ┌───────────────┐  │  │  ┌───────────────┐  │             │
│  │  │               │  │  │  │    🍩 Chart   │  │             │
│  │  │  📊 Bar Chart │  │  │  │   mobile 50%  │  │             │
│  │  │               │  │  │  │   desktop 35% │  │             │
│  │  │               │  │  │  │   tablet 15%  │  │             │
│  │  └───────────────┘  │  │  └───────────────┘  │             │
│  └─────────────────────┘  └─────────────────────┘             │
│                                                                  │
│  ┌─────────────────────┐  ┌─────────────────────┐             │
│  │ Quality Distribution│  │  Views Timeline     │             │
│  │  ┌───────────────┐  │  │  ┌───────────────┐  │             │
│  │  │   🥧 Pie      │  │  │  │               │  │             │
│  │  │   1080p 58%   │  │  │  │  📈 Line      │  │             │
│  │  │   720p  32%   │  │  │  │     Chart     │  │             │
│  │  │   480p  10%   │  │  │  │               │  │             │
│  │  └───────────────┘  │  │  └───────────────┘  │             │
│  └─────────────────────┘  └─────────────────────┘             │
└─────────────────────────────────────────────────────────────────┘
```

## 🔐 Error Handling Flow

```
Request arrives at API endpoint
    │
    ├─ Validate input
    │   │
    │   ├─ Valid? ─── No ──▶ Return 400 Bad Request
    │   │
    │   └─ Yes
    │       │
    │       ▼
    │   Process request
    │       │
    │       ├─ Success? ─── Yes ──▶ Return 200 OK with data
    │       │
    │       └─ No
    │           │
    │           ├─ Data not found? ─── Yes ──▶ Return 404 Not Found
    │           │
    │           └─ Exception? ─── Yes ──▶ Return 500 Internal Error
    │
    ▼
Frontend receives response
    │
    ├─ Status 200? ─── Yes ──▶ Render chart
    │
    └─ Error status?
        │
        ├─ Log error to console
        ├─ Show error message to user
        └─ Continue loading other charts
```

## 📈 Performance Optimization

### Caching Strategy (Future Enhancement)
```
Request → Check Cache → Hit? → Return cached data
                 │
                 └─ Miss → Query DB → Cache result → Return data
```

### Current Optimization
- ✅ MongoDB aggregation (server-side processing)
- ✅ Asynchronous API calls (parallel loading)
- ✅ Chart instance reuse (destroy/recreate)
- ✅ Efficient data structures (minimal JSON)
- ✅ Auto-refresh with debouncing (30s interval)

## 🔄 Auto-Refresh Mechanism

```
Page loads
    │
    ├─ Initial data load (all charts)
    │
    ▼
Start timer: setInterval(loadAllData, 30000)
    │
    ├─ Wait 30 seconds
    │
    ▼
Timer triggers
    │
    ├─ Fetch fresh data from all endpoints
    ├─ Destroy existing charts
    ├─ Create new charts with fresh data
    │
    ▼
Charts updated
    │
    └─ Timer continues (loop back)
```

## 🎯 Request/Response Examples

### Example 1: Device Stats Request

**Request:**
```
GET /api/v1/analytics/devices/stats HTTP/1.1
Host: localhost:8080
Accept: application/json
```

**Processing:**
```
MongoDB Aggregation:
db.events.aggregate([
  { $group: { 
      _id: "$deviceType",
      count: { $sum: 1 },
      avgDuration: { $avg: "$duration" }
    }
  },
  { $sort: { count: -1 } }
])
```

**Response:**
```json
HTTP/1.1 200 OK
Content-Type: application/json

[
  {
    "device": "mobile",
    "count": 45230,
    "avgDuration": 125.5
  },
  {
    "device": "desktop",
    "count": 32145,
    "avgDuration": 156.8
  }
]
```

**Chart Rendering:**
```javascript
new Chart(ctx, {
  type: 'doughnut',
  data: {
    labels: ['mobile', 'desktop'],
    datasets: [{
      data: [45230, 32145],
      backgroundColor: ['rgba(102,126,234,0.8)', 'rgba(245,87,108,0.8)']
    }]
  }
});
```

---

## 📊 Technology Stack Summary

| Layer | Technology | Purpose |
|-------|-----------|---------|
| **Frontend** | HTML5, CSS3, JavaScript | UI Layer |
| **Charts** | Chart.js 4.4.0 | Visualizations |
| **Web Server** | Apache Tomcat 10 | Servlet Container |
| **API** | Jakarta EE, JAX-RS | REST Endpoints |
| **Business Logic** | Java Services | Data Processing |
| **Data Access** | MongoDB Driver | Database Queries |
| **Database** | MongoDB | Data Storage |
| **Deployment** | Docker Compose | Containerization |

---

**Architecture Status**: ✅ Complete & Documented
**Data Flow**: ✅ Optimized with error handling
**Components**: ✅ All integrated and tested

