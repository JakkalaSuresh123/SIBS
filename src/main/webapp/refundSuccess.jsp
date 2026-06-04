<%@ page import="com.sibs.dao.*,com.sibs.model.*" %>

<%
int billId = Integer.parseInt(request.getParameter("billId"));
BillDAO dao = new BillDAO();
Bill b = dao.getBillById(billId);
%>

<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>SIBS - Refund Successful</title>

<style>
body{
margin:0;
font-family:'Segoe UI',sans-serif;
background:linear-gradient(135deg,#ecfdf5,#f0f9ff);
display:flex;
justify-content:center;
align-items:center;
height:100vh;
}

/* Card */
.card{
width:380px;
background:white;
border-radius:20px;
padding:30px 25px;
text-align:center;
box-shadow:0 15px 40px rgba(0,0,0,0.12);
animation:fadeIn 0.6s ease;
}

/* Logo / Company */
.logo{
font-size:22px;
font-weight:700;
color:#16a34a;
margin-bottom:10px;
}

/* Success icon */
.icon{
font-size:55px;
color:#22c55e;
margin-bottom:10px;
}

/* Title */
h2{
margin:10px 0;
color:#065f46;
}

/* Text */
p{
color:#374151;
font-size:14px;
margin:5px 0;
}

/* Amount */
.amount{
font-size:20px;
font-weight:bold;
color:#16a34a;
margin-top:10px;
}

/* Button */
.btn{
margin-top:20px;
display:inline-block;
padding:10px 20px;
background:linear-gradient(90deg,#16a34a,#22c55e);
color:white;
border:none;
border-radius:10px;
text-decoration:none;
font-size:14px;
cursor:pointer;
transition:0.3s;
}

.btn:hover{
transform:scale(1.05);
box-shadow:0 5px 15px rgba(34,197,94,0.4);
}

/* animation */
@keyframes fadeIn{
from{opacity:0; transform:translateY(20px);}
to{opacity:1; transform:translateY(0);}
}
</style>
</head>

<body>

<div class="card">

<div class="logo">SIBS</div>

<div class="icon">&#10004;</div>

<h2>Refund Successful</h2>

<p>Order #<%=b.getBillId()%></p>

<div class="amount">
&#8377; <%=String.format("%.2f",
    b.getRefundAmount() > 0 ? b.getRefundAmount() : b.getTotalAmount()
)%>
</div>

<p>Your amount has been refunded successfully &#128176;</p>

<a href="staffTotalBills.jsp" class="btn">Back to Orders</a>

</div>

</body>
</html>