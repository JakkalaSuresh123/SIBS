<%@ page language="java" contentType="text/html; charset=UTF-8"
pageEncoding="UTF-8"%>

<%
String success =
request.getParameter("success");
%>

<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>SIBS Grocery - Delivery Registration</title>

<style>

*{
margin:0;
padding:0;
box-sizing:border-box;
font-family:'Segoe UI',sans-serif;
}

/* BODY */

body{

display:flex;

justify-content:center;

align-items:center;

min-height:100vh;

padding:30px;

background:
linear-gradient(rgba(0,0,0,0.75),rgba(0,0,0,0.75)),
url('images/delivery-bg.jpg');

background-size:cover;
background-position:center;
background-attachment:fixed;
}

/* CARD */

.register-box{

width:650px;
max-width:95%;

background:rgba(15,23,42,0.94);

padding:40px;

border-radius:24px;

backdrop-filter:blur(14px);

box-shadow:0 12px 45px rgba(0,0,0,0.7);

border:1px solid rgba(250,204,21,0.25);

color:white;

animation:fadeIn 0.5s ease;
}

/* ANIMATION */

@keyframes fadeIn{

from{
opacity:0;
transform:translateY(20px);
}

to{
opacity:1;
transform:translateY(0);
}

}

/* LOGO */

.logo{

text-align:center;

margin-bottom:15px;
}

