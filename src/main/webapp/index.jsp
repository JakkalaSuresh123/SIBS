<%@ page language="java" contentType="text/html; charset=UTF-8"%>

<!DOCTYPE html>

<html>
<head>
<meta charset="UTF-8">
<title>Smart Inventory & Billing System</title>

<style>

*{
margin:0;
padding:0;
box-sizing:border-box;
font-family:Segoe UI;
}

body{
background:linear-gradient(135deg,#0f172a,#1e293b,#020617);
color:white;
min-height:100vh;
}


.navbar{
display:flex;
justify-content:space-between;
align-items:center;
padding:20px 40px;
background:rgba(255,255,255,0.05);
}

.logo{
font-size:22px;
font-weight:bold;
}

/* Hero Section */

.hero{
text-align:center;
padding:80px 20px;
}

.hero h1{
font-size:42px;
margin-bottom:20px;
}

.hero p{
color:#cbd5e1;
font-size:18px;
margin-bottom:40px;
}

/* Buttons */

.btn-container{
display:flex;
justify-content:center;
gap:20px;
flex-wrap:wrap;
}

.btn{
padding:14px 30px;
border-radius:8px;
text-decoration:none;
color:white;
font-weight:bold;
transition:0.3s;
}

.admin-btn{
background:#3b82f6;
}

.customer-btn{
background:#22c55e;
}

.login-btn{
background:#f59e0b;
}

.admin-btn:hover{
background:#2563eb;
}

.customer-btn:hover{
background:#16a34a;
}

.login-btn:hover{
background:#d97706;
}

/* Features */

.features{
display:grid;
grid-template-columns:repeat(auto-fit,minmax(250px,1fr));
gap:25px;
padding:40px;
}

.card{
background:rgba(255,255,255,0.05);
padding:25px;
border-radius:12px;
text-align:center;
transition:0.3s;
}

.card:hover{
transform:translateY(-6px);
background:rgba(255,255,255,0.08);
}

.card h3{
margin-bottom:10px;
}

.card p{
color:#cbd5e1;
}

/* Footer */

.footer{
text-align:center;
padding:20px;
background:rgba(255,255,255,0.05);
margin-top:30px;
}

</style>

</head>

<body>

<div class="navbar">
<div class="logo">
📘 Smart Inventory & Billing System
</div>
</div>

<div class="hero">

<h1>Smart Inventory & Billing System</h1>

<p>
Manage Products, Billing, Customers and Reports in One Place
</p>

<div class="btn-container">

<a href="register.jsp" class="btn admin-btn">
Admin Registration
</a>

<a href="login.jsp" class="btn login-btn">
Login
</a>

</div>

</div>

<div class="features">

<div class="card">
<h3>📦 Inventory Management</h3>
<p>Manage stock and products easily</p>
</div>

<div class="card">
<h3>🧾 Billing System</h3>
<p>Create bills quickly and efficiently</p>
</div>

<div class="card">
<h3>📊 Reports</h3>
<p>Track business performance</p>
</div>

<div class="card">
<h3>👥 User Management</h3>
<p>Admin & Customer management</p>
</div>

</div>

<div class="footer">
© 2026 Smart Inventory & Billing System
</div>

</body>

</html>
