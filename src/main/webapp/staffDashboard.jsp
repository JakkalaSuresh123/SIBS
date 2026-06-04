-<%@ page language="java" contentType="text/html; charset=UTF-8"%>
<%@ page import="com.sibs.dao.BillDAO" %>
<%@ page import="com.sibs.dao.DeliveryBoyDAO" %>
<%@ page import="com.sibs.model.DeliveryBoy" %>
<%@ page import="java.util.List" %>
<%@ page import="java.sql.*" %>
<%@ page import="com.sibs.util.DBConnection" %>


<%!
    // HTML-escape helper — use on every value read from DB or request params
    private String esc(String raw) {
        if (raw == null) return "";
        return raw.replace("&", "&amp;")
                  .replace("<", "&lt;")
                  .replace(">", "&gt;")
                  .replace("\"", "&quot;")
                  .replace("'", "&#x27;");
    }
%>
<%
String username = (String) session.getAttribute("username");

if (username == null) {
    response.sendRedirect("login.jsp");
    return;
}

BillDAO dao        = new BillDAO();
DeliveryBoyDAO ddao = new DeliveryBoyDAO();

List<DeliveryBoy> boys   = ddao.getAllDeliveryBoys();
int soldProducts         = dao.getTotalProductsSold();
double revenue           = dao.getTotalRevenue();
int totalBills           = dao.getTotalBills();
int failedOrders         = dao.getFailedOrders();
int cancelledOrders      = dao.getCancelledOrders();

int customerSupportCount = 0;
int cancelRequestCount = 0;
int deliveryPartnerCount = 0;
int supportTicketCount = 0;



try(

Connection notifyCon =
DBConnection.getConnection()

){

PreparedStatement notifyPs =
notifyCon.prepareStatement(

"SELECT COUNT(*) " +

"FROM sibs_tickets " +

"WHERE ticket_status='OPEN' " +

"AND seen_by_staff='NO'"
);

ResultSet notifyRs =
notifyPs.executeQuery();

if(notifyRs.next()){

customerSupportCount =
notifyRs.getInt(1);
}

}catch(Exception e){

e.printStackTrace();
}

try(

Connection cancelCon =
DBConnection.getConnection()

){

PreparedStatement cancelPs =
cancelCon.prepareStatement(

"SELECT COUNT(*) " +

"FROM bills " +

"WHERE status='CANCEL_REQUESTED' " +

"AND seen_by_staff='NO'"

);

ResultSet cancelRs =
cancelPs.executeQuery();

if(cancelRs.next()){

cancelRequestCount =
cancelRs.getInt(1);
}

}catch(Exception e){

e.printStackTrace();
}

try(

Connection deliveryCon =
DBConnection.getConnection()

){

PreparedStatement deliveryPs =
deliveryCon.prepareStatement(

"SELECT COUNT(*) " +

"FROM notifications " +

"WHERE is_read=0 " +

"AND ( " +

"message LIKE '%Delivery Partner%' " +

"OR " +

"message LIKE '%delivered successfully%' " +

")"

);

ResultSet deliveryRs =
deliveryPs.executeQuery();

if(deliveryRs.next()){

deliveryPartnerCount =
deliveryRs.getInt(1);
}

}catch(Exception e){

e.printStackTrace();
}

try(

Connection supportCon =
DBConnection.getConnection()

){

PreparedStatement supportPs =
supportCon.prepareStatement(

"SELECT COUNT(*) " +

"FROM notifications " +

"WHERE is_read=0 " +

"AND message LIKE '%support ticket%'"

);

ResultSet supportRs =
supportPs.executeQuery();

if(supportRs.next()){

supportTicketCount =
supportRs.getInt(1);

}

}catch(Exception e){

e.printStackTrace();
}

int totalBellCount =

customerSupportCount +

cancelRequestCount +

deliveryPartnerCount +

supportTicketCount;

double cancelPercent = totalBills > 0 ? (cancelledOrders * 100.0 / totalBills) : 0;

// ── Leave management ───────────────────────────────────────────────────────
int approvedLeavesThisMonth = 0;
int pendingLeavesThisMonth  = 0;

try (Connection conLeave = DBConnection.getConnection()) {
    PreparedStatement psLeave = conLeave.prepareStatement(
        "SELECT status, SUM(DATEDIFF(end_date, start_date) + 1) AS total_days " +
        "FROM staff_leaves " +
        "WHERE staff_id = (SELECT id FROM users WHERE username = ?) " +
        "  AND MONTH(start_date) = MONTH(CURDATE()) " +
        "  AND YEAR(start_date)  = YEAR(CURDATE()) " +
        "GROUP BY status"
    );
    psLeave.setString(1, username);
    ResultSet rsLeave = psLeave.executeQuery();
    while (rsLeave.next()) {
        String status = rsLeave.getString("status");
        int    days   = rsLeave.getInt("total_days");
        if ("APPROVED".equals(status)) approvedLeavesThisMonth += days;
        else if ("PENDING".equals(status)) pendingLeavesThisMonth += days;
    }
} catch (Exception e) {
    e.printStackTrace();
}

// ── Auto-absent rule: mark ABSENT if not punched in by 12:00 ──────────────
/* try (Connection autoCon = DBConnection.getConnection()) {
    PreparedStatement autoPs = autoCon.prepareStatement(
        "INSERT INTO staff_attendance " +
        "(staff_id, attendance_date, attendance_status, login_status, working_hours, total_break_seconds) " +
        "SELECT id, CURDATE(), 'ABSENT', 'ABSENT', 0, 0 FROM users " +
        "WHERE role = 'STAFF' " +
        "  AND id NOT IN (SELECT staff_id FROM staff_attendance WHERE attendance_date = CURDATE())"
    );
    java.util.Calendar cal = java.util.Calendar.getInstance();
    if (cal.get(java.util.Calendar.HOUR_OF_DAY) >= 12) {
        autoPs.executeUpdate();
    }
} catch (Exception e) {
    //e.printStackTrace();
}
 */
// ── Sync current DB attendance status ─────────────────────────────────────
String currentDBStatus   = "OFFLINE";
String dbPunchInTimeStr  = "--";

try (Connection syncCon = DBConnection.getConnection()) {
    PreparedStatement syncPs = syncCon.prepareStatement(
        "SELECT punch_in, punch_out, attendance_status FROM staff_attendance sa " +
        "INNER JOIN users u ON sa.staff_id = u.id " +
        "WHERE u.username = ? AND sa.attendance_date = CURDATE()"
    );
    syncPs.setString(1, username);
    ResultSet syncRs = syncPs.executeQuery();
    if (syncRs.next()) {
        Timestamp pIn  = syncRs.getTimestamp("punch_in");
        Timestamp pOut = syncRs.getTimestamp("punch_out");
        if (pIn != null && pOut == null) {
            currentDBStatus  = "WORKING";
            dbPunchInTimeStr = new java.text.SimpleDateFormat("hh:mm:ss a").format(pIn);
        } else if (pIn != null) {
            currentDBStatus = "PUNCHED_OUT";
        }
    }
} catch (Exception e) {
    e.printStackTrace();
}

// ── Calculate elapsed work seconds for JS seed ───────────────────────────
long elapsedSecondsOnRefresh  = 0;
long savedBreakSecondsOnRefresh = 0;
try (Connection syncConTime = DBConnection.getConnection()) {
    PreparedStatement syncPsTime = syncConTime.prepareStatement(
        "SELECT punch_in, total_break_seconds FROM staff_attendance sa " +
        "INNER JOIN users u ON sa.staff_id = u.id " +
        "WHERE u.username = ? AND sa.attendance_date = CURDATE()"
    );
    syncPsTime.setString(1, username);
    ResultSet syncRsTime = syncPsTime.executeQuery();
    if (syncRsTime.next()) {
        Timestamp pIn = syncRsTime.getTimestamp("punch_in");
        savedBreakSecondsOnRefresh = syncRsTime.getInt("total_break_seconds");
        if (pIn != null) {
            elapsedSecondsOnRefresh = (System.currentTimeMillis() - pIn.getTime()) / 1000
                                     - savedBreakSecondsOnRefresh;
            if (elapsedSecondsOnRefresh < 0) elapsedSecondsOnRefresh = 0;
        }
    }
} catch (Exception e) {
    e.printStackTrace();
}
%>

