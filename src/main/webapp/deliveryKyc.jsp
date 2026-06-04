<%@ page language="java" contentType="text/html; charset=UTF-8"
pageEncoding="UTF-8"%>

<%@ page import="com.sibs.dao.*" %>
<%@ page import="com.sibs.model.*" %>

<%

String status =
request.getParameter("status");

int deliveryBoyId =
Integer.parseInt(
request.getParameter("id"));

DeliveryBoyDAO dao =
new DeliveryBoyDAO();

DeliveryBoy d =
dao.getDeliveryBoyById(
deliveryBoyId);

%>

<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>SIBS Grocery - Delivery KYC</title>

<style>

*{
margin:0;
padding:0;
box-sizing:border-box;
font-family:'Segoe UI',sans-serif;
}

/* BODY */
body{

background:
linear-gradient(rgba(0,0,0,0.75),rgba(0,0,0,0.75)),
url('images/delivery-bg.jpg');

background-size:cover;
background-position:center;
background-attachment:fixed;

padding:40px 0;
overflow-y:auto;
}

/* CONTAINER */
.container{

width:100%;

display:flex;

justify-content:center;

align-items:flex-start;
}

/* CARD */
.kyc-box{

width:720px;
max-width:95%;

background:rgba(15,23,42,0.92);

padding:40px;

border-radius:26px;

backdrop-filter:blur(15px);

box-shadow:0 12px 50px rgba(0,0,0,0.7);

border:1px solid rgba(250,204,21,0.2);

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

margin-bottom:18px;
}

