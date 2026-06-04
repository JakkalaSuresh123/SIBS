<%@ page session="true" %>
<%
Object d = session.getAttribute("delivery");
%>

<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>SIBS - Delivery Panel</title>

<link href="https://fonts.googleapis.com/css2?family=Poppins:wght@300;400;500;600;700&display=swap" rel="stylesheet">

<style>

*{
margin:0;
padding:0;
box-sizing:border-box;
font-family:'Poppins',sans-serif;
}

html,body{
height:100%;
overflow:hidden;
}

body{
display:flex;
justify-content:center;
align-items:center;
min-height:100vh;

background:
linear-gradient(rgba(2,6,23,0.90), rgba(2,6,23,0.96)),
url('images/deliverybg.jpg');

background-size:cover;
background-position:center;
position:relative;
color:#fff;
}

/* BACKGROUND GLOW */

body::before{
content:'';
position:absolute;
width:520px;
height:520px;
background:#facc15;
filter:blur(190px);
opacity:0.08;
top:-150px;
right:-120px;
border-radius:50%;
}

body::after{
content:'';
position:absolute;
width:450px;
height:450px;
background:#0ea5e9;
filter:blur(180px);
opacity:0.07;
bottom:-180px;
left:-100px;
border-radius:50%;
}

/* MAIN PANEL */

.panel-box{

position:relative;
z-index:2;

width:430px;

padding:45px 40px;

border-radius:28px;

background:rgba(255,255,255,0.07);

backdrop-filter:blur(18px);
-webkit-backdrop-filter:blur(18px);

border:1px solid rgba(255,255,255,0.08);

box-shadow:
0 15px 45px rgba(0,0,0,0.70),
0 0 30px rgba(255,255,255,0.03);

text-align:center;

animation:fadeIn 0.9s ease;
}

/* COMPANY LOGO */

.logo-box{

width:120px;
height:120px;

margin:auto;
margin-bottom:22px;

border-radius:30px;

background:
linear-gradient(135deg,#facc15,#eab308);

display:flex;
justify-content:center;
align-items:center;

box-shadow:
0 0 35px rgba(250,204,21,0.35);

position:relative;

overflow:hidden;
}

.logo-box::before{

content:'';

position:absolute;

width:140%;
height:140%;

background:
linear-gradient(
120deg,
transparent,
rgba(255,255,255,0.35),
transparent
);

transform:rotate(25deg);

animation:shine 3s linear infinite;
}

.logo-text{

position:relative;
z-index:2;

display:flex;
flex-direction:column;
align-items:center;
justify-content:center;

font-size:42px;
font-weight:700;
color:#000;
line-height:1;
}

.logo-name{

font-size:22px;
font-weight:800;

letter-spacing:2px;

margin-top:8px;

color:#000;
}

/* BRAND */

h2{
font-size:38px;
font-weight:700;
letter-spacing:1px;

color:#facc15;

margin-bottom:5px;

text-shadow:0 0 15px rgba(250,204,21,0.15);
}

.subtitle{
font-size:14px;
color:#94a3b8;
margin-bottom:32px;
letter-spacing:0.8px;
}

/* SECTION TITLE */

h3{
font-size:21px;
font-weight:500;
color:#f8fafc;
margin-bottom:24px;
}

/* BUTTONS */

button{

width:100%;

padding:15px;

border:none;
border-radius:16px;

font-size:15px;
font-weight:600;

cursor:pointer;

transition:0.35s ease;

margin-top:15px;

letter-spacing:0.5px;
}

/* LOGIN */

.login-btn{

background:
linear-gradient(135deg,#facc15,#eab308);

color:#000;

box-shadow:
0 8px 20px rgba(250,204,21,0.35);
}

.login-btn:hover{

transform:translateY(-3px) scale(1.02);

background:
linear-gradient(135deg,#fde047,#ca8a04);

box-shadow:
0 12px 25px rgba(250,204,21,0.45);
}

/* REGISTER */

.register-btn{

background:
linear-gradient(135deg,#22c55e,#16a34a);

color:white;

box-shadow:
0 8px 20px rgba(34,197,94,0.28);
}

.register-btn:hover{

transform:translateY(-3px) scale(1.02);

background:
linear-gradient(135deg,#4ade80,#15803d);
}

/* DASHBOARD */

.normal-btn{

background:
linear-gradient(135deg,#1e293b,#334155);

color:white;

box-shadow:
0 8px 20px rgba(15,23,42,0.35);
}

.normal-btn:hover{

transform:translateY(-3px) scale(1.02);

background:
linear-gradient(135deg,#334155,#475569);
}

/* LOGOUT */

.logout-btn{

background:
linear-gradient(135deg,#ef4444,#dc2626);

color:white;

box-shadow:
0 8px 20px rgba(239,68,68,0.28);
}

.logout-btn:hover{

transform:translateY(-3px) scale(1.02);

background:
linear-gradient(135deg,#f87171,#b91c1c);
}

/* FOOTER */

.footer{

margin-top:30px;

font-size:12px;

color:#64748b;

letter-spacing:0.6px;
}

/* ANIMATION */

@keyframes fadeIn{

from{
opacity:0;
transform:translateY(25px);
}

to{
opacity:1;
transform:translateY(0);
}

}

@keyframes shine{

0%{
left:-160%;
}

100%{
left:160%;
}

}

/* MOBILE */

@media(max-width:500px){

.panel-box{
width:92%;
padding:40px 25px;
}

h2{
font-size:32px;
}

.logo-box{
width:100px;
height:100px;
}

}

</style>

</head>

<body>

<div class="panel-box">

<!-- COMPANY LOGO -->

<div class="logo-box">

<div class="logo-text">
&#128666;

<div class="logo-name">
SIBS
</div>

</div>

</div>

<h2>SIBS</h2>

<p class="subtitle">
Smart Delivery Management System
</p>

<% if(d == null){ %>

<h3>
Delivery Partner Access
</h3>

<button class="login-btn"
onclick="location.href='deliveryLogin.jsp'">

&#128274; Login

</button>

<button class="register-btn"
onclick="location.href='deliveryRegister.jsp'">

&#128221; Register

</button>

<% } else { %>

<h3>
Welcome Delivery Partner &#128075;
</h3>

<button class="normal-btn"
onclick="location.href='deliveryDashboard.jsp'">

&#127968; Open Dashboard

</button>

<button class="logout-btn"
onclick="location.href='deliveryLogout.jsp'">

&#10060; Logout

</button>

<% } %>

<div class="footer">
Powered By SIBS Technologies
</div>

</div>

</body>
</html>