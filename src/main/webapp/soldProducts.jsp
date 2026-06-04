<%@ page import="java.util.*, com.sibs.model.BillItem" %>
<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>

<%
List<BillItem> list = (List<BillItem>) request.getAttribute("list");
%>

<!DOCTYPE html>
<html>
<head>
<title>Sold Products</title>

<style>

body{
    margin:0;
    font-family:Segoe UI;
    background:linear-gradient(135deg,#000000,#020617,#0a0f1f);
    color:white;
    display:flex;
    justify-content:center;
    align-items:center;
    min-height:100vh;
}

/* CARD CONTAINER */
.container{
    width:80%;
    max-width:900px;
    background:rgba(255,255,255,0.05);
    border-radius:16px;
    padding:25px;
    box-shadow:0 10px 30px rgba(0,0,0,0.6);
    border:1px solid rgba(255,215,0,0.2);
}

/* TITLE */
h2{
    text-align:center;
    color:#ffd700;
    margin-bottom:20px;
}

/* TABLE */
table{
    width:100%;
    border-collapse:collapse;
    overflow:hidden;
    border-radius:10px;
}

/* HEADER */
th{
    background:linear-gradient(45deg,#ffd700,#b89600);
    color:black;
    padding:12px;
    text-align:center;
    font-weight:bold;
}

/* ROWS */
td{
    padding:12px;
    text-align:center;
    border-bottom:1px solid rgba(255,255,255,0.1);
}

/* HOVER EFFECT */
tr:hover{
    background:rgba(255,215,0,0.08);
}

/* ZEBRA STRIPES */
tr:nth-child(even){
    background:rgba(255,255,255,0.03);
}

/* PRICE COLOR */
.price{
    color:#22c55e;
    font-weight:bold;
}

</style>

</head>

<body>

<div class="container">

<h2>📦 Sold Products</h2>

<table>

<tr>
<th>Product ID</th>
<th>Quantity Sold</th>
<th>Price</th>
</tr>

<% if(list != null && !list.isEmpty()){ %>

<% for(BillItem b : list){ %>
<tr>
<td><%=b.getProductId()%></td>
<td><%=b.getQuantity()%></td>
<td class="price">₹ <%=b.getPrice()%></td>
</tr>
<% } %>

<% } else { %>

<tr>
<td colspan="3">No Data Available</td>
</tr>

<% } %>

</table>

</div>

</body>
</html>