.logo-circle{

width:100px;
height:100px;

margin:auto;

border-radius:50%;

background:
linear-gradient(135deg,#0f172a,#2563eb);

display:flex;

justify-content:center;
align-items:center;

border:4px solid #facc15;

box-shadow:0 0 25px rgba(250,204,21,0.4);

font-size:38px;
font-weight:bold;
color:#facc15;

letter-spacing:2px;
}

/* BRAND */

.brand{

text-align:center;

font-size:38px;

font-weight:bold;

color:#facc15;

margin-top:15px;

letter-spacing:1px;
}

/* SUBTITLE */

.subtitle{

text-align:center;

font-size:14px;

color:#cbd5e1;

margin-top:8px;

margin-bottom:32px;

line-height:1.8;
}

/* PROGRESS */

.progress-container{

width:100%;

display:flex;

justify-content:center;

align-items:center;

margin-bottom:35px;
}

.progress-wrapper{

display:flex;

align-items:center;

justify-content:center;

gap:2px;

flex-wrap:nowrap;
}

.step{

display:flex;

flex-direction:column;

align-items:center;

width:80px;
}

.circle{

width:42px;
height:42px;

border-radius:50%;

background:#16a34a;

display:flex;

justify-content:center;
align-items:center;

font-weight:bold;

color:white;

border:2px solid #22c55e;

font-size:15px;

box-shadow:0 0 10px rgba(34,197,94,0.4);
}

.step.inactive .circle{

background:#334155;

border-color:#64748b;

box-shadow:none;
}

.label{

margin-top:8px;

font-size:11px;

color:#e2e8f0;

text-align:center;

line-height:1.4;
}

.line{

width:28px;
height:4px;

background:#22c55e;

border-radius:10px;
}

.inactive-line{
background:#475569;
}

/* FORM */

.form-group{

margin-bottom:18px;
}

label{

display:block;

margin-bottom:7px;

font-size:13px;

font-weight:600;

color:#f8fafc;
}

/* INPUT */

input{

width:100%;

height:50px;

border:none;

border-radius:12px;

padding:0 15px;

background:#1e293b;

color:white;

font-size:14px;

transition:0.3s;
}

input::placeholder{
color:#94a3b8;
}

input:focus{

outline:none;

background:#334155;

box-shadow:0 0 10px #facc15;
}

/* ERROR */

.error{

font-size:12px;

margin-top:5px;

color:#ff6b6b;
}

/* BUTTON */

button{

width:100%;

height:54px;

border:none;

border-radius:14px;

background:
linear-gradient(135deg,#facc15,#d4af37);

color:black;

font-size:17px;

font-weight:bold;

cursor:pointer;

margin-top:22px;

transition:0.3s;

box-shadow:0 4px 18px rgba(250,204,21,0.4);
}

button:hover{

transform:translateY(-2px) scale(1.02);

background:
linear-gradient(135deg,#fde047,#b8962e);
}

/* SUCCESS */

.success-box{

margin-top:20px;

padding:15px;

background:rgba(34,197,94,0.12);

border:1px solid #22c55e;

border-radius:12px;

text-align:center;

font-size:14px;

line-height:1.8;

color:#bbf7d0;
}

/* INFO */

.info{

margin-top:20px;

padding:15px;

background:rgba(255,255,255,0.06);

border-radius:12px;

font-size:13px;

line-height:1.9;

color:#e2e8f0;

border-left:4px solid #facc15;
}

/* BACK */

.back-link{

margin-top:20px;

text-align:center;
}

.back-link a{

color:#facc15;

text-decoration:none;

font-weight:bold;
}

.back-link a:hover{
text-decoration:underline;
}

/* FOOTER */

.footer{

text-align:center;

margin-top:20px;

font-size:12px;

color:#94a3b8;
}

</style>

<script>

function validateForm(){

    let pass =
    document.getElementById("password").value;

    let confirm =
    document.getElementById("confirmPassword").value;

    let error =
    document.getElementById("errorMsg");

    if(pass !== confirm){

        error.innerText =
        "Passwords do not match ❌";

        return false;
    }

    error.innerText = "";

    return true;
}

</script>

</head>

<body>

<div class="register-box">

<!-- LOGO -->

<div class="logo">

<div class="logo-circle">
SiBS
</div>

</div>

<!-- BRAND -->

<div class="brand">
🚚 SIBS Grocery
</div>

<!-- SUBTITLE -->

<p class="subtitle">

Delivery Partner Registration Portal<br>

Create account to start onboarding process

</p>

<!-- PROGRESS -->

<div class="progress-container">

<div class="progress-wrapper">

<div class="step">

<div class="circle">1</div>

<div class="label">
Register
</div>

</div>

<div class="line"></div>

<div class="step inactive">

<div class="circle">2</div>

<div class="label">
KYC
</div>

</div>

<div class="line inactive-line"></div>

<div class="step inactive">

<div class="circle">3</div>

<div class="label">
Approval
</div>

</div>

<div class="line inactive-line"></div>

<div class="step inactive">

<div class="circle">4</div>

<div class="label">
Login
</div>

</div>

</div>

</div>

<!-- FORM -->

<form action="deliveryRegister"
method="post"
onsubmit="return validateForm()">

<div class="form-group">

<label>Full Name</label>

<input type="text"
name="name"
placeholder="Enter Full Name"
required>

</div>

<div class="form-group">

<label>Phone Number</label>

<input type="text"
name="phone"
placeholder="Enter Mobile Number"
required>

</div>

<div class="form-group">

<label>Password</label>

<input type="password"
id="password"
name="password"
placeholder="Create Password"
required>

</div>

<div class="form-group">

<label>Confirm Password</label>

<input type="password"
id="confirmPassword"
placeholder="Confirm Password"
required>

<div id="errorMsg"
class="error"></div>

</div>

<!-- BUTTON -->

<button type="submit">

Register & Continue ➜

</button>

</form>

<% if(success != null){ %>

<div class="success-box">

✅ Successfully Registered<br>

Please continue KYC verification process

</div>

<% } %>

<!-- INFO -->

<div class="info">

✔ Register with active mobile number<br>

✔ After registration complete KYC verification<br>

✔ Admin approval required before delivery login

</div>

<!-- BACK -->

<div class="back-link">

<a href="deliveryHome.jsp">

⬅ Back to Delivery Home

</a>

</div>

<!-- FOOTER -->

<div class="footer">

© 2026 SIBS Grocery Delivery Services

</div>

</div>

</body>
</html>