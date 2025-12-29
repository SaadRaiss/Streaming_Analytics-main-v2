package com.streaming.analytics.servlet;

import jakarta.servlet.http.*;
import jakarta.servlet.annotation.*;
import java.io.*;

@WebServlet(name = "statsVisualizationServlet", value = "/stats-viz")
public class StatsVisualizationServlet extends HttpServlet {

    public void doGet(HttpServletRequest request, HttpServletResponse response) throws IOException {
        response.setContentType("text/html;charset=UTF-8");
        PrintWriter out = response.getWriter();

        out.println("<!DOCTYPE html>");
        out.println("<html lang='fr'>");
        out.println("<head>");
        out.println("<meta charset='UTF-8'>");
        out.println("<meta name='viewport' content='width=device-width, initial-scale=1.0'>");
        out.println("<meta http-equiv='Cache-Control' content='no-cache, no-store, must-revalidate'>");
        out.println("<title>Statistics Visualization - Streaming Analytics</title>");
        out.println("<link href='https://fonts.googleapis.com/css2?family=Poppins:wght@300;400;500;600;700;800;900&display=swap' rel='stylesheet'>");
        out.println("<script src='https://cdn.jsdelivr.net/npm/chart.js@4.4.0/dist/chart.umd.min.js'></script>");

        out.println("<style>");
        out.println("*{margin:0;padding:0;box-sizing:border-box;}");
        out.println(":root{");
        out.println("--primary-gradient:linear-gradient(135deg,#667eea 0%,#764ba2 100%);");
        out.println("--secondary-gradient:linear-gradient(135deg,#f093fb 0%,#f5576c 100%);");
        out.println("--accent-gradient:linear-gradient(135deg,#4facfe 0%,#00f2fe 100%);");
        out.println("--dark-bg:#0a0e27;");
        out.println("--card-bg:rgba(255,255,255,0.03);");
        out.println("--card-border:rgba(255,255,255,0.1);");
        out.println("--text-primary:#ffffff;");
        out.println("--text-secondary:#a0aec0;");
        out.println("--shadow-color:rgba(0,0,0,0.5);");
        out.println("}");

        out.println("body{");
        out.println("font-family:'Poppins','Inter','Segoe UI',system-ui,sans-serif;");
        out.println("background:var(--dark-bg);");
        out.println("color:var(--text-primary);");
        out.println("min-height:100vh;");
        out.println("padding:20px;");
        out.println("position:relative;");
        out.println("-webkit-font-smoothing:antialiased;");
        out.println("}");

        out.println("body::before{");
        out.println("content:'';position:fixed;top:0;left:0;width:100%;height:100%;");
        out.println("background:radial-gradient(circle at 30% 50%,rgba(102,126,234,0.15) 0%,transparent 50%),");
        out.println("radial-gradient(circle at 70% 80%,rgba(245,87,108,0.15) 0%,transparent 50%);");
        out.println("animation:gradientShift 15s ease infinite;pointer-events:none;z-index:0;");
        out.println("}");

        out.println("@keyframes gradientShift{");
        out.println("0%,100%{opacity:1;transform:scale(1) rotate(0deg);}");
        out.println("50%{opacity:0.8;transform:scale(1.1) rotate(5deg);}");
        out.println("}");

        out.println(".viz-container{");
        out.println("max-width:1600px;margin:0 auto;position:relative;z-index:1;");
        out.println("}");

        out.println(".header{");
        out.println("background:var(--card-bg);");
        out.println("border-radius:25px;");
        out.println("padding:40px;");
        out.println("margin-bottom:30px;");
        out.println("box-shadow:0 20px 60px var(--shadow-color),0 0 0 1px var(--card-border);");
        out.println("backdrop-filter:blur(40px);");
        out.println("border:1px solid var(--card-border);");
        out.println("text-align:center;");
        out.println("}");

        out.println(".header h1{");
        out.println("font-size:3.5em;font-weight:900;margin-bottom:15px;");
        out.println("background:var(--primary-gradient);");
        out.println("-webkit-background-clip:text;-webkit-text-fill-color:transparent;");
        out.println("letter-spacing:-2px;");
        out.println("}");

        out.println(".header p{");
        out.println("font-size:1.3em;color:var(--text-secondary);font-weight:300;");
        out.println("}");

        out.println(".nav-bar{");
        out.println("display:flex;justify-content:space-between;align-items:center;");
        out.println("margin-bottom:20px;flex-wrap:wrap;gap:15px;");
        out.println("}");

        out.println(".modern-button{");
        out.println("display:inline-block;background:var(--primary-gradient);");
        out.println("color:white;padding:12px 30px;text-decoration:none;");
        out.println("border-radius:10px;font-size:0.95em;font-weight:700;");
        out.println("text-transform:uppercase;letter-spacing:1.2px;");
        out.println("transition:all 0.3s cubic-bezier(0.4,0,0.2,1);");
        out.println("box-shadow:0 8px 25px rgba(102,126,234,0.4);");
        out.println("border:none;cursor:pointer;");
        out.println("}");

        out.println(".modern-button:hover{");
        out.println("transform:translateY(-3px) scale(1.05);");
        out.println("box-shadow:0 12px 35px rgba(102,126,234,0.5);");
        out.println("}");

        out.println(".stats-summary{");
        out.println("display:grid;grid-template-columns:repeat(auto-fit,minmax(200px,1fr));");
        out.println("gap:20px;margin-bottom:30px;");
        out.println("}");

        out.println(".stat-card{");
        out.println("background:var(--card-bg);border-radius:20px;padding:30px;");
        out.println("text-align:center;box-shadow:0 15px 40px rgba(0,0,0,0.3);");
        out.println("border:1px solid var(--card-border);backdrop-filter:blur(20px);");
        out.println("transition:all 0.4s ease;");
        out.println("}");

        out.println(".stat-card:hover{");
        out.println("transform:translateY(-8px);");
        out.println("box-shadow:0 20px 50px rgba(102,126,234,0.4);");
        out.println("border-color:rgba(102,126,234,0.5);");
        out.println("}");

        out.println(".stat-number{");
        out.println("font-size:2.8em;font-weight:900;");
        out.println("background:var(--primary-gradient);");
        out.println("-webkit-background-clip:text;-webkit-text-fill-color:transparent;");
        out.println("margin-bottom:10px;");
        out.println("}");

        out.println(".stat-label{");
        out.println("font-size:0.95em;color:var(--text-secondary);");
        out.println("font-weight:600;letter-spacing:1px;text-transform:uppercase;");
        out.println("}");

        out.println(".charts-grid{");
        out.println("display:grid;grid-template-columns:repeat(auto-fit,minmax(500px,1fr));");
        out.println("gap:30px;margin-bottom:30px;");
        out.println("}");

        out.println(".chart-card{");
        out.println("background:var(--card-bg);border-radius:20px;padding:30px;");
        out.println("box-shadow:0 15px 40px rgba(0,0,0,0.3);");
        out.println("border:1px solid var(--card-border);backdrop-filter:blur(20px);");
        out.println("}");

        out.println(".chart-card h3{");
        out.println("font-size:1.5em;margin-bottom:20px;");
        out.println("background:linear-gradient(135deg,#ffffff 0%,#667eea 100%);");
        out.println("-webkit-background-clip:text;-webkit-text-fill-color:transparent;");
        out.println("font-weight:800;");
        out.println("}");

        out.println(".chart-wrapper{");
        out.println("position:relative;height:350px;");
        out.println("}");

        out.println(".loading{");
        out.println("text-align:center;padding:50px;font-size:1.2em;");
        out.println("color:var(--text-secondary);");
        out.println("}");

        out.println(".error{");
        out.println("background:rgba(239,68,68,0.1);border:1px solid rgba(239,68,68,0.3);");
        out.println("border-radius:15px;padding:20px;margin:20px 0;");
        out.println("color:#fca5a5;");
        out.println("}");

        out.println(".refresh-btn{");
        out.println("background:var(--accent-gradient);");
        out.println("padding:10px 25px;font-size:0.9em;");
        out.println("}");

        out.println("@media(max-width:768px){");
        out.println(".charts-grid{grid-template-columns:1fr;}");
        out.println(".header h1{font-size:2.5em;}");
        out.println(".chart-wrapper{height:250px;}");
        out.println("}");

        out.println("</style>");
        out.println("</head>");
        out.println("<body>");

        out.println("<div class='viz-container'>");

        // Navigation bar
        out.println("<div class='nav-bar'>");
        out.println("<div>");
        out.println("<a href='/analytics-dashboard/' class='modern-button'>🏠 Home</a>");
        out.println("<a href='/analytics-dashboard/dashboard' class='modern-button'>📊 Dashboard</a>");
        out.println("<a href='/analytics-dashboard/stats' class='modern-button'>📈 Stats</a>");
        out.println("</div>");
        out.println("<div>");
        out.println("<button onclick='loadAllData()' class='modern-button refresh-btn'>🔄 Refresh Data</button>");
        out.println("</div>");
        out.println("</div>");

        // Header
        out.println("<div class='header'>");
        out.println("<h1>📊 ADVANCED ANALYTICS VISUALIZATION</h1>");
        out.println("<p>Real-time streaming data insights with interactive charts</p>");
        out.println("</div>");

        // Stats summary
        out.println("<div class='stats-summary' id='statsSummary'>");
        out.println("<div class='loading'>Loading statistics...</div>");
        out.println("</div>");

        // Charts grid
        out.println("<div class='charts-grid'>");

        // Top Videos Chart
        out.println("<div class='chart-card'>");
        out.println("<h3>🎬 Top Videos by Views</h3>");
        out.println("<div class='chart-wrapper'>");
        out.println("<canvas id='topVideosChart'></canvas>");
        out.println("</div>");
        out.println("</div>");

        // Device Distribution Chart
        out.println("<div class='chart-card'>");
        out.println("<h3>📱 Device Distribution</h3>");
        out.println("<div class='chart-wrapper'>");
        out.println("<canvas id='deviceChart'></canvas>");
        out.println("</div>");
        out.println("</div>");

        // Quality Distribution Chart
        out.println("<div class='chart-card'>");
        out.println("<h3>🎥 Quality Distribution</h3>");
        out.println("<div class='chart-wrapper'>");
        out.println("<canvas id='qualityChart'></canvas>");
        out.println("</div>");
        out.println("</div>");

        // Views Timeline Chart
        out.println("<div class='chart-card'>");
        out.println("<h3>📈 Views Timeline</h3>");
        out.println("<div class='chart-wrapper'>");
        out.println("<canvas id='timelineChart'></canvas>");
        out.println("</div>");
        out.println("</div>");

        out.println("</div>"); // End charts-grid

        out.println("</div>"); // End viz-container

        // JavaScript
        out.println("<script>");

        // API base URL
        out.println("const API_BASE = '/analytics-api/api/v1/analytics';");

        // Chart instances
        out.println("let charts = {};");

        // Utility function for error handling
        out.println("function handleError(error, context) {");
        out.println("  console.error(`Error in ${context}:`, error);");
        out.println("  return null;");
        out.println("}");

        // Fetch with error handling
        out.println("async function safeFetch(url) {");
        out.println("  try {");
        out.println("    const response = await fetch(url);");
        out.println("    if (!response.ok) {");
        out.println("      throw new Error(`HTTP ${response.status}: ${response.statusText}`);");
        out.println("    }");
        out.println("    return await response.json();");
        out.println("  } catch (error) {");
        out.println("    console.error(`Fetch error for ${url}:`, error);");
        out.println("    throw error;");
        out.println("  }");
        out.println("}");

        // Load global stats
        out.println("async function loadGlobalStats() {");
        out.println("  try {");
        out.println("    const data = await safeFetch(`${API_BASE}/stats`);");
        out.println("    const html = `");
        out.println("      <div class='stat-card'>");
        out.println("        <div class='stat-number'>${(data.totalEvents || 0).toLocaleString()}</div>");
        out.println("        <div class='stat-label'>Total Events</div>");
        out.println("      </div>");
        out.println("      <div class='stat-card'>");
        out.println("        <div class='stat-number'>${(data.totalVideos || 0).toLocaleString()}</div>");
        out.println("        <div class='stat-label'>Unique Videos</div>");
        out.println("      </div>");
        out.println("      <div class='stat-card'>");
        out.println("        <div class='stat-number'>${(data.totalUsers || 0).toLocaleString()}</div>");
        out.println("        <div class='stat-label'>Active Users</div>");
        out.println("      </div>");
        out.println("      <div class='stat-card'>");
        out.println("        <div class='stat-number'>${(data.videosCatalog || 0).toLocaleString()}</div>");
        out.println("        <div class='stat-label'>Video Catalog</div>");
        out.println("      </div>");
        out.println("    `;");
        out.println("    document.getElementById('statsSummary').innerHTML = html;");
        out.println("  } catch (error) {");
        out.println("    document.getElementById('statsSummary').innerHTML = `");
        out.println("      <div class='error'>⚠️ Failed to load statistics: ${error.message}</div>`;");
        out.println("  }");
        out.println("}");

        // Load top videos chart
        out.println("async function loadTopVideosChart() {");
        out.println("  try {");
        out.println("    const data = await safeFetch(`${API_BASE}/videos/top?limit=10`);");
        out.println("    if (!data || data.length === 0) {");
        out.println("      throw new Error('No video data available');");
        out.println("    }");
        out.println("    const labels = data.map((v, i) => v.videoId ? v.videoId.substring(0, 12) + '...' : `Video ${i+1}`);");
        out.println("    const values = data.map(v => v.viewCount || 0);");
        out.println("    ");
        out.println("    if (charts.topVideos) charts.topVideos.destroy();");
        out.println("    ");
        out.println("    const ctx = document.getElementById('topVideosChart').getContext('2d');");
        out.println("    charts.topVideos = new Chart(ctx, {");
        out.println("      type: 'bar',");
        out.println("      data: {");
        out.println("        labels: labels,");
        out.println("        datasets: [{");
        out.println("          label: 'Views',");
        out.println("          data: values,");
        out.println("          backgroundColor: 'rgba(102, 126, 234, 0.8)',");
        out.println("          borderColor: 'rgba(102, 126, 234, 1)',");
        out.println("          borderWidth: 2");
        out.println("        }]");
        out.println("      },");
        out.println("      options: {");
        out.println("        responsive: true,");
        out.println("        maintainAspectRatio: false,");
        out.println("        plugins: {");
        out.println("          legend: { display: false },");
        out.println("          tooltip: {");
        out.println("            backgroundColor: 'rgba(0,0,0,0.8)',");
        out.println("            padding: 12,");
        out.println("            titleColor: '#fff',");
        out.println("            bodyColor: '#fff'");
        out.println("          }");
        out.println("        },");
        out.println("        scales: {");
        out.println("          y: {");
        out.println("            beginAtZero: true,");
        out.println("            ticks: { color: '#a0aec0' },");
        out.println("            grid: { color: 'rgba(255,255,255,0.1)' }");
        out.println("          },");
        out.println("          x: {");
        out.println("            ticks: { color: '#a0aec0' },");
        out.println("            grid: { display: false }");
        out.println("          }");
        out.println("        }");
        out.println("      }");
        out.println("    });");
        out.println("  } catch (error) {");
        out.println("    handleError(error, 'Top Videos Chart');");
        out.println("  }");
        out.println("}");

        // Load device chart
        out.println("async function loadDeviceChart() {");
        out.println("  try {");
        out.println("    const data = await safeFetch(`${API_BASE}/devices/stats`);");
        out.println("    if (!data || data.length === 0) {");
        out.println("      throw new Error('No device data available');");
        out.println("    }");
        out.println("    const labels = data.map(d => d.device || 'Unknown');");
        out.println("    const values = data.map(d => d.count || 0);");
        out.println("    ");
        out.println("    if (charts.device) charts.device.destroy();");
        out.println("    ");
        out.println("    const ctx = document.getElementById('deviceChart').getContext('2d');");
        out.println("    charts.device = new Chart(ctx, {");
        out.println("      type: 'doughnut',");
        out.println("      data: {");
        out.println("        labels: labels,");
        out.println("        datasets: [{");
        out.println("          data: values,");
        out.println("          backgroundColor: [");
        out.println("            'rgba(102, 126, 234, 0.8)',");
        out.println("            'rgba(245, 87, 108, 0.8)',");
        out.println("            'rgba(79, 172, 254, 0.8)',");
        out.println("            'rgba(236, 72, 153, 0.8)',");
        out.println("            'rgba(168, 85, 247, 0.8)'");
        out.println("          ],");
        out.println("          borderWidth: 2,");
        out.println("          borderColor: 'rgba(255,255,255,0.1)'");
        out.println("        }]");
        out.println("      },");
        out.println("      options: {");
        out.println("        responsive: true,");
        out.println("        maintainAspectRatio: false,");
        out.println("        plugins: {");
        out.println("          legend: {");
        out.println("            position: 'bottom',");
        out.println("            labels: { color: '#a0aec0', padding: 15 }");
        out.println("          }");
        out.println("        }");
        out.println("      }");
        out.println("    });");
        out.println("  } catch (error) {");
        out.println("    handleError(error, 'Device Chart');");
        out.println("  }");
        out.println("}");

        // Load quality chart
        out.println("async function loadQualityChart() {");
        out.println("  try {");
        out.println("    const data = await safeFetch(`${API_BASE}/quality/stats`);");
        out.println("    if (!data || data.length === 0) {");
        out.println("      throw new Error('No quality data available');");
        out.println("    }");
        out.println("    const labels = data.map(q => q.quality || 'Unknown');");
        out.println("    const values = data.map(q => q.count || 0);");
        out.println("    ");
        out.println("    if (charts.quality) charts.quality.destroy();");
        out.println("    ");
        out.println("    const ctx = document.getElementById('qualityChart').getContext('2d');");
        out.println("    charts.quality = new Chart(ctx, {");
        out.println("      type: 'pie',");
        out.println("      data: {");
        out.println("        labels: labels,");
        out.println("        datasets: [{");
        out.println("          data: values,");
        out.println("          backgroundColor: [");
        out.println("            'rgba(79, 172, 254, 0.8)',");
        out.println("            'rgba(102, 126, 234, 0.8)',");
        out.println("            'rgba(168, 85, 247, 0.8)',");
        out.println("            'rgba(236, 72, 153, 0.8)',");
        out.println("            'rgba(245, 87, 108, 0.8)'");
        out.println("          ],");
        out.println("          borderWidth: 2,");
        out.println("          borderColor: 'rgba(255,255,255,0.1)'");
        out.println("        }]");
        out.println("      },");
        out.println("      options: {");
        out.println("        responsive: true,");
        out.println("        maintainAspectRatio: false,");
        out.println("        plugins: {");
        out.println("          legend: {");
        out.println("            position: 'bottom',");
        out.println("            labels: { color: '#a0aec0', padding: 15 }");
        out.println("          }");
        out.println("        }");
        out.println("      }");
        out.println("    });");
        out.println("  } catch (error) {");
        out.println("    handleError(error, 'Quality Chart');");
        out.println("  }");
        out.println("}");

        // Load timeline chart
        out.println("async function loadTimelineChart() {");
        out.println("  try {");
        out.println("    const data = await safeFetch(`${API_BASE}/views/timeseries`);");
        out.println("    if (!data || !data.timeseries || data.timeseries.length === 0) {");
        out.println("      throw new Error('No timeline data available');");
        out.println("    }");
        out.println("    const labels = data.timeseries.map(t => t._id || 'Unknown');");
        out.println("    const values = data.timeseries.map(t => t.views || 0);");
        out.println("    ");
        out.println("    if (charts.timeline) charts.timeline.destroy();");
        out.println("    ");
        out.println("    const ctx = document.getElementById('timelineChart').getContext('2d');");
        out.println("    charts.timeline = new Chart(ctx, {");
        out.println("      type: 'line',");
        out.println("      data: {");
        out.println("        labels: labels,");
        out.println("        datasets: [{");
        out.println("          label: 'Views',");
        out.println("          data: values,");
        out.println("          borderColor: 'rgba(79, 172, 254, 1)',");
        out.println("          backgroundColor: 'rgba(79, 172, 254, 0.2)',");
        out.println("          borderWidth: 3,");
        out.println("          fill: true,");
        out.println("          tension: 0.4");
        out.println("        }]");
        out.println("      },");
        out.println("      options: {");
        out.println("        responsive: true,");
        out.println("        maintainAspectRatio: false,");
        out.println("        plugins: {");
        out.println("          legend: { display: false }");
        out.println("        },");
        out.println("        scales: {");
        out.println("          y: {");
        out.println("            beginAtZero: true,");
        out.println("            ticks: { color: '#a0aec0' },");
        out.println("            grid: { color: 'rgba(255,255,255,0.1)' }");
        out.println("          },");
        out.println("          x: {");
        out.println("            ticks: { color: '#a0aec0', maxRotation: 45, minRotation: 45 },");
        out.println("            grid: { display: false }");
        out.println("          }");
        out.println("        }");
        out.println("      }");
        out.println("    });");
        out.println("  } catch (error) {");
        out.println("    handleError(error, 'Timeline Chart');");
        out.println("  }");
        out.println("}");

        // Load all data
        out.println("async function loadAllData() {");
        out.println("  await Promise.allSettled([");
        out.println("    loadGlobalStats(),");
        out.println("    loadTopVideosChart(),");
        out.println("    loadDeviceChart(),");
        out.println("    loadQualityChart(),");
        out.println("    loadTimelineChart()");
        out.println("  ]);");
        out.println("}");

        // Initialize on page load
        out.println("window.addEventListener('DOMContentLoaded', loadAllData);");

        // Auto-refresh every 30 seconds
        out.println("setInterval(loadAllData, 30000);");

        out.println("</script>");

        out.println("</body>");
        out.println("</html>");
    }
}

