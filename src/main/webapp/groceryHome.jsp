<%@ page language="java" contentType="text/html; charset=UTF-8"%>

<!DOCTYPE html>

<html>
<head>
<meta charset="UTF-8">
<title>Smart Grocery Shop</title>

<style>

*{
margin:0;
padding:0;
box-sizing:border-box;
font-family:Segoe UI;
}

body{
background:#022c22;
color:white;
min-height:100vh;
}


.navbar{
display:flex;
justify-content:space-between;
align-items:center;
padding:20px 40px;
background:rgba(0,0,0,0.4);
}

.logo{
font-size:22px;
font-weight:bold;
}

/* Hero Section */

.hero{
text-align:center;
padding:100px 20px;
background-image:url('https://images.unsplash.com/photo-1542838132-92c53300491e');
background-size:cover;
background-position:center;
position:relative;
}

.hero::before{
content:"";
position:absolute;
top:0;
left:0;
width:100%;
height:100%;
background:rgba(0,0,0,0.6);
}

.hero-content{
position:relative;
z-index:1;
}

.hero h1{
font-size:42px;
margin-bottom:20px;
}

.hero p{
color:#d1fae5;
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

.customer-register{
background:#22c55e;
}

.customer-login{
background:#f59e0b;
}

.customer-register:hover{
background:#16a34a;
}

.customer-login:hover{
background:#d97706;
}

/* Features */

.features{
display:grid;
grid-template-columns:repeat(auto-fit,minmax(250px,1fr));
gap:25px;
padding:40px;
background:rgba(6,78,59,0.55);
backdrop-filter: blur(6px);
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
color:#d1fae5;
}

/* Footer */

.footer{
text-align:center;
padding:20px;
background:#022c22;
margin-top:30px;
}

</style>

</head>

<body>

<div class="navbar">
<div class="logo">
🛒 Smart Grocery Shop
</div>
</div>

<div class="hero">

<div class="hero-content">

<h1>Welcome to Smart Grocery Shop</h1>

<p>
Fresh Vegetables, Fruits, Groceries & Daily Essentials at One Place
</p>

<div class="btn-container">

<a href="customerRegistraion.jsp" class="btn customer-register">
Customer Registration
</a>

<a href="customerLogin.jsp" class="btn customer-login">
Customer Login
</a>

</div>

</div>

</div>

<div class="features">

<div class="card">
<h3>🥬 Fresh Vegetables</h3>
<p>Farm fresh vegetables delivered daily</p>
</div>

<div class="card">
<h3>🍎 Fruits</h3>
<p>Healthy and fresh seasonal fruits</p>
</div>

<div class="card">
<h3>🛍 Grocery Items</h3>
<p>All daily grocery items available</p>
</div>

<div class="card">
<h3>🚚 Fast Delivery</h3>
<p>Quick and safe doorstep delivery</p>
</div>

</div>

<div class="footer">
© 2026 Smart Grocery Shop
</div>

</body>

</html>