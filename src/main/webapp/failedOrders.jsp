<%@ page import="java.util.*, com.sibs.model.Bill" %>

<%
List<Bill> list = (List<Bill>) request.getAttribute("list");
%>

<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>Failed Orders</title>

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
    margin-bottom:20px;
    color:#ef4444;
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

<h2>Failed Orders</h2>

<table>

<tr>
<th>Bill ID</th>
<th>Amount</th>
<th>Date</th>
</tr>

<% if(list != null && !list.isEmpty()){ %>

<% for(Bill b : list){ %>
<tr>
<td>#<%=b.getBillId()%></td>
<td>&#8377; <%=b.getTotalAmount()%></td>
<td><%=b.getBillDate()%></td>
</tr>
<% } %>

<% } else { %>

<tr>
<td colspan="3">No Failed Orders</td>
</tr>

<% } %>

</table>

</div>

</body>
</html>