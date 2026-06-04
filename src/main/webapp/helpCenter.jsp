<%@ page import="com.sibs.model.Customer" %>

<%
Customer customer=(Customer)session.getAttribute("customer");

if(customer==null){
response.sendRedirect("customerLogin.jsp");
return;
}
%>

<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>Help Center</title>

<style>

*{
margin:0;
padding:0;
box-sizing:border-box;
font-family:'Segoe UI',sans-serif;
}

body{
background:#f4f6f9;
padding:40px;
}

/* HEADER */
.header{
display:flex;
justify-content:space-between;
align-items:center;
margin-bottom:30px;
}

.title{
font-size:26px;
font-weight:600;
color:#111827;
}

.back{
background:#111827;
color:white;
padding:8px 18px;
border-radius:6px;
text-decoration:none;
font-size:14px;
}

.back:hover{
background:#1f2937;
}

/* CARD */
.card{
background:white;
border-radius:10px;
box-shadow:0 4px 12px rgba(0,0,0,0.08);
max-width:750px;
margin:auto;
padding:25px;
}

/* SECTION */
.section{
display:flex;
gap:15px;
padding:15px;
border-bottom:1px solid #e5e7eb;
transition:0.2s;
}

.section:last-child{
border-bottom:none;
}

.section:hover{
background:#f9fafb;
}

/* ICON */
.icon{
font-size:20px;
}

/* TEXT */
.section h3{
font-size:16px;
color:#111827;
margin-bottom:4px;
}

.section p{
font-size:14px;
color:#6b7280;
}

/* CONTACT */
.contact{
background:#f1f5f9;
border-radius:8px;
margin-top:10px;
}

.contact:hover{
background:#e2e8f0;
}

</style>

</head>

<body>

<div class="header">
<div class="title">&#10067; Help Center</div>
<a href="customerDashboard.jsp" class="back">&#8592; Back</a>
</div>

<div class="card">

<!-- ORDER -->
<div class="section">
<div class="icon">&#128230;</div>
<div>
<h3>Order Issues</h3>
<p>If your order is delayed or not delivered, contact support immediately.</p>
</div>
</div>

<!-- PAYMENT -->
<div class="section">
<div class="icon">&#128179;</div>
<div>
<h3>Payment Problems</h3>
<p>If amount is deducted, refund will be processed within 5-7 working days.</p>
</div>
</div>

<!-- ADDRESS -->
<div class="section">
<div class="icon">&#127968;</div>
<div>
<h3>Address Issues</h3>
<p>You can update or manage your address from Saved Addresses section.</p>
</div>
</div>

<!-- CONTACT -->
<div class="section contact">
<div class="icon">&#128222;</div>
<div>
<h3>Contact Support</h3>
<p>Email: support@sibs.com</p>
<p>Phone: +91 9390212572</p>
</div>
</div>

</div>

</body>
</html>