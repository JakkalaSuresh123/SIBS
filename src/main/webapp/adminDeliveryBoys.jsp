<%@ page import="java.util.*" %>
<%@ page import="com.sibs.dao.*" %>
<%@ page import="com.sibs.model.*" %>

<%

DeliveryBoyDAO dao =
new DeliveryBoyDAO();

List<DeliveryBoy> list =
dao.getAllDeliveryBoys();

%>

<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>SIBS - Delivery Partners</title>

<style>

*{
margin:0;
padding:0;
box-sizing:border-box;
font-family:'Segoe UI',sans-serif;
}

body{

background:
#f1f5f9;

padding:35px;
}

/* HEADER */

.header{

margin-bottom:35px;
}

.title{

font-size:42px;
font-weight:800;

color:#0f172a;
}

.sub{

margin-top:8px;

font-size:15px;

color:#64748b;
}

/* GRID */

.grid{

display:grid;

grid-template-columns:
repeat(auto-fit,minmax(380px,1fr));

gap:25px;
}

/* CARD */

.card{

background:white;

border-radius:30px;

padding:24px;

box-shadow:
0 10px 30px rgba(15,23,42,0.08);

transition:0.35s;

border:1px solid #e2e8f0;
}

.card:hover{

transform:
translateY(-8px);

box-shadow:
0 18px 40px rgba(15,23,42,0.15);
}

/* TOP */

.top{

display:flex;
align-items:center;
justify-content:space-between;

margin-bottom:25px;
}

/* LEFT */

.left{

display:flex;
align-items:center;
gap:16px;
}

/* PROFILE */

.profile-box{

position:relative;
}

.profile{

width:90px;
height:90px;

border-radius:24px;

object-fit:cover;

object-position:top;

border:4px solid #e2e8f0;

background:#f8fafc;
}

/* DOT */

.dot{

position:absolute;

right:-2px;
bottom:-2px;

width:20px;
height:20px;

border-radius:50%;

border:3px solid white;
}

.online-dot{
background:#22c55e;
}

.offline-dot{
background:#ef4444;
}

.break-dot{
background:#f59e0b;
}

/* NAME */

.name{

font-size:26px;
font-weight:800;

color:#0f172a;
}

.phone{

margin-top:5px;

font-size:14px;

color:#64748b;
}

/* BADGE */

.badge{

margin-top:10px;

display:inline-block;

padding:7px 18px;

border-radius:40px;

font-size:12px;
font-weight:700;

letter-spacing:0.5px;
}
.online-time{

margin-top:10px;

font-size:13px;

font-weight:600;

color:#475569;

background:#f8fafc;

padding:8px 12px;

border-radius:12px;

display:inline-block;
}

.online{

background:#dcfce7;
color:#166534;
}

.offline{

background:#fee2e2;
color:#991b1b;
}

.break{

background:#fef3c7;
color:#92400e;
}

/* STATUS BOX */

.status-box{

padding:10px 16px;

border-radius:18px;

font-size:12px;
font-weight:700;

background:#0f172a;

color:white;
}

/* INFO */

.info{

display:flex;
flex-direction:column;

gap:14px;
}

.row{

background:#f8fafc;

padding:16px 18px;

border-radius:18px;

display:flex;
justify-content:space-between;
align-items:center;

border:1px solid #e2e8f0;
}

.label{

font-size:13px;

font-weight:600;

color:#64748b;
}

.value{

font-size:15px;

font-weight:800;

color:#0f172a;
}

/* EMPTY */

.empty{

background:white;

padding:80px;

border-radius:30px;

text-align:center;

font-size:22px;

color:#64748b;

box-shadow:
0 10px 25px rgba(0,0,0,0.08);
}

</style>

</head>

<body>

<!-- HEADER -->

<div class="header">

<div class="title">

&#128666; Delivery Partners

</div>

<div class="sub">

Manage delivery executives, availability and live delivery activity

</div>

</div>

<%

if(list == null || list.isEmpty()){

%>

<div class="empty">

No Delivery Partners Found

</div>

<%

}else{

%>

<div class="grid">

<%

for(DeliveryBoy d:list){

String availability =
d.getAvailabilityStatus();

if(availability == null){
availability = "OFFLINE";
}

String cls = "offline";
String dot = "offline-dot";

if("ONLINE".equalsIgnoreCase(
availability)){

cls = "online";
dot = "online-dot";
}

else if("BREAK".equalsIgnoreCase(
availability)){

cls = "break";
dot = "break-dot";
}

%>

<!-- CARD -->

<div class="card">

<!-- TOP -->

<div class="top">

<div class="left">

<!-- IMAGE -->

<div class="profile-box">

<img
src="<%=request.getContextPath()%>/images/<%=d.getProfileImage()%>"
class="profile">

<div class="dot <%=dot%>"></div>

</div>

<!-- DETAILS -->

<div>

<div class="name">

<%=d.getName()%>

</div>

<div class="phone">

&#128222; <%=d.getPhone()%>

</div>

<div class="badge <%=cls%>">

<%=availability%>

</div>

<%

if("ONLINE".equalsIgnoreCase(
availability)

&& d.getLoginTime()!=null){

%>

<div class="online-time">

&#128339;

Online since

<%= new java.text.SimpleDateFormat(
"hh:mm a"
).format(
d.getLoginTime()
) %>

</div>

<%
}
%>

</div>

</div>

<!-- DELIVERY STATUS -->

<div class="status-box">

<%=availability%>

</div>

</div>

<!-- INFO -->

<div class="info">

<div class="row">

<div class="label">

KYC Status

</div>

<div class="value">

<%=d.getKycStatus()%>

</div>

</div>

<div class="row">

<div class="label">

Duty Login

</div>

<div class="value">

<%=d.getLoginTime()%>

</div>

</div>

<div class="row">

<div class="label">

Current Availability

</div>

<div class="value">

<%=availability%>

</div>

</div>

</div>

</div>

<%
}
%>

</div>

<%
}
%>

</body>
</html>