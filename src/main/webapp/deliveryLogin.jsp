<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>

<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>SIBS - Delivery Login</title>

<style>

* {
margin: 0;
padding: 0;
box-sizing: border-box;
font-family: 'Segoe UI', sans-serif;
}

body {
display: flex;
justify-content: center;
align-items: center;
height: 100vh;

/* 🔥 PREMIUM DARK GOLD BACKGROUND */
background: linear-gradient(135deg, #020617, #0f172a);
color: #fff;
}

.login-box {
background: rgba(255, 255, 255, 0.05);
padding: 45px;
border-radius: 14px;
width: 380px;
box-shadow: 0 10px 40px rgba(0,0,0,0.7);
border: 1px solid rgba(255,255,255,0.08);
backdrop-filter: blur(12px);
text-align: center;
}

h2 {
color: #facc15;
margin-bottom: 10px;
}

.subtitle {
color: #94a3b8;
margin-bottom: 20px;
}

h3 {
color: #e2e8f0;
margin-bottom: 20px;
}

.form-group {
margin-bottom: 18px;
text-align: left;
}

label {
font-size: 13px;
color: #cbd5e1;
margin-bottom: 5px;
display: block;
}

/* INPUT STYLE */
input {
width: 100%;
padding: 12px;
border-radius: 8px;
border: none;
background: #1e293b;
color: #fff;
font-size: 14px;
transition: 0.3s;
}

input::placeholder {
color: #94a3b8;
}

input:focus {
outline: none;
box-shadow: 0 0 6px #facc15;
background: #334155;
}


button {
width: 100%;
padding: 13px;
background: linear-gradient(135deg, #facc15, #eab308);
border: none;
border-radius: 8px;
color: #000;
font-size: 16px;
font-weight: bold;
cursor: pointer;
transition: 0.3s;
margin-top: 10px;
}

button:hover {
transform: scale(1.05);
background: linear-gradient(135deg, #fde047, #ca8a04);
}

/* BACK LINK */
.back-link {
margin-top: 20px;
font-size: 14px;
}

.back-link a {
color: #facc15;
text-decoration: none;
font-weight: bold;
}

.back-link a:hover {
text-decoration: underline;
}

.success-box{

position:fixed;

top:25px;
left:50%;

transform:translateX(-50%);

z-index:9999;

background:
linear-gradient(135deg,#16a34a,#15803d);

color:white;

padding:16px 28px;

border-radius:14px;

font-size:14px;
font-weight:600;

box-shadow:
0 10px 30px rgba(0,0,0,0.35);

animation:
slideDown 0.5s ease;

min-width:340px;

text-align:center;
}

/* ANIMATION */

@keyframes slideDown{

from{
opacity:0;
transform:
translateX(-50%)
translateY(-25px);
}

to{
opacity:1;
transform:
translateX(-50%)
translateY(0);
}

}

</style>

</head>

<body>

<%
String success =
(String)session.getAttribute("success");

if(success != null){
%>

<div class="success-box">
<%= success %>
</div>

<%
session.removeAttribute("success");
}
%>

<div class="login-box">

<h2>🚚 SIBS</h2>
<p class="subtitle">Delivery Management System</p>
<h3>Delivery Boy Login</h3>

<form action="deliveryLogin" method="post">

<div class="form-group">
<label>Name</label>
<input type="text" name="name" placeholder="Enter your name" required> 
</div>

<div class="form-group">
<label>Phone</label>
<input type="text" name="phone" placeholder="Enter phone number" required>
</div>

<div class="form-group">
<label>Password</label>
<input type="password" name="password" placeholder="Enter password" required>
</div>

<button type="submit">Login</button>

</form>

<div class="back-link">
<a href="deliveryHome.jsp">⬅ Back</a>
</div>

</div>

</body>
</html>