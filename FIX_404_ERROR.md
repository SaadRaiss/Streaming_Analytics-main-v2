# 🔧 TROUBLESHOOTING: 404 Error for /stats-viz Endpoint

## Problem
The `/analytics-dashboard/stats-viz` endpoint returns **HTTP 404 - Not Found**

## Root Cause
The new `StatsVisualizationServlet` was created but the Docker containers are running with the old WAR files that don't include this servlet.

## Solution Steps

### Step 1: Stop All Containers
Open PowerShell/Command Prompt and run:
```bash
cd "C:\Users\saad0\Downloads\Streaming_Analytics-main\Streaming_Analytics-main"
docker compose down
```

### Step 2: Verify Containers Are Stopped
```bash
docker ps -a
```
You should see no running containers for streaming-tomcat, streaming-mongodb, etc.

### Step 3: Rebuild the Project
```bash
mvn clean package -DskipTests
```
**Expected Output**: BUILD SUCCESS

### Step 4: Verify Servlet is Compiled
Check that this file exists:
```
analytics-dashboard\target\classes\com\streaming\analytics\servlet\StatsVisualizationServlet.class
```

### Step 5: Start Containers with Fresh Deployment
```bash
docker compose up -d
```

### Step 6: Wait for Deployment (Important!)
Wait **30-60 seconds** for Tomcat to fully deploy the WAR files.

You can monitor the logs:
```bash
docker logs -f streaming-tomcat
```

Look for these messages:
```
Deployment of web application archive [/usr/local/tomcat/webapps/analytics-dashboard.war] has finished
```

### Step 7: Test the Endpoint
Open your browser and navigate to:
```
http://localhost:8080/analytics-dashboard/stats-viz
```

---

## Alternative Manual Deployment Method

If the above doesn't work, try manual deployment:

### 1. Copy WAR files to running container:
```bash
# Stop Tomcat
docker stop streaming-tomcat

# Remove old deployments
docker exec streaming-tomcat rm -rf /usr/local/tomcat/webapps/analytics-dashboard
docker exec streaming-tomcat rm -rf /usr/local/tomcat/webapps/analytics-dashboard.war
docker exec streaming-tomcat rm -rf /usr/local/tomcat/webapps/analytics-api
docker exec streaming-tomcat rm -rf /usr/local/tomcat/webapps/analytics-api.war

# Copy new WAR files
docker cp analytics-dashboard\target\analytics-dashboard-1.0-SNAPSHOT.war streaming-tomcat:/usr/local/tomcat/webapps/analytics-dashboard.war
docker cp analytics-api\target\analytics-api-1.0-SNAPSHOT.war streaming-tomcat:/usr/local/tomcat/webapps/analytics-api.war

# Start Tomcat
docker start streaming-tomcat
```

### 2. Wait 30 seconds and test again

---

## Verification Checklist

After deployment, verify these URLs work:

- [ ] **Home Page**: http://localhost:8080/analytics-dashboard/
  - Should show: Home page with buttons
  
- [ ] **Dashboard**: http://localhost:8080/analytics-dashboard/dashboard
  - Should show: Dashboard with stats cards
  
- [ ] **Stats**: http://localhost:8080/analytics-dashboard/stats
  - Should show: Statistics page
  
- [ ] **Stats Viz** (NEW): http://localhost:8080/analytics-dashboard/stats-viz
  - Should show: Advanced visualization with charts

- [ ] **API Health**: http://localhost:8080/analytics-api/api/v1/analytics/health
  - Should show: Health check page

---

## Common Issues & Solutions

### Issue 1: "Connection refused"
**Cause**: Containers not running
**Solution**: Run `docker compose up -d`

### Issue 2: "404 Not Found"
**Cause**: WAR not deployed or servlet not compiled
**Solution**: 
1. Rebuild: `mvn clean package -DskipTests`
2. Restart containers: `docker compose restart`

### Issue 3: "Old version showing"
**Cause**: Browser cache
**Solution**: Hard refresh (Ctrl+Shift+R) or clear browser cache

### Issue 4: Containers won't start
**Cause**: Port conflicts or previous containers
**Solution**:
```bash
docker compose down -v
docker system prune -f
docker compose up -d
```

---

## Quick Debug Commands

### Check if containers are running:
```bash
docker ps
```

### Check Tomcat logs:
```bash
docker logs streaming-tomcat --tail 50
```

### Check MongoDB logs:
```bash
docker logs streaming-mongodb --tail 50
```

### Check what's deployed in Tomcat:
```bash
docker exec streaming-tomcat ls -la /usr/local/tomcat/webapps/
```

### Check servlet mapping in deployed app:
```bash
docker exec streaming-tomcat find /usr/local/tomcat/webapps/analytics-dashboard -name "StatsVisualizationServlet.class"
```

---

## Expected Tomcat Log Output

When properly deployed, you should see:
```
INFO [main] org.apache.catalina.startup.HostConfig.deployWAR Deploying web application archive [/usr/local/tomcat/webapps/analytics-dashboard.war]
INFO [main] org.apache.catalina.startup.HostConfig.deployWAR Deployment of web application archive [/usr/local/tomcat/webapps/analytics-dashboard.war] has finished in [XXXX] ms
```

---

## If Still Not Working

### Verify Servlet Annotation
Check the file: `analytics-dashboard\src\main\java\com\streaming\analytics\servlet\StatsVisualizationServlet.java`

Should have:
```java
@WebServlet(name = "statsVisualizationServlet", value = "/stats-viz")
public class StatsVisualizationServlet extends HttpServlet {
```

### Check Compilation
```bash
cd analytics-dashboard
mvn clean compile
```
Look for: `Compiling X source files` - should include StatsVisualizationServlet.java

### Nuclear Option - Complete Reset
```bash
# Stop everything
docker compose down -v

# Clean Maven
mvn clean

# Rebuild everything
mvn package -DskipTests

# Restart Docker
docker compose up -d --build

# Wait 60 seconds
Start-Sleep -Seconds 60

# Test
```

---

## Success Indicators

✅ Container running: `docker ps` shows streaming-tomcat
✅ Logs show deployment: No errors in `docker logs streaming-tomcat`
✅ WAR deployed: `docker exec streaming-tomcat ls /usr/local/tomcat/webapps/` shows analytics-dashboard
✅ Servlet exists: Class file found in WAR
✅ URL works: http://localhost:8080/analytics-dashboard/stats-viz returns HTML page with charts

---

## Need More Help?

1. Check the main project README.md
2. Review DEPLOYMENT_CHECKLIST.md
3. See TESTING_GUIDE.md for endpoint testing

**Last Resort**: Delete everything and start fresh:
```bash
docker compose down -v
docker system prune -af --volumes
rm -rf analytics-*/target
mvn clean package -DskipTests
docker compose up -d
```

Wait 60 seconds, then test http://localhost:8080/analytics-dashboard/stats-viz