<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>Staff Dashboard</title>

<link rel="preconnect" href="https://fonts.googleapis.com">
<link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
<link href="https://fonts.googleapis.com/css2?family=Poppins:wght@300;400;500;600;700;800&display=swap" rel="stylesheet">

<style>
*{margin:0;padding:0;box-sizing:border-box;font-family:'Poppins',sans-serif;}
body{background:linear-gradient(135deg,#0f172a,#111827,#1e293b);min-height:100vh;display:flex;color:white;overflow-x:hidden;}

body::before{content:"";position:fixed;width:500px;height:500px;background:rgba(59,130,246,0.18);border-radius:50%;top:-200px;right:-150px;filter:blur(120px);z-index:-1;}
body::after{content:"";position:fixed;width:450px;height:450px;background:rgba(250,204,21,0.12);border-radius:50%;bottom:-180px;left:-120px;filter:blur(120px);z-index:-1;}

.sidebar{width:260px;height:100vh;position:fixed;left:0;top:0;padding:24px;background:rgba(15,23,42,0.72);backdrop-filter:blur(18px);border-right:1px solid rgba(255,255,255,0.06);display:flex;flex-direction:column;gap:16px;overflow-y:auto;}
.logo{padding:18px;border-radius:22px;background:linear-gradient(135deg,#facc15,#f59e0b);font-size:30px;font-weight:800;text-align:center;color:#111827;box-shadow:0 12px 25px rgba(250,204,21,0.3);}
.sidebar button,.sidebar a{border:none;padding:16px 18px;border-radius:18px;background:rgba(255,255,255,0.05);color:white;font-size:15px;font-weight:600;display:flex;align-items:center;gap:12px;cursor:pointer;text-decoration:none;transition:0.35s;}
.sidebar button:hover,.sidebar a:hover{transform:translateX(8px);background:linear-gradient(135deg,#2563eb,#1d4ed8);box-shadow:0 10px 25px rgba(37,99,235,0.35);}

.main{margin-left:260px;width:100%;padding:30px;}

.topbar{display:flex;justify-content:space-between;align-items:center;margin-bottom:30px;flex-wrap:wrap;gap:20px;}
.welcomeText{font-size:34px;font-weight:800;}
.subText{margin-top:8px;font-size:15px;color:#94a3b8;}
.clockBox{background:rgba(255,255,255,0.08);padding:14px 20px;border-radius:18px;backdrop-filter:blur(10px);font-weight:700;border:1px solid rgba(255,255,255,0.08);}

.heroCard{position:relative;overflow:hidden;padding:35px;border-radius:32px;background:linear-gradient(135deg,#2563eb,#1d4ed8,#1e40af);display:flex;justify-content:space-between;align-items:center;margin-bottom:35px;box-shadow:0 18px 40px rgba(37,99,235,0.35);}
.heroCard::before{content:"";position:absolute;width:250px;height:250px;background:rgba(255,255,255,0.12);border-radius:50%;top:-90px;right:-70px;}
.heroCard h1{font-size:42px;font-weight:800;}
.heroCard p{margin-top:15px;line-height:1.8;font-size:16px;color:#dbeafe;max-width:650px;}
.heroIcon{font-size:110px;z-index:2;}
.heroStats{display:flex;gap:14px;margin-top:25px;flex-wrap:wrap;}
.heroMiniCard{background:rgba(255,255,255,0.12);padding:12px 18px;border-radius:14px;font-weight:600;backdrop-filter:blur(10px);}

.title{font-size:28px;font-weight:800;margin-bottom:24px;color:#facc15;}
.stats{display:grid;grid-template-columns:repeat(auto-fit,minmax(240px,1fr));gap:24px;}

.stat-card{padding:28px;border-radius:28px;backdrop-filter:blur(18px);border:1px solid rgba(255,255,255,0.08);transition:0.35s;}
.stat-card:hover{transform:translateY(-10px) scale(1.03);box-shadow:0 18px 35px rgba(0,0,0,0.35);}
.stat-card h3{font-size:17px;margin-bottom:15px;color:#cbd5e1;}
.stat-card h2{font-size:38px;font-weight:800;}

.blue{background:linear-gradient(135deg,rgba(59,130,246,0.25),rgba(37,99,235,0.12));}
.green{background:linear-gradient(135deg,rgba(34,197,94,0.25),rgba(21,128,61,0.12));}
.orange{background:linear-gradient(135deg,rgba(249,115,22,0.25),rgba(234,88,12,0.12));}
.red{background:linear-gradient(135deg,rgba(239,68,68,0.25),rgba(185,28,28,0.12));}
.yellow{background:linear-gradient(135deg,rgba(250,204,21,0.25),rgba(234,179,8,0.12));}

.section{display:block;}.hidden{display:none;}

.miniBtn{display:inline-block;margin-top:15px;padding:10px 18px;border-radius:12px;background:linear-gradient(135deg,#22c55e,#16a34a);color:white;font-weight:700;text-decoration:none;transition:0.3s;}
.miniBtn:hover{transform:scale(1.05);box-shadow:0 10px 25px rgba(34,197,94,0.35);}

.attendancePanel{margin-bottom:18px;padding:12px 16px;border-radius:18px;background:rgba(255,255,255,0.04);backdrop-filter:blur(10px);border:1px solid rgba(255,255,255,0.05);box-shadow:0 6px 18px rgba(0,0,0,0.15);}
.attendanceHeader{display:flex;justify-content:space-between;align-items:center;flex-wrap:wrap;gap:10px;margin-bottom:14px;}
.attendanceHeader h2{font-size:20px;font-weight:800;color:#facc15;}
.attendanceHeader p{margin-top:3px;font-size:12px;color:#cbd5e1;}
.liveStatus{padding:12px 20px;border-radius:16px;background:rgba(255,255,255,0.08);color:white;font-weight:700;border:1px solid rgba(255,255,255,0.1);}

.attendanceButtons{display:flex;gap:10px;flex-wrap:wrap;margin-bottom:16px;}
.attendanceButtons button{padding:9px 14px;border:none;border-radius:12px;font-size:12px;font-weight:700;cursor:pointer;color:white;transition:0.3s;}
.attendanceButtons button:hover{transform:translateY(-5px);box-shadow:0 10px 25px rgba(0,0,0,0.25);}
.punchInBtn{background:linear-gradient(135deg,#22c55e,#16a34a);}
.breakInBtn{background:linear-gradient(135deg,#f59e0b,#d97706);}
.breakOutBtn{background:linear-gradient(135deg,#3b82f6,#2563eb);}
.punchOutBtn{background:linear-gradient(135deg,#ef4444,#dc2626);}

.attendanceInfo{display:grid;grid-template-columns:repeat(auto-fit,minmax(220px,1fr));gap:20px;}
.infoCard{padding:12px;border-radius:14px;background:rgba(255,255,255,0.04);border:1px solid rgba(255,255,255,0.05);}
.infoCard h4{font-size:12px;color:#cbd5e1;margin-bottom:6px;}
.infoCard p{font-size:18px;font-weight:800;}

/* Light theme for leave section */
.light-theme-container{background:#f8fafc;color:#1e293b;padding:30px;border-radius:24px;box-shadow:inset 0 2px 4px rgba(0,0,0,0.02);}
.light-title{font-size:28px;font-weight:800;margin-bottom:24px;color:#1e3a8a;}
.light-card{background:#fff;border:1px solid #e2e8f0;border-radius:20px;padding:22px;box-shadow:0 4px 15px rgba(148,163,184,0.08);transition:transform 0.3s,box-shadow 0.3s;}
.light-card:hover{transform:translateY(-4px);box-shadow:0 10px 25px rgba(148,163,184,0.15);}
.stat-box{flex:1;min-width:220px;padding:20px;border-radius:20px;box-shadow:0 4px 12px rgba(0,0,0,0.03);}
.stat-approved{background:linear-gradient(135deg,#f0fdf4,#dcfce7);border:1px solid #bbf7d0;color:#166534;}
.stat-pending{background:linear-gradient(135deg,#fffbeb,#fef3c7);border:1px solid #fde68a;color:#854d0e;}
.light-form label{font-size:14px;font-weight:600;color:#475569;display:block;margin-top:12px;}
.light-form input,.light-form textarea{width:100%;padding:12px 16px;background:#f1f5f9;border:1px solid #cbd5e1;border-radius:12px;color:#1e293b;margin-top:6px;margin-bottom:16px;outline:none;font-size:14px;transition:all 0.3s;}
.light-form input:focus,.light-form textarea:focus{background:#fff;border-color:#3b82f6;box-shadow:0 0 0 4px rgba(59,130,246,0.15);}
.light-form button{width:100%;padding:14px;background:linear-gradient(135deg,#2563eb,#1d4ed8);border:none;border-radius:12px;color:white;font-weight:700;font-size:15px;cursor:pointer;box-shadow:0 4px 12px rgba(37,99,235,0.2);transition:all 0.3s;}
.light-form button:hover{background:linear-gradient(135deg,#1d4ed8,#1e40af);box-shadow:0 6px 18px rgba(37,99,235,0.3);}
.light-table{width:100%;border-collapse:collapse;text-align:left;}
.light-table th{padding:14px 12px;color:#64748b;font-weight:600;font-size:14px;border-bottom:2px solid #e2e8f0;}
.light-table td{padding:14px 12px;color:#334155;font-size:14px;border-bottom:1px solid #f1f5f9;}
.badge{padding:6px 12px;border-radius:20px;font-size:12px;font-weight:700;display:inline-block;}
.badge-pending{background:#fef3c7;color:#d97706;}
.badge-approved{background:#dcfce7;color:#16a34a;}
.badge-rejected{background:#fee2e2;color:#dc2626;}
</style>

<script>
function showSection(id) {
    document.querySelectorAll(".section").forEach(s => s.classList.add("hidden"));
    document.getElementById(id).classList.remove("hidden");
}


function openCustomerSupportSection(){

	showSection(
	'customerSupportSection'
	);

	/* RESET COUNT */

	fetch(
	'ResetCustomerSupportCountServlet'
	);
	}
	
function openCancelSection(){

	showSection(
	'cancel'
	);

	/* RESET COUNT */

	fetch(
	'ResetCancelRequestCountServlet'
	);

	}
	
function openDeliverySection(){

	showSection(
	'delivery'
	);

	fetch(
	'ResetDeliveryNotificationServlet'
	);

}

function openSupportTicketsSection(){

	showSection(
	'supportTickets'
	);

	fetch(
	'ResetSupportTicketNotificationServlet'
	);

}
	
function confirmLeaveSubmit() {
    alert("✅ Leave request submitted successfully!");
    return true;
}
</script>
</head>

<body>

<div class="sidebar">
    <div class="logo">SIBS STAFF</div>
    <button onclick="showSection('sales')">📊 Sales Overview</button>
    <button onclick="showSection('operations')">⚙ Operations</button>
   <button

onclick="openCancelSection()"

style="position:relative;">

❌ Cancel Requests

<% if(cancelRequestCount > 0){ %>

<span style="
position:absolute;
top:-6px;
right:-6px;
background:red;
color:white;
font-size:12px;
font-weight:bold;
padding:4px 8px;
border-radius:50%;
">

<%=cancelRequestCount%>

</span>

<% } %>

</button>
    <button

onclick="openDeliverySection()"

style="position:relative;">

🚚 Delivery Partners

<% if(deliveryPartnerCount > 0){ %>

<span style="
position:absolute;
top:-6px;
right:-6px;
background:red;
color:white;
font-size:12px;
font-weight:bold;
padding:4px 8px;
border-radius:50%;
">

<%=deliveryPartnerCount%>

</span>

<% } %>

</button>
    <button onclick="showSection('rejected')">⛔ Rejected Orders</button>
    <button onclick="showSection('attendance')">&#128203; My Attendance</button>
    <button onclick="showSection('leavesSection')">🍁 Apply Leaves</button>
    <button

onclick="openSupportTicketsSection()"

style="position:relative;">

🚨 Support Tickets

<% if(supportTicketCount > 0){ %>

<span style="
position:absolute;
top:-6px;
right:-6px;
background:red;
color:white;
font-size:12px;
font-weight:bold;
padding:4px 8px;
border-radius:50%;
">

<%=supportTicketCount%>

</span>

<% } %>

</button>
    <button

onclick="openCustomerSupportSection()"

style="position:relative;">

👤 Customer Support

<% if(customerSupportCount > 0){ %>

<span style="
position:absolute;
top:-6px;
right:-6px;
background:red;
color:white;
font-size:12px;
font-weight:bold;
padding:4px 8px;
border-radius:50%;
">

<%=customerSupportCount%>

</span>

<% } %>


<button onclick="showSection('notificationsSection')">
🔔 Notifications Center
</button>

</button>
    <a href="logout">🚪 Logout</a>
</div>

<div class="main">

<div class="topbar">
    <div>
        <h2 class="welcomeText">👋 Welcome, <%=esc(username)%></h2>
        <p class="subText">Manage orders, sales, delivery partners and reports.</p>
    </div>
   <div style="
display:flex;
align-items:center;
gap:18px;
">

<div

onclick="toggleBellPopup()"

style="
position:relative;
font-size:28px;
cursor:pointer;
">

🔔

<% if(totalBellCount > 0){ %>

<span style="
position:absolute;
top:-8px;
right:-10px;
background:red;
color:white;
font-size:11px;
font-weight:bold;
padding:4px 8px;
border-radius:50%;
">

<%=totalBellCount%>

</span>

<% } %>

</div>

<div class="clockBox">

🕒

<span id="liveClock">

00:00:00 AM

</span>

</div>

</div>
</div>

<div class="heroCard">
    <div>
        <h1>🚀 Staff Control Center</h1>
        <p>Monitor your complete business operations from one modern dashboard.</p>
        <div class="heroStats">
            <div class="heroMiniCard">📦 <%=soldProducts%> Products</div>
            <div class="heroMiniCard">💰 ₹ <%=String.format("%.0f", revenue)%></div>
            <div class="heroMiniCard">🚚 <%=boys.size()%> Partners</div>
        </div>
    </div>
    <div class="heroIcon">📊</div>
</div>

<!-- ── Attendance panel (always visible) ── -->
<div class="attendancePanel">
    <div class="attendanceHeader">
        <div>
            <h2>🕒 Attendance Control</h2>
            <p>Manage your punch timings and breaks easily.</p>
        </div>
        <div class="liveStatus" id="liveStatus">⚪ OFFLINE</div>
    </div>
    <div class="attendanceButtons">
        <button class="punchInBtn"  onclick="staffPunchIn()">🟢 Punch In</button>
        <button class="breakInBtn"  onclick="staffBreakIn()">☕ Break In</button>
        <button class="breakOutBtn" onclick="staffBreakOut()">▶ Break Out</button>
        <button class="punchOutBtn" onclick="staffPunchOut()">🔴 Punch Out</button>
    </div>
    <div class="attendanceInfo">
        <div class="infoCard"><h4>Punch In</h4><p id="punchInTime">--</p></div>
        <div class="infoCard"><h4>Break Time</h4><p id="breakTime">0 mins</p></div>
        <div class="infoCard"><h4>Working Hours</h4><p id="workingHours">0h 0m</p></div>
        <div class="infoCard"><h4>Status</h4><p id="attendanceStatus">Not Started</p></div>
    </div>
</div>

<div id="home" class="section">

<div class="title">
🏠 Staff Dashboard
</div>

<div class="stat-card blue">

<h2>Welcome to SIBS Staff Dashboard</h2>

<p style="margin-top:15px;line-height:1.8;">
Please select an option from the left menu.
</p>

</div>

</div>

<!-- ── Sales ── -->
<div id="sales" class="section hidden">
    <div class="title">📊 Sales Overview</div>
    <div class="stats">
        <div class="stat-card blue"><h3>Products Sold</h3><h2><%=soldProducts%></h2></div>
        <div class="stat-card green"><h3>Total Bills</h3><h2><%=totalBills%></h2></div>
        <div class="stat-card orange"><h3>Total Revenue</h3><h2>₹ <%=String.format("%.2f", revenue)%></h2></div>
        <div class="stat-card red"><h3>Failed Orders</h3><h2><%=failedOrders%></h2></div>
        <div class="stat-card yellow"><h3>Cancelled %</h3><h2><%=String.format("%.1f", cancelPercent)%>%</h2></div>
    </div>
</div>

<!-- ── Operations ── -->
<div id="operations" class="section hidden">
    <div class="title">⚙ Operations</div>
    <div class="stats">
        <div class="stat-card blue"><h3>📦 Products</h3><h2>View</h2><a href="ViewProductsServlet" class="miniBtn">Open</a></div>
        <div class="stat-card green"><h3>🧾 Billing</h3><h2>Bills</h2><a href="staffTotalBills.jsp" class="miniBtn">Open</a></div>
        <div class="stat-card orange"><h3>🚚 Orders</h3><h2>Track</h2><a href="staffOrders.jsp" class="miniBtn">Open</a></div>
        <div class="stat-card red"><h3>✅ Delivered</h3><h2>Orders</h2><a href="staffDeliveredOrders.jsp" class="miniBtn">Open</a></div>
    </div>
</div>

<!-- ── Cancel requests ── -->
<div id="cancel" class="section hidden">
    <div class="title">❌ Cancel Requests</div>
    <div class="stat-card red">
        <h3>Customer Cancel Requests</h3><h2>Manage</h2><br>
        <a href="cancelRequests.jsp" class="miniBtn">Open Requests</a>
    </div>
</div>

<!-- ── Delivery support tickets ── -->
<div id="supportTickets" class="section hidden">
    <div class="title">🚨 Support Tickets</div>
    <div class="stats">
    <%
    try (Connection con = DBConnection.getConnection()) {
        PreparedStatement ps = con.prepareStatement(
            "SELECT * FROM support_tickets WHERE status='OPEN' ORDER BY id DESC"
        );
        ResultSet rs = ps.executeQuery();
        while (rs.next()) {
            String status = rs.getString("status");
            if (status == null) status = "OPEN";
            int    ticketId    = rs.getInt("id");
            int    billId      = rs.getInt("bill_id");
            String custName    = esc(rs.getString("customer_name"));
            String custPhone   = esc(rs.getString("customer_phone"));
            String address     = esc(rs.getString("address"));
            String issueType   = esc(rs.getString("issue_type"));
            String description = esc(rs.getString("description"));
            String createdAt   = esc(String.valueOf(rs.getTimestamp("created_at")));
            String bgColor     = "OPEN".equalsIgnoreCase(status) ? "#f59e0b"
                               : "RESOLVED".equalsIgnoreCase(status) ? "#22c55e" : "#ef4444";
    %>
    <div class="stat-card red" style="padding:25px;border-radius:24px;background:linear-gradient(135deg,rgba(239,68,68,0.15),rgba(30,41,59,0.6));border:1px solid rgba(255,255,255,0.08);backdrop-filter:blur(18px);">
        <div style="display:flex;justify-content:space-between;align-items:center;flex-wrap:wrap;gap:10px;">
            <h2 style="font-size:24px;font-weight:800;color:white;">🚨 Ticket #<%=ticketId%></h2>
            <div style="padding:8px 18px;border-radius:30px;font-weight:bold;font-size:13px;background:<%=bgColor%>;color:white;"><%=esc(status)%></div>
        </div>
        <hr style="margin:18px 0;border-color:rgba(255,255,255,0.08);">
        <div style="display:grid;grid-template-columns:repeat(auto-fit,minmax(250px,1fr));gap:18px;">
            <div>
                <h3 style="font-size:18px;margin-bottom:12px;color:#facc15;">🧾 Order Details</h3>
                <p style="margin-top:8px;"><b>Order ID:</b> #<%=billId%></p>
                <p style="margin-top:8px;"><b>Customer:</b> <%=custName%></p>
                <p style="margin-top:8px;"><b>Phone:</b> <%=custPhone%></p>
                <p style="margin-top:8px;"><b>Address:</b> <%=address%></p>
            </div>
            <div>
                <h3 style="font-size:18px;margin-bottom:12px;color:#38bdf8;">🚚 Delivery Boy</h3>
                <p style="margin-top:8px;"><b>ID:</b> <%=rs.getInt("staff_id")%></p>
                <p style="margin-top:8px;"><b>Issue:</b> <%=issueType%></p>
                <p style="margin-top:8px;"><b>Description:</b> <%=description%></p>
                <p style="margin-top:8px;"><b>Raised At:</b> <%=createdAt%></p>
            </div>
        </div>
        <div style="margin-top:25px;display:flex;gap:12px;flex-wrap:wrap;">
            <!-- FIX: staffSupport.html now receives order_id as a URL param -->
            <a href="staffSupport.html?order_id=<%=billId%>"
               style="padding:12px 20px;border-radius:12px;background:linear-gradient(135deg,#8b5cf6,#7c3aed);color:white;text-decoration:none;font-weight:bold;">
               💬 Open Chat
            </a>
            <a href="tel:<%=custPhone%>"
               style="padding:12px 20px;border-radius:12px;background:linear-gradient(135deg,#22c55e,#16a34a);color:white;text-decoration:none;font-weight:bold;">
               📞 Call Customer
            </a>
            <a href="updateTicketAction.jsp?id=<%=ticketId%>&action=CANCEL_ORDER"
               style="padding:12px 20px;border-radius:12px;background:linear-gradient(135deg,#ef4444,#dc2626);color:white;text-decoration:none;font-weight:bold;">
               ❌ Cancel Order
            </a>
            <a href="updateTicketAction.jsp?id=<%=ticketId%>&action=RETURN_ORDER"
               style="padding:12px 20px;border-radius:12px;background:linear-gradient(135deg,#f59e0b,#d97706);color:white;text-decoration:none;font-weight:bold;">
               ↩ Return Order
            </a>
            <a href="updateTicketAction.jsp?id=<%=ticketId%>&action=REASSIGN_ORDER"
               style="padding:12px 20px;border-radius:12px;background:linear-gradient(135deg,#3b82f6,#2563eb);color:white;text-decoration:none;font-weight:bold;">
               🔄 Reassign
            </a>
        </div>
        <form action="SendSupportResponseServlet" method="post">
            <input type="hidden" name="ticket_id" value="<%=ticketId%>">
            <div style="margin-top:25px;">
                <h3 style="font-size:18px;margin-bottom:10px;color:#facc15;">💬 Send Response To Delivery Boy</h3>
                <textarea name="staff_response" placeholder="Type response…"
                    style="width:100%;height:110px;padding:14px;border:none;outline:none;border-radius:16px;background:rgba(255,255,255,0.08);color:white;font-size:15px;resize:none;"></textarea>
            </div>
            <button type="submit"
                style="margin-top:15px;padding:14px 24px;border:none;border-radius:14px;background:linear-gradient(135deg,#22c55e,#16a34a);color:white;font-weight:bold;font-size:15px;cursor:pointer;">
                📤 Send Response
            </button>
        </form>
        <%
        String responseMsg = rs.getString("staff_response");
        if (responseMsg != null && !responseMsg.trim().isEmpty()) {
        %>
        <div style="margin-top:22px;padding:18px;border-radius:16px;background:rgba(34,197,94,0.12);border:1px solid rgba(34,197,94,0.2);">
            <h3 style="margin-bottom:10px;color:#4ade80;">📢 Staff Response</h3>
            <p style="line-height:1.8;color:white;"><%=esc(responseMsg)%></p>
        </div>
        <% } %>
    </div>
    <%
        }
    } catch (Exception e) {
        e.printStackTrace();
    }
    %>
    </div>
</div>

<!-- ── Customer support tickets ── -->
<div id="customerSupportSection" class="section hidden">
    <div class="light-theme-container">
        <h2 style="color:#1e3a8a;margin-bottom:20px;">👤 Customer Support Tickets</h2>
        <div style="display:grid;grid-template-columns:repeat(auto-fill,minmax(320px,1fr));gap:20px;">
        <%
        try (Connection con = DBConnection.getConnection()) {
            PreparedStatement ps = con.prepareStatement(
                "SELECT * FROM sibs_tickets WHERE TRIM(ticket_status) = 'OPEN' ORDER BY ticket_id DESC"
            );
            ResultSet rs = ps.executeQuery();
            boolean hasTickets = false;
            while (rs.next()) {
                hasTickets = true;
                int    tid      = rs.getInt("ticket_id");
                int    oid      = rs.getInt("order_id");
                String category = esc(rs.getString("issue_category"));
                String specific = esc(rs.getString("specific_issue"));
        %>
        <div class="light-card" style="border:1px solid #ddd;padding:15px;border-radius:10px;">
            <h3 style="color:#2563eb;">Ticket #<%=tid%></h3>
            <p><b>Order ID:</b> #<%=oid%></p>
            <p><b>Category:</b> <%=category%></p>
            <p style="font-size:0.9em;color:#555;"><%=specific%></p>

            <!-- FIX: link to staffSupport.html with the correct order_id -->
            <a href="staffSupport.html?order_id=<%=oid%>"
               style="display:inline-block;margin-top:10px;padding:8px 14px;background:#7c3aed;color:white;border-radius:8px;text-decoration:none;font-weight:700;">
               💬 Chat with Customer
            </a>

            <form action="UpdateTicketServlet" method="POST" class="light-form" style="margin-top:15px;">
                <input type="hidden" name="ticket_type" value="customer">
                <input type="hidden" name="ticket_id" value="<%=tid%>">
                <textarea name="response" required placeholder="Enter resolution message…"
                          rows="3" style="width:100%;"></textarea>
                <button type="submit"
                    style="margin-top:10px;width:100%;background:#059669;color:white;border:none;padding:8px;cursor:pointer;border-radius:8px;">
                    ✅ Resolve Ticket
                </button>
            </form>
        </div>
        <%
            }
            if (!hasTickets) out.println("<p>No open tickets found.</p>");
        } catch (Exception e) {
            out.println("<p style='color:red;'>Error loading tickets: " + esc(e.getMessage()) + "</p>");
        }
        %>
        </div>
    </div>
    
 <hr style="margin:40px 0;">

<h2 style="
color:#16a34a;
margin-bottom:20px;
">

📜 Resolved Tickets History

</h2>

<div style="
display:grid;
grid-template-columns:
repeat(auto-fill,minmax(320px,1fr));
gap:20px;
">

<%

try(

Connection con =
DBConnection.getConnection();

PreparedStatement ps =
con.prepareStatement(

"SELECT * FROM sibs_tickets " +

"WHERE ticket_status='RESOLVED' " +

"ORDER BY ticket_id DESC"
);

ResultSet rs =
ps.executeQuery();

){

boolean found = false;

while(rs.next()){

found = true;

%>

<div style="
background:white;
padding:20px;
border-radius:16px;
border-left:6px solid #22c55e;
box-shadow:0 6px 18px rgba(0,0,0,0.08);
">

<div style="
display:flex;
justify-content:space-between;
align-items:center;
margin-bottom:15px;
">

<h3 style="
color:#16a34a;
font-size:22px;
margin:0;
">

✅ Ticket #<%=rs.getInt("ticket_id")%>

</h3>

<span style="
background:#dcfce7;
color:#16a34a;
padding:6px 14px;
border-radius:30px;
font-size:13px;
font-weight:bold;
">

RESOLVED

</span>

</div>

<div style="
display:grid;
gap:12px;
font-size:15px;
color:#334155;
">

<div>

<b style="color:#0f172a;">

📦 Order ID :

</b>

#<%=rs.getInt("order_id")%>

</div>

<div>

<b style="color:#0f172a;">

⚠ Issue :

</b>

<%=rs.getString("specific_issue")%>

</div>

<div>

<b style="color:#0f172a;">

📝 Staff Response :

</b>

<%=rs.getString("staff_response")%>

</div>

<div>

<b style="color:#0f172a;">

📅 Resolved Time :

</b>

<%=rs.getString("created_at")%>

</div>

</div>

</div>

<%

}

if(!found){

%>

<div style="
background:white;
padding:20px;
border-radius:12px;
">

No resolved tickets found.

</div>

<%

}

}catch(Exception e){

e.printStackTrace();
}
%>

</div>
</div>

<!-- ── Delivery partners ── -->
<div id="delivery" class="section hidden">
    <div class="title">🚚 Delivery Partners</div>
    <div class="stats">
    <%
    for (DeliveryBoy d : boys) {
        String availability = d.getAvailabilityStatus();
        if (availability == null) availability = "OFFLINE";
        String statusColor = "#ef4444";
        if ("ONLINE".equalsIgnoreCase(availability))  statusColor = "#22c55e";
        else if ("BREAK".equalsIgnoreCase(availability)) statusColor = "#f59e0b";
    %>
    <div class="stat-card blue">
        <div style="display:flex;justify-content:space-between;align-items:center;">
            <div>
                <h3 style="font-size:22px;color:white;"><%=esc(d.getName())%></h3>
                <p style="margin-top:8px;color:#cbd5e1;">📞 <%=esc(d.getPhone())%></p>
            </div>
            <div style="padding:10px 16px;border-radius:30px;background:<%=statusColor%>;font-size:13px;font-weight:700;">
                <%=esc(availability)%>
            </div>
        </div>
        <hr style="margin:18px 0;border-color:rgba(255,255,255,0.08);">
        <p style="margin-top:10px;line-height:1.9;font-size:15px;">
            🕒 Login : <b><%=d.getLoginTime() != null ? new java.text.SimpleDateFormat("hh:mm a").format(d.getLoginTime()) : "Not Logged In"%></b>
        </p>
        <p style="margin-top:10px;line-height:1.9;font-size:15px;">
            🚪 Logout : <b><%=d.getLogoutTime() != null ? new java.text.SimpleDateFormat("hh:mm a").format(d.getLogoutTime()) : "--"%></b>
        </p>
        <% if (d.getLoginTime() != null) {
            long endT = d.getLogoutTime() != null ? d.getLogoutTime().getTime() : System.currentTimeMillis();
            long diff = (endT - d.getLoginTime().getTime()) / 1000;
            long hrs  = diff / 3600;
            long mins = (diff % 3600) / 60;
            long secs = diff % 60;
        %>
        <p style="margin-top:12px;font-size:15px;">
            ⏱ Working : <b><%=hrs%>h <%=mins%>m <%=secs%>s</b>
        </p>
        <% } %>
    </div>
    <% } %>
    </div>
</div>

<!-- ── Rejected orders ── -->
<div id="rejected" class="section hidden">

<div class="title">

⛔ Rejected Orders

</div>

<div class="stats">

<%

try(

Connection con =
DBConnection.getConnection()

){

PreparedStatement ps =

con.prepareStatement(

"SELECT * FROM bills " +

"WHERE status='REJECTED' " +

"ORDER BY bill_id DESC"

);

ResultSet rs =
ps.executeQuery();

boolean found = false;

while(rs.next()){

found = true;

%>

<div class="stat-card red">

<h3 style="
font-size:22px;
margin-bottom:12px;
">

📦 Order #<%=rs.getInt("bill_id")%>

</h3>

<p style="margin-top:8px;">

👤 Customer ID:

<b>
<%=rs.getInt("customer_id")%>
</b>

</p>

<p style="margin-top:8px;">

💰 Amount:

<b>

₹ <%=rs.getDouble("total_amount")%>

</b>

</p>

<p style="margin-top:8px;">

❌ Reject Reason:

<b style="color:#fca5a5;">

<%=esc(
rs.getString(
"reject_reason"
)
)%>

</b>

</p>

<p style="margin-top:8px;">

📅 Status:

<b style="color:#facc15;">

<%=esc(
rs.getString(
"status"
)
)%>

</b>

</p>

<div style="
margin-top:18px;
display:flex;
gap:10px;
flex-wrap:wrap;
">

<a

href="staffTotalBills.jsp"

class="miniBtn"

>

🔄 Reassign Order

</a>

</div>

</div>

<%

}

if(!found){

%>

<div class="stat-card blue">

<h3>

✅ No Rejected Orders

</h3>

<p style="
margin-top:12px;
color:#cbd5e1;
">

All deliveries are running smoothly.

</p>

</div>

<%

}

}catch(Exception e){

e.printStackTrace();

}

%>

</div>

</div>

<!-- ── My attendance ── -->
<div id="attendance" class="section hidden">
    <div style="display:flex;justify-content:space-between;align-items:center;flex-wrap:wrap;gap:15px;margin-bottom:22px;">
        <div class="title" style="margin-bottom:0;">📅 Staff Attendance</div>
        <div style="display:flex;align-items:center;gap:10px;">
            <label style="font-size:14px;color:#cbd5e1;font-weight:600;">Search Date</label>
            <input type="date" id="attendanceSearch" onchange="searchAttendance()"
                style="padding:10px 14px;border:none;outline:none;border-radius:12px;background:rgba(255,255,255,0.08);color:white;font-size:14px;border:1px solid rgba(255,255,255,0.08);">
        </div>
    </div>

    <p style="margin-top:-10px;margin-bottom:20px;color:#94a3b8;font-size:14px;">
        Attendance History for <b style="color:white;"><%=esc(username)%></b>
    </p>

    <div class="stat-card blue">
        <table id="attendanceTable" style="width:100%;border-collapse:collapse;text-align:left;">
            <tr style="background:rgba(255,255,255,0.08);">
                <th style="padding:14px;">Date</th>
                <th style="padding:14px;">Staff</th>
                <th style="padding:14px;">Login</th>
                <th style="padding:14px;">Logout</th>
                <th style="padding:14px;">Break</th>
                <th style="padding:14px;">Working</th>
                <th style="padding:14px;">Login Status</th>
                <th style="padding:14px;">Attendance</th>
            </tr>
            <%
            try (Connection con = DBConnection.getConnection()) {
                PreparedStatement ps = con.prepareStatement(
                    "SELECT * FROM staff_attendance sa INNER JOIN users u ON sa.staff_id = u.id " +
                    "WHERE u.username = ? ORDER BY sa.id DESC"
                );
                ps.setString(1, username);
                ResultSet rs = ps.executeQuery();
                while (rs.next()) {
                    Timestamp pin  = rs.getTimestamp("punch_in");
                    Timestamp pout = rs.getTimestamp("punch_out");
                    int breakSec   = rs.getInt("total_break_seconds");
                    double hrsWorked = 0;
                    if (pin != null) {
                        long endT2 = pout != null ? pout.getTime() : System.currentTimeMillis();
                        long diff2 = (endT2 - pin.getTime()) / 1000 - breakSec;
                        hrsWorked  = diff2 / 3600.0;
                    }
                    String dbLoginStatus      = rs.getString("login_status");
                    String dbAttendanceStatus = rs.getString("attendance_status");
            %>
            <tr class="attendanceRow" style="border-bottom:1px solid rgba(255,255,255,0.08);">
                <td style="padding:14px;"><%=rs.getDate("attendance_date")%></td>
                <td style="padding:14px;font-weight:700;">👤 <%=esc(rs.getString("username"))%></td>
                <td style="padding:14px;"><%=pin  != null ? new java.text.SimpleDateFormat("hh:mm a").format(pin)  : "--"%></td>
                <td style="padding:14px;"><%=pout != null ? new java.text.SimpleDateFormat("hh:mm a").format(pout) : "--"%></td>
                <td style="padding:14px;"><%=(breakSec / 60) + "m " + (breakSec % 60) + "s"%></td>
                <td style="padding:14px;"><%=String.format("%.2f hrs", hrsWorked)%></td>
                <td style="padding:14px;">
                    <% if ("ABSENT".equals(dbLoginStatus)) { %>
                        <span style="color:#ef4444;font-weight:700;">❌ ABSENT</span>
                    <% } else if ("LATE".equals(dbLoginStatus)) { %>
                        <span style="color:#f59e0b;font-weight:700;">⚠ LATE</span>
                    <% } else { %>
                        <span style="color:#22c55e;font-weight:700;">✅ ON TIME</span>
                    <% } %>
                </td>
                <td style="padding:14px;">
                    <% if ("ABSENT".equals(dbAttendanceStatus) && pin == null) { %>
                        <span style="color:#ef4444;font-weight:700;">❌ ABSENT</span>
                    <% } else if (pout == null && pin != null) { %>
                        <span style="color:#3b82f6;font-weight:700;">🟢 ONLINE</span>
                    <% } else if ("PRESENT".equals(dbAttendanceStatus)) { %>
                        <span style="color:#22c55e;font-weight:700;">✅ PRESENT</span>
                    <% } else if ("HALF_DAY".equals(dbAttendanceStatus)) { %>
                        <span style="color:#facc15;font-weight:700;">☀️ HALF DAY</span>
                    <% } else if ("WORKING".equals(dbAttendanceStatus)) { %>
                        <span style="color:#3b82f6;font-weight:700;">🟢 WORKING</span>
                    <% } else { %>
                        <span style="color:#ef4444;font-weight:700;">❌ ABSENT</span>
                    <% } %>
                </td>
            </tr>
            <%
                }
            } catch (Exception e) {
                e.printStackTrace();
            }
            %>
        </table>
    </div>

    <h3 style="margin-top:35px;margin-bottom:18px;font-size:24px;font-weight:800;color:#facc15;">📅 My Monthly Attendance</h3>
    <%
    int present = 0, halfday = 0, absent = 0, late = 0;
    try (Connection con2 = DBConnection.getConnection()) {
        PreparedStatement ps2 = con2.prepareStatement(
            "SELECT attendance_status, login_status FROM staff_attendance sa " +
            "INNER JOIN users u ON sa.staff_id = u.id " +
            "WHERE u.username = ? " +
            "  AND MONTH(sa.attendance_date) = MONTH(CURDATE()) " +
            "  AND YEAR(sa.attendance_date)  = YEAR(CURDATE())"
        );
        ps2.setString(1, username);
        ResultSet rs2 = ps2.executeQuery();
        while (rs2.next()) {
            String att = rs2.getString("attendance_status");
            String log = rs2.getString("login_status");
            if ("PRESENT".equals(att))  present++;
            else if ("HALF_DAY".equals(att)) halfday++;
            else if ("ABSENT".equals(att))   absent++;
            if ("LATE".equals(log)) late++;
        }
    } catch (Exception e) {
        e.printStackTrace();
    }
    %>
    <div style="display:flex;gap:18px;flex-wrap:wrap;">
        <div style="flex:1;min-width:200px;padding:18px;border-radius:20px;background:rgba(34,197,94,0.12);border:1px solid rgba(34,197,94,0.18);">
            <div style="display:flex;justify-content:space-between;align-items:center;">
                <div><p style="font-size:14px;color:#bbf7d0;">Present</p><h1 style="margin-top:8px;font-size:34px;font-weight:800;"><%=present%></h1></div>
                <div style="font-size:42px;">✅</div>
            </div>
        </div>
        <div style="flex:1;min-width:200px;padding:18px;border-radius:20px;background:rgba(250,204,21,0.12);border:1px solid rgba(250,204,21,0.18);">
            <div style="display:flex;justify-content:space-between;align-items:center;">
                <div><p style="font-size:14px;color:#fde68a;">Half Days</p><h1 style="margin-top:8px;font-size:34px;font-weight:800;"><%=halfday%></h1></div>
                <div style="font-size:42px;">☀️</div>
            </div>
        </div>
        <div style="flex:1;min-width:200px;padding:18px;border-radius:20px;background:rgba(239,68,68,0.12);border:1px solid rgba(239,68,68,0.18);">
            <div style="display:flex;justify-content:space-between;align-items:center;">
                <div><p style="font-size:14px;color:#fecaca;">Absent</p><h1 style="margin-top:8px;font-size:34px;font-weight:800;"><%=absent%></h1></div>
                <div style="font-size:42px;">❌</div>
            </div>
        </div>
        <div style="flex:1;min-width:200px;padding:18px;border-radius:20px;background:rgba(59,130,246,0.12);border:1px solid rgba(59,130,246,0.18);">
            <div style="display:flex;justify-content:space-between;align-items:center;">
                <div><p style="font-size:14px;color:#bfdbfe;">Late Logins</p><h1 style="margin-top:8px;font-size:34px;font-weight:800;"><%=late%></h1></div>
                <div style="font-size:42px;">⏰</div>
            </div>
        </div>
    </div>
</div>

<!-- ── Leave management ── -->
<div id="leavesSection" class="section hidden">
    <div class="light-theme-container">
        <div class="light-title">🍁 Leave Management Dashboard</div>
        <div style="display:flex;gap:18px;flex-wrap:wrap;margin-bottom:30px;">
            <div class="stat-box stat-approved">
                <p style="font-size:13px;font-weight:600;opacity:0.8;">Total Leaves Approved (This Month)</p>
                <h1 style="margin-top:6px;font-size:30px;font-weight:800;"><%=approvedLeavesThisMonth%> Days</h1>
            </div>
            <div class="stat-box stat-pending">
                <p style="font-size:13px;font-weight:600;opacity:0.8;">Pending Approvals</p>
                <h1 style="margin-top:6px;font-size:30px;font-weight:800;"><%=pendingLeavesThisMonth%> Days</h1>
            </div>
        </div>
        
        
        
        

        <div style="display:flex;gap:25px;flex-wrap:wrap;align-items:flex-start;">
            <div class="light-card light-form" style="flex:1;min-width:320px;max-width:450px;">
                <h3 style="color:#1e3a8a;font-size:19px;font-weight:700;margin-bottom:10px;">📋 Request New Leave</h3>
                <form action="ApplyLeaveServlet" method="POST" onsubmit="return confirmLeaveSubmit()">
                    <label>Start Date</label>
                    <input type="date" name="startDate" required>
                    <label>End Date</label>
                    <input type="date" name="endDate" required>
                    <label>Reason for Leave</label>
                    <textarea name="reason" rows="4" placeholder="Type your reason here…" required></textarea>
                    <button type="submit">Submit Leave Request</button>
                </form>
            </div>

            <div class="light-card" style="flex:1.5;min-width:400px;overflow-x:auto;">
                <h3 style="color:#1e3a8a;font-size:19px;font-weight:700;margin-bottom:18px;">📜 My Leave History & Status</h3>
                <table class="light-table">
                    <thead><tr><th>Dates</th><th>Days</th><th>Reason</th><th>Approval Status</th></tr></thead>
                    <tbody>
                    <%
                    try (Connection conH = DBConnection.getConnection()) {
                        PreparedStatement psH = conH.prepareStatement(
                            "SELECT start_date, end_date, reason, status FROM staff_leaves " +
                            "WHERE staff_id = (SELECT id FROM users WHERE username = ?) ORDER BY id DESC"
                        );
                        psH.setString(1, username);
                        ResultSet rsH = psH.executeQuery();
                        boolean hasLeaves = false;
                        while (rsH.next()) {
                            hasLeaves = true;
                            Date sDate       = rsH.getDate("start_date");
                            Date eDate       = rsH.getDate("end_date");
                            String reason    = esc(rsH.getString("reason"));
                            String lstatus   = rsH.getString("status");
                            long totalDays   = (Math.abs(eDate.getTime() - sDate.getTime()) / (1000 * 60 * 60 * 24)) + 1;
                    %>
                    <tr>
                        <td style="font-weight:500;"><%=sDate%> <span style="color:#94a3b8;">to</span> <%=eDate%></td>
                        <td style="font-weight:700;"><%=totalDays%></td>
                        <td style="max-width:150px;overflow:hidden;text-overflow:ellipsis;white-space:nowrap;color:#64748b;"><%=reason%></td>
                        <td>
                            <% if ("PENDING".equals(lstatus)) { %>
                                <span class="badge badge-pending">⏳ PENDING</span>
                            <% } else if ("APPROVED".equals(lstatus)) { %>
                                <span class="badge badge-approved">✅ APPROVED</span>
                            <% } else { %>
                                <span class="badge badge-rejected">❌ REJECTED</span>
                            <% } %>
                        </td>
                    </tr>
                    <%
                        }
                        if (!hasLeaves) {
                            out.print("<tr><td colspan='4' style='padding:20px;text-align:center;color:#94a3b8;'>No leave requests found.</td></tr>");
                        }
                    } catch (Exception e) {
                        e.printStackTrace();
                    }
                    %>
                    </tbody>
                </table>
            </div>
        </div>
    </div>
</div>

<div

id="bellPopup"

style="
display:none;
position:fixed;
top:90px;
right:30px;
width:340px;
max-height:500px;
overflow-y:auto;
background:#111827;
border-radius:18px;
padding:20px;
box-shadow:0 10px 40px rgba(0,0,0,0.4);
z-index:9999;
">

<h3 style="
margin-bottom:18px;
color:#facc15;
font-size:20px;
">

🔔 Notifications

</h3>


<!-- CANCEL REQUESTS -->

<%

try(

Connection bellCon =
DBConnection.getConnection()

){

PreparedStatement bellPs =
bellCon.prepareStatement(

"SELECT bill_id " +

"FROM bills " +

"WHERE status='CANCEL_REQUESTED' " +

"AND seen_by_staff='NO' " +

"ORDER BY bill_id DESC"

);

ResultSet bellRs =
bellPs.executeQuery();

while(bellRs.next()){

%>

<div style="
padding:14px;
margin-bottom:12px;
background:rgba(255,255,255,0.05);
border-radius:14px;
border-left:4px solid #ef4444;
">

❌ New Cancel Request

<br><br>

Order ID :

<b>

#<%=bellRs.getInt("bill_id")%>

</b>

</div>

<%

}


/* CUSTOMER SUPPORT */

PreparedStatement supportPs =
bellCon.prepareStatement(

"SELECT ticket_id " +

"FROM sibs_tickets " +

"WHERE ticket_status='OPEN' " +

"AND seen_by_staff='NO'"

);

ResultSet supportRs =
supportPs.executeQuery();

while(supportRs.next()){

%>

<div style="
padding:14px;
margin-bottom:12px;
background:rgba(255,255,255,0.05);
border-radius:14px;
border-left:4px solid #3b82f6;
">

👤 New Customer Support Ticket

<br><br>

Ticket ID :

<b>

#<%=supportRs.getInt("ticket_id")%>

</b>

</div>

<%

}

PreparedStatement deliveryBellPs =
bellCon.prepareStatement(

"SELECT message " +

"FROM notifications " +

"WHERE is_read=0 " +

"AND ( " +

"message LIKE '%Delivery Partner%' " +

"OR " +

"message LIKE '%delivered successfully%' " +

") " +

"ORDER BY id DESC"

);

ResultSet deliveryBellRs =
deliveryBellPs.executeQuery();

while(deliveryBellRs.next()){

%>

<div style="
padding:14px;
margin-bottom:12px;
background:rgba(255,255,255,0.05);
border-radius:14px;
border-left:4px solid #22c55e;
">

🚚

<%=deliveryBellRs.getString("message")%>

</div>

<%

}

PreparedStatement supportBellPs =
bellCon.prepareStatement(

"SELECT message " +

"FROM notifications " +

"WHERE is_read=0 " +

"AND message LIKE '%support ticket%' " +

"ORDER BY id DESC"

);

ResultSet supportBellRs =
supportBellPs.executeQuery();

while(supportBellRs.next()){

%>

<div style="
padding:14px;
margin-bottom:12px;
background:rgba(255,255,255,0.05);
border-radius:14px;
border-left:4px solid #f59e0b;
">

🎫

<%=supportBellRs.getString("message")%>

</div>

<%

}

}catch(Exception e){

e.printStackTrace();
}

%>

</div>

<!-- ── Notifications Center ── -->

<div id="notificationsSection" class="section hidden">

<div class="title">
🔔 Notifications Center
</div>

<div class="stats">

<%

try(

Connection con =
DBConnection.getConnection()

){

	PreparedStatement ps =
			con.prepareStatement(

			"SELECT * FROM notifications " +

			"WHERE ( " +

			"message LIKE '%Delivery Partner%' " +

			"OR message LIKE '%support ticket%' " +

			"OR message LIKE '%ONLINE%' " +

			"OR message LIKE '%OFFLINE%' " +

			"OR message LIKE '%BREAK%' " +

			"OR message LIKE '%delivered successfully%' " +

			") " +

			"ORDER BY id DESC"

			);
ResultSet rs =
ps.executeQuery();

boolean found = false;

while(rs.next()){

found = true;

int notificationId =
rs.getInt("id");

String message =
rs.getString("message");

String createdAt =
String.valueOf(
rs.getTimestamp("created_at")
);

%>

<div class="stat-card blue">

<h3>
🔔 Notification
</h3>

<p style="
margin-top:15px;
line-height:1.8;
font-size:15px;
">

<%=message%>

</p>

<p style="
margin-top:12px;
color:#94a3b8;
font-size:13px;
">

📅 <%=createdAt%>

</p>

<div style="
margin-top:20px;
display:flex;
gap:12px;
flex-wrap:wrap;
">

<a

href="DeleteNotificationServlet?id=<%=notificationId%>"

style="
padding:10px 18px;
border-radius:12px;
background:#ef4444;
color:white;
text-decoration:none;
font-weight:bold;
"

onclick="
return confirm(
'Delete this notification?'
);
"

>

🗑 Delete

</a>

</div>

</div>

<%

}

if(!found){

%>

<div class="stat-card green">

<h3>

✅ No Notifications Found

</h3>

</div>

<%

}

}catch(Exception e){

e.printStackTrace();

}

%>

</div>

<div style="
margin-top:30px;
text-align:center;
">

<a

href="ClearStaffNotificationsServlet"

style="
padding:14px 24px;
border-radius:16px;
background:#dc2626;
color:white;
text-decoration:none;
font-weight:bold;
font-size:16px;
"

onclick="
return confirm(
'Clear all notifications?'
);
"

>

🧹 Clear All Notifications

</a>

</div>

</div>

</div><!-- /.main -->

<script>
/* ── Live clock ─────────────────────────────────────────────────────────── */
function updateClock() {
    document.getElementById("liveClock").textContent = new Date().toLocaleTimeString();
}
setInterval(updateClock, 1000);
updateClock();

/* ── Attendance — localStorage keys scoped to username ─────────────────── */
const staffUser = "<%=esc(username)%>";
const workKey   = "staffWorkSeconds_" + staffUser;
const breakKey  = "staffBreakSeconds_" + staffUser;
const statusKey = "staffStatus_"       + staffUser;
const punchKey  = "staffPunchTime_"    + staffUser;

const dbStatus       = "<%=currentDBStatus%>";
const dbPunchInTime  = "<%=dbPunchInTimeStr%>";

if (dbStatus === "PUNCHED_OUT" || dbStatus === "OFFLINE") {
    localStorage.removeItem(statusKey);
    localStorage.removeItem(punchKey);
    localStorage.removeItem(workKey);
    localStorage.removeItem(breakKey);
}

let workSeconds   = 0;
let breakSeconds  = 0;
let currentStatus = "OFFLINE";

if (dbStatus === "WORKING") {
    currentStatus  = localStorage.getItem(statusKey) || "WORKING";
    const serverSecs = parseInt("<%=elapsedSecondsOnRefresh%>")  || 0;
    const localSecs  = parseInt(localStorage.getItem(workKey))    || 0;
    workSeconds  = Math.max(serverSecs, localSecs);
    breakSeconds = Math.max(parseInt("<%=savedBreakSecondsOnRefresh%>") || 0,
                            parseInt(localStorage.getItem(breakKey))     || 0);
    localStorage.setItem(statusKey, currentStatus);
    localStorage.setItem(punchKey,  dbPunchInTime);
} else {
    workSeconds   = parseInt(localStorage.getItem(workKey))  || 0;
    breakSeconds  = parseInt(localStorage.getItem(breakKey)) || 0;
    currentStatus = localStorage.getItem(statusKey) || "OFFLINE";
}

function initDashboard() {
    document.getElementById("punchInTime").textContent =
        localStorage.getItem(punchKey) || "--";

    const liveStatusEl = document.getElementById("liveStatus");
    const attStatusEl  = document.getElementById("attendanceStatus");

    if (currentStatus === "WORKING") {
        liveStatusEl.textContent = "🟢 ONLINE";
        liveStatusEl.style.background = "rgba(34,197,94,0.15)";
        liveStatusEl.style.color      = "#4ade80";
        attStatusEl.textContent = "Working";
    } else if (currentStatus === "BREAK") {
        liveStatusEl.textContent = "☕ ON BREAK";
        liveStatusEl.style.background = "rgba(245,158,11,0.15)";
        liveStatusEl.style.color      = "#fbbf24";
        attStatusEl.textContent = "On Break";
    } else if (currentStatus === "PUNCHED_OUT") {
        liveStatusEl.textContent = "🔴 PUNCHED OUT";
        liveStatusEl.style.background = "rgba(239,68,68,0.15)";
        liveStatusEl.style.color      = "#f87171";
        attStatusEl.textContent = "Completed";
    } else {
        liveStatusEl.textContent = "⚪ OFFLINE";
        liveStatusEl.style.background = "rgba(255,255,255,0.08)";
        liveStatusEl.style.color      = "white";
        attStatusEl.textContent = "Not Started";
    }
    updateDisplay();
}

setInterval(function () {
    if (currentStatus === "WORKING") {
        workSeconds++;
        localStorage.setItem(workKey, workSeconds);
    } else if (currentStatus === "BREAK") {
        breakSeconds++;
        localStorage.setItem(breakKey, breakSeconds);
    }
    updateDisplay();
}, 1000);

function updateDisplay() {
    const wHrs  = Math.floor(workSeconds  / 3600);
    const wMins = Math.floor((workSeconds  % 3600) / 60);
    document.getElementById("workingHours").textContent = wHrs + "h " + wMins + "m";
    document.getElementById("breakTime").textContent    = Math.floor(breakSeconds / 60) + " mins";
}

function staffPunchIn() {
    if (currentStatus !== "OFFLINE") { alert("You are already checked in or finished today!"); return; }
    localStorage.setItem(statusKey, "WORKING");
    localStorage.setItem(workKey,   "0");
    localStorage.setItem(breakKey,  "0");
    localStorage.setItem(punchKey,  new Date().toLocaleTimeString([], {hour:"2-digit", minute:"2-digit", second:"2-digit"}));
    window.location.href = "AttendanceServlet?action=punchIn";
}

function staffBreakIn() {
    if (currentStatus !== "WORKING") { alert("You must be actively working to start a break!"); return; }
    localStorage.setItem(statusKey, "BREAK");
    currentStatus = "BREAK";
    initDashboard();
    window.location.href = "AttendanceServlet?action=breakIn";
}

function staffBreakOut() {
    if (currentStatus !== "BREAK") { alert("You are not currently on a break!"); return; }
    localStorage.setItem(statusKey, "WORKING");
    currentStatus = "WORKING";
    initDashboard();
    window.location.href = "AttendanceServlet?action=breakOut";
}

function staffPunchOut() {
    if (currentStatus !== "WORKING" && currentStatus !== "BREAK") {
        alert("Cannot punch out if not checked in!");
        return;
    }
    if (confirm("Are you sure you want to punch out for the day?")) {
        localStorage.setItem(statusKey, "PUNCHED_OUT");
        currentStatus = "PUNCHED_OUT";
        initDashboard();
        window.location.href = "AttendanceServlet?action=punchOut";
    }
}

function searchAttendance() {
    const input = document.getElementById("attendanceSearch").value;
    document.querySelectorAll(".attendanceRow").forEach(row => {
        const dateCell = row.cells[0].innerText;
        row.style.display = (!input || dateCell.includes(input)) ? "" : "none";
    });
}

window.onload = initDashboard;


function toggleBellPopup(){

	let popup =
	document.getElementById(
	'bellPopup'
	);

	if(
	popup.style.display === 'block'
	){

	popup.style.display = 'none';

	}else{

	popup.style.display = 'block';

	fetch(
	'ResetCustomerSupportCountServlet'
	);

	fetch(
	'ResetCancelRequestCountServlet'
	);

	fetch(
	'ResetDeliveryNotificationServlet'
	);

	}
}
</script>

</body>
</html>
