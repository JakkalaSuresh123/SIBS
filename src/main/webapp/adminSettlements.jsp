<%@ page import="java.util.*" %>
<%@ page import="com.sibs.dao.SettlementDAO" %>
<%@ page import="com.sibs.dao.DeliveryBoyDAO" %>
<%@ page import="com.sibs.model.*" %>

<%
SettlementDAO sdao = new SettlementDAO();
DeliveryBoyDAO ddao = new DeliveryBoyDAO();

List<Settlement> list = sdao.getAllSettlements();
%>

<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>Admin Settlements</title>

<style>
body {
    font-family: Arial;
    background: #0f172a;
    color: white;
    padding: 20px;
}

h2 {
    margin-bottom: 20px;
}

table {
    width: 100%;
    border-collapse: collapse;
    background: #1e293b;
}

th {
    background: #4f46e5;
    padding: 12px;
}

td {
    padding: 12px;
    text-align: center;
}

tr:nth-child(even) {
    background: #111827;
}

.back {
    margin-bottom: 15px;
}

.back a {
    color: white;
    background: #3b82f6;
    padding: 8px 12px;
    border-radius: 6px;
    text-decoration: none;
}
</style>

</head>

<body>

<div class="back">
<a href="dashboard">&#8592; Back to Dashboard</a>
</div>

<h2>&#128176; Delivery Boy Settlements</h2>

<table>

<tr>
<th>ID</th>
<th>Delivery Boy</th>
<th>Amount</th>
<th>Date</th>
<th>Transaction ID</th>
</tr>

<%
if(list != null && !list.isEmpty()){

for(Settlement s : list){

DeliveryBoy boy = ddao.getDeliveryBoyById(s.getDeliveryBoyId());
%>

<tr>
<td><%=s.getId()%></td>
<td>
<%=boy != null
? boy.getName()
: "Delivery Boy Deleted"%>
</td>
<td>&#8377; <%=s.getAmount()%></td>
<td><%=s.getDate()%></td>
<td>

<%= s.getTxnId() != null

? s.getTxnId()

: s.getPaymentId() %>

</td>
</tr>

<%
}
}else{
%>

<tr>
<td colspan="5">No settlements found</td>
</tr>

<%
}
%>

</table>

</body>
</html>