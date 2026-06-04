<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="com.sibs.model.User" %>
<%@ page import="java.sql.*" %>
<%@ page import="com.sibs.util.DBConnection" %>

<%
HttpSession sess = request.getSession(false);

if(sess == null || sess.getAttribute("user") == null) {
    response.sendRedirect("login.jsp");
    return;
}

if(request.getAttribute("totalUsers") == null) {
    response.sendRedirect("dashboard");
    return;
}

User loggedUser = (User) sess.getAttribute("user");
String role = loggedUser.getRole();
String username = loggedUser.getUsername();
int leaveNotificationCount = 0;
int kycNotificationCount = 0;
int deliveryPartnerNotificationCount = 0;


try{

Connection kycCon =
DBConnection.getConnection();

PreparedStatement kycPs =
kycCon.prepareStatement(

"SELECT COUNT(*) " +

"FROM delivery_boys " +

"WHERE kyc_status='PENDING' " +

"AND is_seen=0"

);

ResultSet kycRs =
kycPs.executeQuery();

if(kycRs.next()){

kycNotificationCount =
kycRs.getInt(1);
}

}catch(Exception e){

e.printStackTrace();
}

try{

Connection dpCon =
DBConnection.getConnection();

PreparedStatement dpPs =
dpCon.prepareStatement(

"SELECT COUNT(*) " +

"FROM notifications " +

"WHERE is_read=0 " +

"AND (" +

"message LIKE '%ONLINE%' " +

"OR message LIKE '%OFFLINE%' " +

"OR message LIKE '%BREAK%' " +

"OR message LIKE '%Delivery Partner%'" +

")"

);

ResultSet dpRs =
dpPs.executeQuery();

if(dpRs.next()){

deliveryPartnerNotificationCount =
dpRs.getInt(1);
}

}catch(Exception e){

e.printStackTrace();
}


try{

Connection leaveCon =
DBConnection.getConnection();

PreparedStatement leavePs =
leaveCon.prepareStatement(

"SELECT COUNT(*) FROM staff_leaves " +

"WHERE status='PENDING'"

);

ResultSet leaveRs =
leavePs.executeQuery();

if(leaveRs.next()){

leaveNotificationCount =
leaveRs.getInt(1);
}

}catch(Exception e){

e.printStackTrace();
}
int attendanceNotificationCount = 0;
int bellNotificationCount = 0;
int totalNotificationCount = 0;

try{

Connection notifyCon =
DBConnection.getConnection();

PreparedStatement notifyPs =
notifyCon.prepareStatement(

"SELECT COUNT(*) FROM notifications " +

"WHERE is_read=0 " +

"AND (" +

"message LIKE '%Check-In%' " +

"OR message LIKE '%Break%' " +

"OR message LIKE '%Attendance%' " +

"OR message LIKE '%checked in%' " +

"OR message LIKE '%checked out%'" +

")"

);

ResultSet notifyRs =
notifyPs.executeQuery();

if(notifyRs.next()){

	attendanceNotificationCount =
			notifyRs.getInt(1);
}



}catch(Exception e){

e.printStackTrace();
}

Connection bellCon =
DBConnection.getConnection();

PreparedStatement bellPs =
bellCon.prepareStatement(

"SELECT COUNT(*) FROM notifications " +

"WHERE is_read=0 " +

"AND (" +

"message LIKE '%Check-In%' " +
"OR message LIKE '%Break%' " +
"OR message LIKE '%Attendance%' " +
"OR message LIKE '%checked in%' " +
"OR message LIKE '%checked out%' " +

"OR message LIKE '%ONLINE%' " +
"OR message LIKE '%OFFLINE%' " +
"OR message LIKE '%Delivery Partner%' " +

"OR message LIKE '%New User Added%' " +

"OR message LIKE '%Low Stock%' " +


")"

);
ResultSet bellRs =
bellPs.executeQuery();

if(bellRs.next()){

bellNotificationCount =
bellRs.getInt(1);
}
totalNotificationCount =
bellNotificationCount;

int totalUsers = (Integer) request.getAttribute("totalUsers");
String attendanceDate = request.getParameter("attendanceDate");
%>

<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>SIBS - Dashboard</title>

<style>
* { margin:0; padding:0; box-sizing:border-box; font-family: Arial,sans-serif; }

