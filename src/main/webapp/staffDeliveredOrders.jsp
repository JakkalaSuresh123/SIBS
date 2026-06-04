<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.util.*, com.sibs.dao.BillDAO, com.sibs.model.Bill" %>

<%
BillDAO dao = new BillDAO();
List<Bill> list = dao.getDeliveredOrders();
%>

<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>Delivered Orders</title>

<style>

/* ===== BODY ===== */
body{
background:#0b1120;
color:white;
font-family:Arial;
padding:40px;
}

/* ===== TITLE ===== */
h2{
color:#ffd700;
margin-bottom:25px;
}

/* ===== BACK ===== */
.back{
color:#ffd700;
text-decoration:none;
display:inline-block;
margin-bottom:20px;
font-weight:bold;
}

/* ===== TABLE ===== */
table{
width:100%;
border-collapse:collapse;
background:#111827;
border-radius:10px;
overflow:hidden;
}

/* HEADER */
th{
background:#1f2937;
color:#ffd700;
padding:15px;
text-align:center;
font-size:15px;
}

/* ROWS */
td{
padding:15px;
text-align:center;
border-bottom:1px solid #374151;
}

/* AMOUNT ALIGN */
.amount{
text-align:right;
padding-right:20px;
}

/* HOVER */
tr:hover{
background:#1e293b;
}

/* STATUS */
.status{
color:#22c55e;
font-weight:bold;
}

</style>

</head>

<body>

<a href="staffDashboard.jsp" class="back">← Back</a>

<h2>📦 Delivered Orders</h2>

<table>

<tr>
<th>Order ID</th>
<th>Customer</th>
<th style="text-align:right; padding-right:30px;">Total</th>
<th>Date</th>
<th>Status</th>
</tr>

<%
for(Bill b : list){
%>

<tr>
<td><%= b.getBillId() %></td>
<td><%= b.getCustomerId() %></td>

<td class="amount">
₹ <%= String.format("%.2f", b.getTotalAmount()) %>
</td>

<td><%= b.getBillDate() %></td>

<td class="status">✔ DELIVERED</td>

</tr>

<%
}
%>

</table>

</body>
</html>