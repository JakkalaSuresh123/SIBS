<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>

<!DOCTYPE html>

<html>
<head>
<meta charset="UTF-8">
<title>SIBS - Login</title>

<style>

* {
margin: 0;
padding: 0;
box-sizing: border-box;
font-family: Arial, sans-serif;
}

html, body {
height: 100%;
}

body {
display: flex;
justify-content: center;
align-items: center;
min-height: 100vh;

background: linear-gradient(135deg, #667eea, #764ba2);
color: #fff;
}

.login-box {
background: rgba(255, 255, 255, 0.15);
padding: 40px 50px;
border-radius: 12px;
box-shadow: 0 8px 32px rgba(0,0,0,0.3);
width: 400px;
backdrop-filter: blur(10px);
-webkit-backdrop-filter: blur(10px);
border: 1px solid rgba(255,255,255,0.3);
color: #fff;
text-align: center; 
}

h2, p.subtitle, h3 {
color: #f0e9ff; 
margin-bottom: 15px;
}

label {
color: #d1c4e9;
font-weight: bold;
font-size: 14px;
margin-bottom: 8px;
display: block;
text-align: left;
}

.form-group {
margin-bottom: 25px; 
text-align: left;
}

input {
width: 100%;
padding: 12px 15px;
border: none;
border-radius: 6px;
font-size: 14px;
outline: none;
background-color: rgba(255,255,255,0.25);
color: #fff;
transition: background-color 0.3s ease, border 0.3s ease;
}

input::placeholder {
color: #ddd;
}

input:focus {
background-color: rgba(255,255,255,0.4);
border: 1px solid #b39ddb;
}

button {
width: 100%;
padding: 14px;
background-color: #5e35b1; 
color: white;
border: none;
border-radius: 6px;
font-size: 18px;
font-weight: bold;
cursor: pointer;
transition: background-color 0.3s ease;
margin-top: 10px;
}

button:hover {
background-color: #4527a0;
}

.error {
background-color: #ffcccc;
color: #b71c1c;
padding: 10px;
border-radius: 6px;
margin-bottom: 15px;
text-align: center;
font-size: 14px;
}

.success {
background-color: #dcedc8;
color: #33691e;
padding: 10px;
border-radius: 6px;
margin-bottom: 15px;
text-align: center;
font-size: 14px;
}

.register-link {
text-align: center;
margin-top: 25px;
font-size: 14px;
color: #d1c4e9;
}

.register-link a {
color: #b39ddb;
text-decoration: none;
font-weight: bold;
}

.register-link a:hover {
text-decoration: underline;
}

/* NEW BUTTON STYLE */

.customer-register{
margin-top:15px;
padding:12px;
background:#00b894;
border-radius:6px;
}

.customer-register a{
color:white;
text-decoration:none;
font-weight:bold;
display:block;
}

.customer-register:hover{
background:#00997a;
}

</style>

</head>

<body>

<div class="login-box">

<h2>📘 SIBS</h2>
<p class="subtitle">Smart Inventory & Billing System</p>
<h3>Admin and Staff Login</h3>

<% if(request.getAttribute("error") != null) { %>

<div class="error">
<%= request.getAttribute("error") %>
</div>
<% } %>

<% if(request.getAttribute("success") != null) { %>

<div class="success">
<%= request.getAttribute("success") %>
</div>
<% } %>

<form action="login" method="post">

<div class="form-group">
<label>Username</label>
<input type="text" name="username"
placeholder="Enter username" required/>
</div>

<div class="form-group">
<label>Password</label>
<input type="password" name="password"
placeholder="Enter password" required/>
</div>

<button type="submit">Login</button>

</form>

<div class="register-link">
Don't have Admin/Staff account?
<a href="register.jsp">Register here</a>
</div>

<!-- NEW CUSTOMER REGISTER BUTTON -->



</div>

</body>
</html>