body {
background: linear-gradient(135deg, #1e293b, #0f172a);
color: #fff;
min-height: 100vh;
}

/* Navbar */
.navbar {
background: linear-gradient(90deg, #141e30, #243b55);
padding:15px 30px;
display:flex;
justify-content: space-between;
align-items:center;
color:white;
box-shadow: 0 2px 10px rgba(0,0,0,0.3);
margin-left:220px;
}

.navbar a {
color:white;
text-decoration:none;
background-color: #3b82f6;
padding: 8px 15px;
border-radius:5px;
margin-left:15px;
}

.navbar a:hover{ background:#2563eb; }

.notificationBell{
background:none !important;
padding:0 !important;
margin:0 !important;
box-shadow:none !important;
}

.notificationBell:hover{
background:none !important;
transform:scale(1.05);
}

.container { display:flex; min-height: calc(100vh - 55px); }

/* Sidebar */
.sidebar {
width:220px;
height:100vh;
position:fixed;
top:0; left:0;
overflow-y:auto;
background: linear-gradient(180deg, #141e30, #243b55);
padding:20px 0;
z-index:1000;
}

.sidebar h3 {
color:#94a3b8;
font-size:12px;
padding:10px 20px;
text-transform:uppercase;
}

.sidebar a {
display:block;
color:#e2e8f0;
text-decoration:none;
padding:12px 20px;
font-size:14px;
transition:0.3s;
}

.sidebar a:hover { background:#1e3a8a; }

/* Main */
.main { flex:1; padding:30px; margin-left:220px; }
.main h3{ color:#ffffff; margin-bottom:20px; font-size:24px; font-weight:bold; }

/* Welcome Box */
.welcome-box {
background: linear-gradient(135deg,#ff7e5f,#feb47b);
color:white;
padding:20px;
border-radius:12px;
margin-bottom:25px;
box-shadow:0 6px 15px rgba(0,0,0,0.2);
}

.welcome-box h4{ font-size:20px; margin-bottom:5px; }
.welcome-box p{ color:#e5e7eb; }

/* Cards Layout */
.cards {
display:grid;
grid-template-columns: repeat(auto-fit,minmax(220px,1fr));
gap:25px;
margin-top:20px;
}

.card {
background: linear-gradient(135deg,#1f2937,#111827);
padding:25px;
border-radius:14px;
text-align:center;
box-shadow:0 8px 20px rgba(0,0,0,0.35);
transition:0.3s ease;
cursor:pointer;
color:white;
}

.card:hover{
transform:translateY(-6px);
box-shadow:0 15px 30px rgba(0,0,0,0.45);
}

.card h4{
color:#9ca3af;
margin-bottom:10px;
font-size:13px;
text-transform:uppercase;
letter-spacing:1px;
}

.card p{ font-size:30px; font-weight:bold; color:#60a5fa; }
.card.green{ background: linear-gradient(135deg,#064e3b,#022c22); }
.card.green p{ color:#34d399; }
.card.red{ background: linear-gradient(135deg,#7f1d1d,#450a0a); }
.card.red p{ color:#f87171; }
.card.orange{ background: linear-gradient(135deg,#78350f,#451a03); }
.card.orange p{ color:#fbbf24; }

select option{ background:#1e293b; color:white; }

/* APPROVAL BUTTONS DESIGN */
.btn-approve {
background: #22c55e; color: white; border: none; padding: 6px 12px; 
border-radius: 6px; font-weight: bold; cursor: pointer; margin-right: 5px;
}
.btn-reject {
background: #ef4444; color: white; border: none; padding: 6px 12px; 
border-radius: 6px; font-weight: bold; cursor: pointer;
}
.badge-warning {
background: #b91c1c; color: white; padding: 3px 8px; 
border-radius: 4px; font-size: 11px; font-weight: bold; display: inline-block; margin-top: 4px;
}
</style>
</head>

<body>

<div class="navbar">
<h2>📘 SIBS — Smart Inventory & Billing System</h2>
<div style="
display:flex;
align-items:center;
gap:18px;
">

<!-- NOTIFICATION BELL -->

<a

href="#"

onclick="toggleNotifications(); return false;"

class="notificationBell"

style="
position:relative;
cursor:pointer;
font-size:28px;
text-decoration:none;
background:none;
padding:0;
margin:0;
">

🔔

<% if(totalNotificationCount > 0){ %>

<span style="
position:absolute;
top:-10px;
right:-12px;
background:red;
color:white;
font-size:11px;
font-weight:bold;
padding:4px 8px;
border-radius:50%;
min-width:22px;
text-align:center;
">

<%=totalNotificationCount%>

</span>

<% } %>

</a>

<!-- USER -->

<div>

👤 <%= username %> (<%= role %>)

</div>

<a href="index.jsp">

Logout

</a>

</div>
</div>

<div

id="notificationPopup"

style="
display:none;
position:fixed;
top:70px;
right:30px;
width:380px;
max-height:500px;
overflow-y:auto;
background:#1e293b;
border-radius:18px;
padding:20px;
box-shadow:0 10px 30px rgba(0,0,0,0.4);
z-index:9999;
">

<div style="
display:flex;
justify-content:space-between;
align-items:center;
margin-bottom:18px;
">

<h3 style="
color:#facc15;
margin:0;
">

🔔 Notifications

</h3>

<button

onclick="clearAllNotifications()"

style="
background:#ef4444;
border:none;
padding:8px 14px;
border-radius:8px;
color:white;
font-size:13px;
font-weight:bold;
cursor:pointer;
">

🗑 Clear All

</button>

</div>

<%

try{

Connection popupCon =
DBConnection.getConnection();

PreparedStatement popupPs =
popupCon.prepareStatement(

"SELECT * FROM notifications " +

"WHERE (" +

"message LIKE '%Check-In%' " +
"OR message LIKE '%Break%' " +
"OR message LIKE '%Attendance%' " +
"OR message LIKE '%checked in%' " +
"OR message LIKE '%checked out%' " +

"OR message LIKE '%ONLINE%' " +
"OR message LIKE '%OFFLINE%' " +
"OR message LIKE '%Delivery Partner%' " +

"OR message LIKE '%New User Added%' " +

"OR message LIKE '%Low Stock%' " +

") " +

"ORDER BY id DESC LIMIT 15"

);

ResultSet popupRs =
popupPs.executeQuery();

while(popupRs.next()){

%>

<div style="
padding:14px;
margin-bottom:12px;
background:rgba(255,255,255,0.05);
border-radius:12px;
border-left:4px solid #3b82f6;
">

<div style="
display:flex;
justify-content:space-between;
align-items:flex-start;
gap:10px;
">

<div style="
font-size:14px;
font-weight:600;
color:white;
">

<%=popupRs.getString("message")%>

</div>

<div
class="menuWrapper"

style="position:relative;">

<button

onclick="toggleMenu(
'menu<%=popupRs.getInt("id")%>'
)"

style="
background:none;
border:none;
color:white;
font-size:18px;
cursor:pointer;
">

⋮

</button>

<div

class="notificationMenu"

id="menu<%=popupRs.getInt("id")%>"

style="
display:none;
position:absolute;
right:0;
top:25px;
background:#111827;
border-radius:10px;
padding:8px;
min-width:100px;
box-shadow:0 10px 25px rgba(0,0,0,0.3);
z-index:999;
">

<a

href="DeleteNotificationServlet?id=<%=popupRs.getInt("id")%>"

style="
display:block;
padding:8px;
color:#ef4444;
text-decoration:none;
font-size:14px;
border-radius:6px;
">

🗑 Delete

</a>

</div>

</div>

</div>

<div style="
font-size:11px;
color:#94a3b8;
margin-top:6px;
">

<%=popupRs.getTimestamp("created_at")%>

</div>

</div>

<%
}

try{

Connection extraCon =
DBConnection.getConnection();


// LEAVE REQUESTS

PreparedStatement leavePopupPs =
extraCon.prepareStatement(

"SELECT sl.*,u.username " +

"FROM staff_leaves sl " +

"INNER JOIN users u " +

"ON sl.staff_id=u.id " +

"WHERE sl.status='PENDING'"

);

ResultSet leavePopupRs =
leavePopupPs.executeQuery();

while(leavePopupRs.next()){

%>

<div style="
padding:14px;
margin-bottom:12px;
background:rgba(255,255,255,0.05);
border-radius:12px;
border-left:4px solid #f59e0b;
">

<div style="
font-size:14px;
font-weight:600;
color:white;
">

🍁 Leave Request :

<%=leavePopupRs.getString("username")%>

</div>

</div>

<%

}


// KYC REQUESTS

PreparedStatement kycPopupPs =
extraCon.prepareStatement(

"SELECT name " +

"FROM delivery_boys " +

"WHERE kyc_status='PENDING' " +

"AND is_seen=0"

);

ResultSet kycPopupRs =
kycPopupPs.executeQuery();

while(kycPopupRs.next()){

%>

<div style="
padding:14px;
margin-bottom:12px;
background:rgba(255,255,255,0.05);
border-radius:12px;
border-left:4px solid #22c55e;
">

<div style="
font-size:14px;
font-weight:600;
color:white;
">

🪪 New KYC Request :

<%=kycPopupRs.getString("name")%>

</div>

</div>

<%

}

}catch(Exception e){

e.printStackTrace();
}

}catch(Exception e){

e.printStackTrace();
}
%>

</div>

<div class="container">
<div class="sidebar">
<h3>Main Menu</h3>
<a href="dashboard">🏠 Dashboard</a>
<a href="viewProducts.jsp">📦 View Products</a>
<a href="addProduct.jsp">➕ Add Product</a>
<a href="adminViewBills.jsp">📄 View Bills</a>
<a href="sales.jsp">💰 Sales</a>
<a href="inventory.jsp">🏭 Inventory</a>

<% if(role.equals("admin")) { %>
<h3>Admin Menu</h3>
<a href="addUser.jsp">👥 Add User</a>
<a href="viewUsers">👁️ View Users</a>
<a href="reports.jsp">📈 Reports</a>
<a href="#"

onclick="showAttendance()"

style="position:relative;">

📅 Staff Attendance

<% if(attendanceNotificationCount > 0){ %>

<span style="
position:absolute;
top:8px;
right:12px;
background:red;
color:white;
font-size:11px;
font-weight:bold;
padding:4px 8px;
border-radius:50%;
">

<%=attendanceNotificationCount%>

</span>

<% } %>

</a>
<a

href="#"

onclick="showLeaveRequests()"

style="position:relative;">

🍁 Leave Requests

<% if(leaveNotificationCount > 0){ %>

<span style="
position:absolute;
top:8px;
right:12px;
background:red;
color:white;
font-size:11px;
font-weight:bold;
padding:4px 8px;
border-radius:50%;
">

<%=leaveNotificationCount%>

</span>

<% } %>

</a>
<a href="adminSettlements.jsp">💰 Settlements</a>
<a

href="adminDeliveryKyc.jsp"

style="position:relative;">

🪪 Delivery KYC Requests

<% if(kycNotificationCount > 0){ %>

<span style="
position:absolute;
top:8px;
right:12px;
background:red;
color:white;
font-size:11px;
font-weight:bold;
padding:4px 8px;
border-radius:50%;
">

<%=kycNotificationCount%>

</span>

<% } %>

</a>
<a

href="adminDeliveryBoys.jsp"

style="position:relative;">

🚚 Delivery Partners

<% if(deliveryPartnerNotificationCount > 0){ %>

<span style="
position:absolute;
top:8px;
right:12px;
background:red;
color:white;
font-size:11px;
font-weight:bold;
padding:4px 8px;
border-radius:50%;
">

<%=deliveryPartnerNotificationCount%>

</span>

<% } %>

</a>
<a href="#" onclick="showSlotHistory()">🕒 Delivery Performance</a>
<% } %>
</div>

<div class="main">
<div class="welcome-box">
<h4>Welcome back, <%= username %> 👋</h4>
<p>You are logged in as <strong><%= role %></strong></p>
</div>

<h3>Dashboard Overview</h3>

<div class="cards">
<div class="card">
<h4>Total Products</h4>
<p><%= request.getAttribute("totalProducts") %></p>
</div>

<div class="card green">
<h4>Total Sales</h4>
<p>&#8377; <%=String.format("%.2f", request.getAttribute("totalSales"))%></p>
</div>

<div class="card red" onclick="showLowStock()">
<h4>Low Stock</h4>
<p><%= request.getAttribute("lowStock") %></p>
</div>

<div class="card orange">
<h4>Total Users</h4>
<p><%= totalUsers %></p>
</div>

<div class="card green" onclick="window.location.href='adminSettlements.jsp'">
<h4>Settlements</h4>
<p>💰 View</p>
</div>

<div class="card orange" onclick="window.location.href='adminWithdrawals.jsp'">
<h4>Delivery Withdrawals</h4>
<p>&#128176; View</p>
</div>
</div>

<div class="card" id="lowStockSection" style="display:none; margin-top:30px; padding:25px; text-align:left; overflow-x:auto;">
<h3 style="margin-bottom:20px;">⚠ Low Stock Products</h3>
<table style="width:100%; border-collapse:collapse;">
<tr style="background: rgba(255,255,255,0.08);"><th style="padding:14px;">Product</th><th style="padding:14px;">Category</th><th style="padding:14px;">Stock</th></tr>
<%
try{
Connection con4 = DBConnection.getConnection();
PreparedStatement ps4 = con4.prepareStatement("SELECT * FROM products WHERE quantity <= 10 ORDER BY quantity ASC");
ResultSet rs4 = ps4.executeQuery();
while(rs4.next()){
	

	try{

	Connection lowCon =
	DBConnection.getConnection();

	String lowMsg =

	"⚠ Low Stock Alert: " +

	rs4.getString("product_name") +

	" only " +

	rs4.getInt("quantity") +

	" left";

	PreparedStatement checkPs =
	lowCon.prepareStatement(

	"SELECT COUNT(*) FROM notifications " +

	"WHERE message=?"

	);

	checkPs.setString(
	1,
	lowMsg
	);

	ResultSet checkRs =
	checkPs.executeQuery();

	boolean exists = false;

	if(checkRs.next()){

	exists = checkRs.getInt(1) > 0;

	}

	if(!exists){

	PreparedStatement insertPs =
	lowCon.prepareStatement(

	"INSERT INTO notifications " +

	"(user_id,message,is_read) " +

	"VALUES(?,?,0)"

	);

	insertPs.setInt(
	1,
	0
	);

	insertPs.setString(
	2,
	lowMsg
	);

	insertPs.executeUpdate();

	}

	}catch(Exception e){

	e.printStackTrace();

	}

	%>

<tr style="border-bottom: 1px solid rgba(255,255,255,0.08);">
<td style="padding:14px;">📦 <%=rs4.getString("product_name")%></td>
<td style="padding:14px;"><%=rs4.getString("category")%></td>
<td style="padding:14px; color:#ef4444; font-weight:700;"><%=rs4.getInt("quantity")%></td>
</tr>
<% } }catch(Exception e){ e.printStackTrace(); } %>
</table>
</div>

<div class="card" id="slotHistorySection" style="display:none; margin-top:30px; padding:25px; text-align:left; overflow-x:auto;">
<h3 style="margin-bottom:20px;">🚚 Delivery Partner Performance</h3>
<table style="width:100%; border-collapse:collapse;">
<tr style="background: rgba(255,255,255,0.08);">
<th style="padding:14px;">Delivery Boy</th><th style="padding:14px;">Slots Booked</th><th style="padding:14px;">Working Time</th><th style="padding:14px;">Break Time</th><th style="padding:14px;">Orders Delivered</th><th style="padding:14px;">Incentive</th>
</tr>
<%
try{
Connection con5 = DBConnection.getConnection();
PreparedStatement ps5 = con5.prepareStatement(
"SELECT d.name, COUNT(s.id) AS total_slots, COALESCE(SUM(s.break_minutes),0) AS total_break, COALESCE(SUM(s.orders_completed),0) AS total_orders, COALESCE(SUM(s.incentive),0) AS total_incentive FROM delivery_boys d LEFT JOIN delivery_slots s ON d.id = s.delivery_boy_id GROUP BY d.id"
);
ResultSet rs5 = ps5.executeQuery();
while(rs5.next()){
long totalBreak = rs5.getLong("total_break");
int totalSlots = rs5.getInt("total_slots");
int workingHours = totalSlots * 2;
%>
<tr style="border-bottom: 1px solid rgba(255,255,255,0.08);">
<td style="padding:14px; font-weight:700;">🚚 <%=rs5.getString("name")%></td>
<td style="padding:14px; color:#3b82f6; font-weight:700;"><%=totalSlots%></td>
<td style="padding:14px; color:#22c55e; font-weight:700;"><%=workingHours%> hrs</td>
<td style="padding:14px; color:#f59e0b; font-weight:700;"><%=totalBreak%> mins</td>
<td style="padding:14px; color:#facc15; font-weight:700;"><%=rs5.getInt("total_orders")%></td>
<td style="padding:14px; color:#34d399; font-weight:700;">₹ <%=rs5.getDouble("total_incentive")%></td>
</tr>
<% } }catch(Exception e){ e.printStackTrace(); } %>
</table>
</div>

<div class="card" id="attendanceSection" style="display:none; margin-top:30px; padding:25px; text-align:left; overflow-x:auto;">
<h3 style="margin-bottom:20px;">📅 Staff Attendance</h3>

<div style="
background:rgba(255,255,255,0.05);
padding:20px;
border-radius:16px;
margin-bottom:25px;
">

<h3 style="
margin-bottom:18px;
color:#facc15;
">

🔔 Latest Attendance Notifications

</h3>

<%

try{

Connection nCon =
DBConnection.getConnection();

PreparedStatement nPs =
nCon.prepareStatement(

"SELECT * FROM notifications " +

"WHERE message LIKE '%Check-In%' " +

"OR message LIKE '%Break%' " +

"OR message LIKE '%Attendance%' " +

"OR message LIKE '%checked in%' " +

"OR message LIKE '%checked out%' " +

"ORDER BY id DESC LIMIT 10"

);

ResultSet nRs =
nPs.executeQuery();

while(nRs.next()){

%>

<div style="
padding:14px;
margin-bottom:12px;
background:rgba(255,255,255,0.06);
border-radius:12px;
border-left:4px solid #3b82f6;
">

<div style="
font-size:15px;
font-weight:600;
">

<%=nRs.getString("message")%>

</div>

<div style="
font-size:12px;
color:#94a3b8;
margin-top:6px;
">

<%=nRs.getTimestamp("created_at")%>

</div>

</div>

<%
}

PreparedStatement resetPs =
nCon.prepareStatement(

		"UPDATE notifications SET is_read=1 " +

		"WHERE message LIKE '%Check-In%' " +

		"OR message LIKE '%Break%' " +

		"OR message LIKE '%Attendance%' " +

		"OR message LIKE '%checked in%' " +

		"OR message LIKE '%checked out%'"

);

resetPs.executeUpdate();

}catch(Exception e){

e.printStackTrace();
}
%>

</div>

<div style="display:flex; gap:15px; flex-wrap:wrap; margin-bottom:20px;">
<input type="date" id="attendanceDateSearch" onchange="filterAttendance()" style="padding:12px; border:none; border-radius:12px; background: rgba(255,255,255,0.08); color:white;">
<select id="attendanceFilter" onchange="filterAttendance()" style="padding:12px; border:none; border-radius:12px; background: rgba(255,255,255,0.08); color:white;">
<option value="">All</option><option value="FULL_DAY">Present</option><option value="HALF_DAY">Half Day</option><option value="ABSENT">Absent</option><option value="WORKING">Working</option>
</select>
<input type="text" id="attendanceSearch" placeholder="🔍 Search Staff" onkeyup="filterAttendance()" style="padding:12px; border:none; border-radius:12px; background: rgba(255,255,255,0.08); color:white; width:220px;">
</div>

<table style="width:100%; border-collapse:collapse;">
<tr style="background: rgba(255,255,255,0.08);">
<th style="padding:14px;">Date</th><th style="padding:14px;">Staff</th><th style="padding:14px;">Punch In</th><th style="padding:14px;">Punch Out</th><th style="padding:14px;">Break Time</th><th style="padding:14px;">Working Hours</th><th style="padding:14px;">Status</th>
</tr>
<%
try{
Connection con6 = DBConnection.getConnection();
PreparedStatement ps6 = con6.prepareStatement("SELECT sa.*,u.username FROM staff_attendance sa INNER JOIN users u ON sa.staff_id=u.id ORDER BY sa.attendance_date DESC");
ResultSet rs6 = ps6.executeQuery();
while(rs6.next()){
String attendance = rs6.getString("attendance_status");
if(attendance == null){ attendance = "WORKING"; }
%>
<tr class="attendanceRow" data-date="<%=rs6.getDate("attendance_date")%>" data-status="<%=attendance%>" data-staff="<%=rs6.getString("username")%>" style="border-bottom: 1px solid rgba(255,255,255,0.08);">
<td style="padding:14px;"><%=rs6.getDate("attendance_date")%></td>
<td style="padding:14px; font-weight:700;">👤 <%=rs6.getString("username")%></td>
<td style="padding:14px;"><% Timestamp pin = rs6.getTimestamp("punch_in"); out.print(pin != null ? new java.text.SimpleDateFormat("hh:mm a").format(pin) : "--"); %></td>
<td style="padding:14px;"><% Timestamp pout = rs6.getTimestamp("punch_out"); out.print(pout != null ? new java.text.SimpleDateFormat("hh:mm a").format(pout) : "--"); %></td>
<td style="padding:14px;"><% int breakSec = rs6.getInt("total_break_seconds"); out.print((breakSec / 60) + "m " + (breakSec % 60) + "s"); %></td>
<td style="padding:14px;"><%=String.format("%.2f hrs", rs6.getDouble("working_hours"))%></td>
<td style="padding:14px; font-weight:700;">
<% if("FULL_DAY".equals(attendance)){ %><span style="color:#22c55e;">✅ PRESENT</span>
<% } else if("HALF_DAY".equals(attendance)){ %><span style="color:#facc15;">☀ HALF DAY</span>
<% } else if("ABSENT".equals(attendance)){ %><span style="color:#ef4444;">❌ ABSENT</span>
<% } else { %><span style="color:#3b82f6;">🟢 WORKING</span><% } %>
</td>
</tr>
<% } }catch(Exception e){ e.printStackTrace(); } %>
</table>
</div>

<div class="card" id="leaveRequestsSection" style="display:none; margin-top:30px; padding:25px; text-align:left; overflow-x:auto;">
<h3 style="margin-bottom:20px;">🍁 Staff Leave Requests</h3>
<div style="
background:rgba(255,255,255,0.05);
padding:18px;
border-radius:16px;
margin-bottom:20px;
">

<h3 style="
color:#facc15;
margin-bottom:15px;
">

🔔 Leave Request Notifications

</h3>

<%

try{

Connection notifyCon =
DBConnection.getConnection();

PreparedStatement notifyPs =
notifyCon.prepareStatement(

"SELECT sl.*,u.username " +

"FROM staff_leaves sl " +

"INNER JOIN users u " +

"ON sl.staff_id=u.id " +

"WHERE sl.status='PENDING' " +

"ORDER BY sl.id DESC"

);

ResultSet notifyRs =
notifyPs.executeQuery();

while(notifyRs.next()){

%>

<div style="
padding:14px;
margin-bottom:12px;
background:rgba(255,255,255,0.06);
border-radius:12px;
border-left:4px solid #f59e0b;
">

<div style="
font-size:15px;
font-weight:600;
color:white;
">

🍁 <%=notifyRs.getString("username")%>

requested leave

</div>

<div style="
margin-top:6px;
font-size:13px;
color:#cbd5e1;
">

📅

<%=notifyRs.getDate("start_date")%>

to

<%=notifyRs.getDate("end_date")%>

</div>

</div>

<%
}

}catch(Exception e){

e.printStackTrace();
}
%>

</div>
<table style="width:100%; border-collapse:collapse;">
<tr style="background: rgba(255,255,255,0.08);">
<th style="padding:14px;">Staff Name</th>
<th style="padding:14px;">Duration</th>
<th style="padding:14px;">Total Days</th>
<th style="padding:14px;">Reason</th>
<th style="padding:14px;">Current Month Used</th>
<th style="padding:14px;">Status</th>
<th style="padding:14px;">Action</th>
</tr>
<%
try {
    Connection conLeave = DBConnection.getConnection();
    // లీవ్ రిక్వెస్ట్‌లను వాళ్ళ యూజర్‌నేమ్‌తో సహా తెచ్చుకోవడం
    PreparedStatement psLeave = conLeave.prepareStatement(
        "SELECT sl.*, u.username, " +
        "(SELECT COALESCE(SUM(DATEDIFF(end_date, start_date) + 1), 0) FROM staff_leaves WHERE staff_id = sl.staff_id AND status='APPROVED' AND MONTH(start_date) = MONTH(CURDATE()) AND YEAR(start_date) = YEAR(CURDATE())) as approved_count " +
        "FROM staff_leaves sl INNER JOIN users u ON sl.staff_id = u.id ORDER BY sl.id DESC"
    );
    ResultSet rsLeave = psLeave.executeQuery();
    while(rsLeave.next()) {
        int leaveId = rsLeave.getInt("id");
        String staffName = rsLeave.getString("username");
        Date sDate = rsLeave.getDate("start_date");
        Date eDate = rsLeave.getDate("end_date");
        String leaveReason = rsLeave.getString("reason");
        String lStatus = rsLeave.getString("status");
        int approvedCount = rsLeave.getInt("approved_count");
        
        long diffInMillies = Math.abs(eDate.getTime() - sDate.getTime());
        long totalDays = (diffInMillies / (1000 * 60 * 60 * 24)) + 1;
%>
<tr style="border-bottom: 1px solid rgba(255,255,255,0.08);">
    <td style="padding:14px; font-weight:700;">👤 <%=staffName%></td>
    <td style="padding:14px;"><%=sDate%> to <%=eDate%></td>
    <td style="padding:14px; font-weight:700; color:#cbd5e1;"><%=totalDays%> Days</td>
    <td style="padding:14px; max-width:200px; overflow:hidden; text-overflow:ellipsis; white-space:nowrap;"><%=leaveReason%></td>
    <td style="padding:14px;">
        <span style="font-weight:700;"><%=approvedCount%> / 3</span>
        <% if(approvedCount >= 3) { %>
            <br><span class="badge-warning">⚠️ Limit Reached</span>
        <% } %>
    </td>
    <td style="padding:14px; font-weight:700;">
        <% if("PENDING".equals(lStatus)) { %><span style="color:#facc15;">⏳ PENDING</span>
        <% } else if("APPROVED".equals(lStatus)) { %><span style="color:#22c55e;">✅ APPROVED</span>
        <% } else { %><span style="color:#ef4444;">❌ REJECTED</span><% } %>
    </td>
    <td style="padding:14px;">
        <% if("PENDING".equals(lStatus)) { %>
            <button class="btn-approve" onclick="updateLeaveStatus(<%=leaveId%>, 'APPROVED')">Approve</button>
            <button class="btn-reject" onclick="updateLeaveStatus(<%=leaveId%>, 'REJECTED')">Reject</button>
        <% } else { %>
            <span style="color:#94a3b8; font-size:13px;">No Action</span>
        <% } %>
    </td>
</tr>
<%
    }
} catch(Exception e) { e.printStackTrace(); }
%>
</table>
</div>

</div>

<div id="rejectionModal" style="display: none; position: fixed; top: 0; left: 0; width: 100%; height: 100%; background: rgba(0,0,0,0.6); backdrop-filter: blur(5px); z-index: 9999; justify-content: center; align-items: center;">
    <div style="background: linear-gradient(135deg, #1e293b, #0f172a); border: 1px solid rgba(255,255,255,0.1); width: 420px; padding: 30px; border-radius: 24px; box-shadow: 0 20px 40px rgba(0,0,0,0.5); color: white; font-family: inherit;">
        <h3 style="margin-top: 0; color: #ef4444; font-size: 20px; font-weight: 700; margin-bottom: 15px; display: flex; align-items: center; gap: 8px;">
            ⚠️ Select Rejection Reason
        </h3>
        
        <input type="hidden" id="modalLeaveId">
        
        <label style="display:block; font-size:12px; color:#94a3b8; text-transform:uppercase; font-weight:600; margin-bottom:8px;">Reason Category</label>
        <select id="reasonDropdown" onchange="toggleOtherReasonField()" style="width:100%; padding:12px; background:rgba(15,23,42,0.8); border:1px solid rgba(255,255,255,0.1); border-radius:12px; color:white; font-size:14px; outline:none; margin-bottom: 15px; cursor: pointer;">
            <option value="Critical project delivery / Deadline near">Critical project delivery / Deadline near</option>
            <option value="Shortage of staff on these dates">Shortage of staff on these dates</option>
            <option value="Previous leaves already availed this month">Previous leaves already availed this month</option>
            <option value="Client meetings scheduled during this period">Client meetings scheduled during this period</option>
            <option value="OTHERS">Others (Type manual reason...)</option>
        </select>
        
        <div id="customReasonWrapper" style="display: none; margin-bottom: 20px;">
            <label style="display:block; font-size:12px; color:#94a3b8; text-transform:uppercase; font-weight:600; margin-bottom:8px;">Custom Reason</label>
            <textarea id="customReasonText" rows="3" placeholder="Enter specific reason here..." style="width:100%; background:rgba(15,23,42,0.8); border-radius:12px; color:white; padding:12px; border:1px solid rgba(255,255,255,0.1); outline:none; font-family:inherit; font-size:14px; resize:none;"></textarea>
        </div>
        
        <div style="display: flex; gap: 12px; justify-content: flex-end; margin-top: 20px;">
            <button onclick="closeRejectionModal()" style="background: rgba(255,255,255,0.08); border: none; padding: 10px 18px; border-radius: 10px; color: white; cursor: pointer; font-weight: 600;">Cancel</button>
            <button onclick="submitRejection()" style="background: linear-gradient(135deg, #ef4444, #b91c1c); border: none; padding: 10px 18px; border-radius: 10px; color: white; cursor: pointer; font-weight: 700; box-shadow: 0 4px 12px rgba(239,68,68,0.3);">Reject Leave</button>
        </div>
    </div>
</div>
</div>

<script>
function showLowStock(){
	let section = document.getElementById("lowStockSection");
	section.style.display = section.style.display === "none" ? "block" : "none";
}
function showSlotHistory(){
	let section = document.getElementById("slotHistorySection");
	section.style.display = section.style.display === "none" ? "block" : "none";
}
function showAttendance(){
	let section = document.getElementById("attendanceSection");
	section.style.display = section.style.display === "none" ? "block" : "none";
}
// NEW: LEAVE PANEL TOGGLE FUNCTION
function showLeaveRequests() {

let section =
document.getElementById(
"leaveRequestsSection"
);

section.style.display =
section.style.display === "none"
? "block"
: "none";

fetch(
'ResetLeaveNotificationServlet'
);

}

// NEW: AJAX OR FORM SUBMISSION TO UPDATE STATUS
// అడ్మిన్ Approve లేదా Reject నొక్కినప్పుడు రన్ అయ్యే మెయిన్ ఫంక్షన్
function updateLeaveStatus(leaveId, status) {
    if (status === 'REJECTED') {
        // రిజెక్ట్ అయితే పాపప్ మోడల్ ఓపెన్ చెయ్
        document.getElementById("modalLeaveId").value = leaveId;
        document.getElementById("rejectionModal").style.display = "flex";
        
        // రీసెట్ ఫీల్డ్స్
        document.getElementById("reasonDropdown").selectedIndex = 0;
        document.getElementById("customReasonWrapper").style.display = "none";
        document.getElementById("customReasonText").value = "";
    } else {
        if (confirm("Are you sure you want to approve this leave request?")) {
            window.location.href = "UpdateLeaveStatusServlet?id=" + leaveId + "&status=" + status;
        }
    }
}

// డ్రాప్‌డౌన్‌లో 'Others' నొక్కినప్పుడు టెక్స్ట్ బాక్స్ చూపించడానికి
function toggleOtherReasonField() {
    var dropdown = document.getElementById("reasonDropdown");
    var wrapper = document.getElementById("customReasonWrapper");
    if (dropdown.value === "OTHERS") {
        wrapper.style.display = "block";
    } else {
        wrapper.style.display = "none";
    }
}

function closeRejectionModal() {
    document.getElementById("rejectionModal").style.display = "none";
}

// ఫైనల్‌గా రీజన్‌తో సబ్మిట్ చేసినప్పుడు
function submitRejection() {
    var leaveId = document.getElementById("modalLeaveId").value;
    var dropdown = document.getElementById("reasonDropdown");
    var finalReason = dropdown.value;
    
    // ఒకవేళ అడ్మిన్ 'Others' సెలెక్ట్ చేస్తే టెక్స్ట్ బాక్స్ లోని వాల్యూ తీసుకుంటుంది
    if (dropdown.value === "OTHERS") {
        var customText = document.getElementById("customReasonText").value.trim();
        if (customText === "") {
            alert("Please type the specific reason for rejection!");
            return;
        }
        finalReason = customText;
    }
    
    closeRejectionModal();
    // సర్వ్‌లెట్ కి యుఆర్ఎల్ ద్వారా పంపడం
    window.location.href = "UpdateLeaveStatusServlet?id=" + leaveId + "&status=REJECTED&adminReason=" + encodeURIComponent(finalReason);
}

function filterAttendance(){
	let date = document.getElementById("attendanceDateSearch").value;
	let status = document.getElementById("attendanceFilter").value;
	let search = document.getElementById("attendanceSearch").value.toLowerCase();
	let rows = document.querySelectorAll(".attendanceRow");

	rows.forEach(function(row){
		let rowDate = row.getAttribute("data-date");
		let rowStatus = row.getAttribute("data-status");
		let rowStaff = row.getAttribute("data-staff").toLowerCase();

		let dateMatch = date === "" || rowDate === date;
		let statusMatch = status === "" || rowStatus === status;
		let staffMatch = rowStaff.includes(search);

		if(dateMatch && statusMatch && staffMatch){
			row.style.display = "";
		} else {
			row.style.display = "none";
		}
	});
}

function toggleNotifications(){

	let popup =
	document.getElementById(
	"notificationPopup"
	);

	if(
	popup.style.display === "block"
	){

	popup.style.display = "none";

	}else{

	popup.style.display = "block";

	fetch(
	'ResetAllNotificationsServlet'
	);

	}
	}
	
function toggleMenu(id){

	let menu =

	document.getElementById(id);

	let allMenus =

	document.querySelectorAll(
	'.notificationMenu'
	);

	allMenus.forEach(function(m){

	if(m.id !== id){

	m.style.display = 'none';

	}

	});

	if(menu.style.display === 'block'){

	menu.style.display = 'none';

	}else{

	menu.style.display = 'block';

	}

}

document.addEventListener(
'click',
function(e){

if(!e.target.closest('.menuWrapper')){

document
.querySelectorAll(
'.notificationMenu'
)
.forEach(function(m){

m.style.display = 'none';

});

}

});

function clearAllNotifications(){

	if(confirm("Are you sure you want to clear all notifications?")){

	fetch('ClearAdminNotificationsServlet')

	.then(response => response.text())

	.then(data => {

	location.reload();

	});

	}

	}
</script>
</body>
</html>