<%@ page import="java.util.*, com.sibs.model.Bill" %>

<%
List<Bill> list = (List<Bill>) request.getAttribute("list");
double revenue = (Double) request.getAttribute("revenue");
%>

<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>Total Revenue</title>

<style>

body{
    font-family:Segoe UI;
    background:#0f172a;
    color:white;
    padding:30px;
}

.container{
    max-width:900px;
    margin:auto;
    background:#1e293b;
    padding:20px;
    border-radius:12px;
}

h2{
    text-align:center;
    margin-bottom:15px;
}

.total{
    text-align:center;
    font-size:20px;
    color:#22c55e;
    margin-bottom:20px;
    font-weight:bold;
}

table{
    width:100%;
    border-collapse:collapse;
}

th, td{
    padding:10px;
    border-bottom:1px solid #444;
    text-align:center;
}

th{
    color:#facc15;
}

tr:hover{
    background:#334155;
}

</style>

</head>

<body>

<div class="container">

<h2>Total Revenue (Delivered Orders)</h2>

<div class="total">
&#8377; <%=String.format("%.2f", revenue)%>
</div>

<table>

<tr>
<th>Bill ID</th>
<th>Amount</th>
<th>Date</th>
</tr>

<% for(Bill b : list){ %>
<tr>
<td>#<%=b.getBillId()%></td>
<td>&#8377; <%=b.getTotalAmount()%></td>
<td><%=b.getBillDate()%></td>
</tr>
<% } %>

</table>

</div>

</body>
</html>