.logo-circle{

width:110px;
height:110px;

margin:auto;

border-radius:50%;

background:
linear-gradient(135deg,#0f172a,#2563eb);

display:flex;

justify-content:center;
align-items:center;

border:4px solid #facc15;

box-shadow:0 0 25px rgba(250,204,21,0.5);

font-size:42px;
font-weight:bold;
color:#facc15;

letter-spacing:2px;
}

/* BRAND */
.brand{

text-align:center;

font-size:40px;

font-weight:bold;

color:#facc15;

margin-top:15px;

letter-spacing:1px;
}

/* SUBTITLE */
.subtitle{

text-align:center;

font-size:15px;

color:#cbd5e1;

margin-top:8px;

margin-bottom:35px;

line-height:1.7;
}

/* PROGRESS */

.progress-container{

display:flex;

justify-content:center;

align-items:center;

margin-bottom:40px;

flex-wrap:wrap;
}

.step{

display:flex;

flex-direction:column;

align-items:center;
}

.circle{

width:44px;
height:44px;

border-radius:50%;

background:#334155;

display:flex;

justify-content:center;
align-items:center;

font-weight:bold;

color:white;

border:2px solid #64748b;

font-size:15px;
}

.step.active .circle{

background:#16a34a;

border-color:#22c55e;
}

.label{

margin-top:8px;

font-size:12px;

color:#cbd5e1;

text-align:center;

width:95px;

line-height:1.5;
}

.line{

width:55px;
height:4px;

background:#475569;

margin:0 8px;
margin-bottom:28px;

border-radius:10px;
}

.active-line{
background:#22c55e;
}

/* SECTION */

.section{

margin-top:25px;
margin-bottom:12px;

font-size:18px;

font-weight:bold;

color:#facc15;

border-left:4px solid #facc15;

padding-left:10px;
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

input[type="file"]{

padding:12px;

height:auto;
}

/* BUTTON */

button{

width:100%;

height:55px;

border:none;

border-radius:14px;

background:
linear-gradient(135deg,#facc15,#d4af37);

color:black;

font-size:18px;

font-weight:bold;

cursor:pointer;

margin-top:28px;

transition:0.3s;

box-shadow:0 4px 18px rgba(250,204,21,0.4);
}

button:hover{

transform:translateY(-2px) scale(1.02);

background:
linear-gradient(135deg,#fde047,#b8962e);
}

/* PENDING */

.pending-box{

margin-top:25px;

padding:18px;

background:rgba(250,204,21,0.12);

border:1px solid #facc15;

border-radius:14px;

text-align:center;

font-size:14px;

line-height:1.8;

color:#fde68a;
}

/* APPROVED */

.approved-box{

margin-top:25px;

padding:18px;

background:rgba(34,197,94,0.12);

border:1px solid #22c55e;

border-radius:14px;

text-align:center;

font-size:14px;

line-height:1.8;

color:#bbf7d0;
}
/* REJECT */

.reject-box{

margin-top:25px;

padding:18px;

background:rgba(239,68,68,0.12);

border:1px solid #ef4444;

border-radius:14px;

text-align:center;

font-size:14px;

line-height:1.8;

color:#fecaca;
}
/* LOGIN BUTTON */

.login-btn{

display:inline-block;

margin-top:10px;

padding:12px 24px;

background:
linear-gradient(135deg,#22c55e,#16a34a);

color:white;

text-decoration:none;

border-radius:10px;

font-weight:bold;
}

/* INFO */

.info{

margin-top:22px;

padding:16px;

background:rgba(255,255,255,0.06);

border-radius:12px;

font-size:13px;

line-height:1.9;

color:#e2e8f0;

border-left:4px solid #facc15;
}

/* FOOTER */

.footer{

text-align:center;

margin-top:22px;

font-size:12px;

color:#94a3b8;
}

</style>
</head>

<body>

<div class="container">

<div class="kyc-box">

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

Delivery Partner KYC Verification Portal<br>

Complete verification to activate your delivery account

</p>

<!-- PROGRESS -->

<div class="progress-container">

<div class="step active">

<div class="circle">✔</div>

<div class="label">
Registered
</div>

</div>

<div class="line active-line"></div>

<div class="step active">

<div class="circle">2</div>

<div class="label">
KYC Verification
</div>

</div>

<div class="line"></div>

<div class="step">

<div class="circle">3</div>

<div class="label">
Admin Approval
</div>

</div>

<div class="line"></div>

<div class="step">

<div class="circle">4</div>

<div class="label">
Login Activated
</div>

</div>

</div>

<!-- FORM -->

<form action="saveKyc"
method="post"
enctype="multipart/form-data">

<input type="hidden"
name="deliveryBoyId"
value="<%=request.getParameter("id")%>">

<!-- PERSONAL -->

<div class="section">
Personal Verification
</div>

<div class="form-group">

<label>Aadhaar Number</label>

<input type="text"
name="aadhaar"
placeholder="Enter Aadhaar Number"
required>

</div>

<div class="form-group">

<label>Aadhaar Front Upload</label>

<input type="file"
name="aadhaarFront"
required>

</div>

<div class="form-group">

<label>Aadhaar Back Upload</label>

<input type="file"
name="aadhaarBack"
required>

</div>

<div class="form-group">

<label>PAN Number</label>

<input type="text"
name="pan"
placeholder="Enter PAN Number"
required>

</div>

<div class="form-group">

<label>PAN Card Upload</label>

<input type="file"
name="panImage"
required>

</div>

<!-- BANK -->

<div class="section">
Bank Verification
</div>

<div class="form-group">

<label>Bank Name</label>

<input type="text"
name="bankName"
placeholder="Enter Bank Name"
required>

</div>

<div class="form-group">

<label>Account Holder Name</label>

<input type="text"
name="accountHolder"
placeholder="Enter Account Holder Name"
required>

</div>

<div class="form-group">

<label>Account Number</label>

<input type="text"
name="accountNumber"
placeholder="Enter Account Number"
required>

</div>

<div class="form-group">

<label>IFSC Code</label>

<input type="text"
name="ifsc"
placeholder="Enter IFSC Code"
required>

</div>

<!-- LICENSE -->

<div class="section">
License Verification
</div>

<div class="form-group">

<label>Driving License Front</label>

<input type="file"
name="licenseFront"
required>

</div>

<div class="form-group">

<label>Driving License Back</label>

<input type="file"
name="licenseBack"
required>

</div>

<!-- PROFILE -->

<div class="section">
Profile Verification
</div>

<div class="form-group">

<label>Profile Photo Upload</label>

<input type="file"
name="photo"
required>

</div>

<!-- BUTTON -->

<button type="submit">

Complete KYC Verification ✅

</button>

</form>

<!-- STATUS -->

<% if("pending".equals(status)){ %>

<div class="pending-box">

⏳ KYC Submitted Successfully<br>

Waiting for admin approval

</div>

<% } %>

<% if("approved".equals(status)){ %>

<div class="approved-box">

✅ KYC Completed Successfully<br>

Please login to continue

<br><br>

<a href="deliveryLogin.jsp"
class="login-btn">

Login Now ➜

</a>

</div>

<% } %>

<%

if(d != null &&
"REJECTED".equals(
d.getKycStatus())){

%>

<div class="reject-box">

&#10060; KYC Rejected<br><br>

Reason:<br><br>

<%=d.getRejectReason()%>

</div>

<%

}

%>

<!-- INFO -->

<div class="info">

✔ Aadhaar & PAN must match your legal name<br>

✔ Upload clear readable document images<br>

✔ Bank account should belong to delivery partner<br>

✔ Admin approval required before login access

</div>

<!-- FOOTER -->

<div class="footer">

© 2026 SIBS Grocery Delivery Services

</div>

</div>

</div>

</body>
</html>