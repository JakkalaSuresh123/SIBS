<%@ page import="java.util.*" %>
<%@ page import="com.sibs.dao.BillDAO" %>
<%@ page import="com.sibs.model.*" %>
<%@ page import="java.text.SimpleDateFormat" %>

<%
Customer customer=(Customer)session.getAttribute("customer");

if(customer==null){
response.sendRedirect("customerLogin.jsp");
return;
}

BillDAO dao=new BillDAO();
List<Bill> list=dao.getBillsByCustomer(customer.getId());

SimpleDateFormat sdf=new SimpleDateFormat("dd MMM yyyy, hh:mm a");
%>

<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>Bill History</title>

<style>
*{
margin:0;
padding:0;
box-sizing:border-box;
font-family:'Poppins',sans-serif;
}

body{
min-height:100vh;
padding:40px;

/* 🔥 MODERN SOFT GRADIENT */
background: linear-gradient(135deg,#dbeafe,#e0e7ff,#f5f3ff);
}

/* CONTAINER */
.container{
max-width:800px;
margin:auto;
}

/* HEADER */
.header{
display:flex;
justify-content:space-between;
align-items:center;
margin-bottom:30px;
}

.title{
font-size:30px;
font-weight:700;
color:#1e293b;
}

.back{
text-decoration:none;
font-size:14px;
color:#4f46e5;
font-weight:500;
}

.back:hover{
text-decoration:underline;
}

/* CARD */
.card{
background: rgba(255,255,255,0.7);
backdrop-filter: blur(10px);
border-radius:16px;
padding:20px;
margin-bottom:18px;
box-shadow:0 8px 25px rgba(0,0,0,0.08);
transition:0.3s;
}

.card:hover{
transform:translateY(-5px);
box-shadow:0 15px 35px rgba(0,0,0,0.12);
}

/* TOP */
.top{
display:flex;
justify-content:space-between;
align-items:center;
margin-bottom:10px;
}

/* BILL ID */
.bill{
font-weight:600;
font-size:16px;
color:#111827;
}

/* STATUS */
.status{
font-size:12px;
padding:5px 12px;
border-radius:20px;
font-weight:600;
}

.placed{
background:#dcfce7;
color:#166534;
}

.cancelled{
background:#fee2e2;
color:#991b1b;
}

/* DETAILS */
.details{
font-size:13px;
color:#6b7280;
margin-bottom:8px;
}

/* AMOUNT */
.amount{
font-size:18px;
font-weight:700;
color:#16a34a;
margin-bottom:12px;
}

/* BUTTON */
.view{
display:inline-block;
font-size:13px;
text-decoration:none;
background:#4f46e5;
color:white;
padding:8px 14px;
border-radius:6px;
transition:0.3s;
}

.view:hover{
background:#4338ca;
}

/* EMPTY */
.empty{
text-align:center;
padding:60px;
color:#64748b;
font-size:16px;
}
</style>
</head>

<body>

<div class="container">

<div class="header">
<div class="title">Bill History</div>
<a href="customerAccount.jsp" class="back">&#8592; Back</a>
</div>

<%
if(list!=null && !list.isEmpty()){
for(Bill b:list){

String status=b.getStatus()!=null?b.getStatus():"PLACED";
%>

<div class="card">

<div class="top">
<div class="bill">Bill #<%=b.getBillId()%></div>

<div class="status <%=status.toLowerCase()%>">
<%=status%>
</div>
</div>

<div class="details">
<%=sdf.format(b.getBillDate())%>
</div>

<div class="amount">
&#8377; <%=String.format("%.2f",b.getTotalAmount())%>
</div>

<a href="viewBill.jsp?billId=<%=b.getBillId()%>" class="view">
View Bill
</a>

</div>

<%
}
}else{
%>

<div class="empty">No Bills Found</div>

<%
}
%>

</div>

</body>
</html>