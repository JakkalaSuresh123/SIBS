<%@ page import="java.util.*" %>
<%@ page import="com.sibs.dao.BillDAO" %>
<%@ page import="com.sibs.model.Bill" %>
<%@ page import="com.sibs.model.User" %>

<%
HttpSession sess = request.getSession(false);

if(sess == null || sess.getAttribute("user") == null){
    response.sendRedirect("login.jsp");
    return;
}

User user = (User) sess.getAttribute("user");

BillDAO dao = new BillDAO();
List<Bill> list = dao.getAllBills();
%>

<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>Admin - View Bills</title>

<style>
*{margin:0;padding:0;box-sizing:border-box;font-family:Segoe UI;}

body{
background:linear-gradient(135deg,#1e293b,#0f172a);
padding:30px;
color:white;
}

.container{
background:rgba(255,255,255,0.05);
padding:25px;
border-radius:12px;
max-width:950px;
margin:auto;
box-shadow:0 8px 25px rgba(0,0,0,0.4);
}

.header{
display:flex;
justify-content:space-between;
align-items:center;
margin-bottom:20px;
}

.title{
font-size:22px;
font-weight:600;
}

.back{
background:#3b82f6;
color:white;
padding:8px 16px;
border-radius:6px;
text-decoration:none;
}

.back:hover{
background:#2563eb;
}

table{
width:100%;
border-collapse:collapse;
margin-top:10px;
}

th{
background:#111827;
padding:12px;
}

td{
padding:12px;
border-bottom:1px solid rgba(255,255,255,0.1);
text-align:center;
}

tr:hover{
background:rgba(255,255,255,0.05);
}

/* 🔥 CLICKABLE BILL ID */
.bill-link{
color:#60a5fa;
text-decoration:none;
font-weight:bold;
}

.bill-link:hover{
text-decoration:underline;
color:#93c5fd;
}

.empty{
text-align:center;
padding:20px;
color:#cbd5f5;
}
</style>

</head>

<body>

<div class="container">

<div class="header">
<div class="title">&#128196; All Bills</div>
<a href="dashboard" class="back">&#8592; Back</a>
</div>

<table>

<tr>
<th>Bill ID</th>
<th>Customer ID</th>
<th>Total Amount</th>
<th>Payment</th>
<th>Status</th>
</tr>

<%
if(list == null || list.isEmpty()){
%>

<tr>
<td colspan="5" class="empty">No Bills Found</td>
</tr>

<%
}else{

for(Bill b:list){
%>

<tr>

<!-- 🔥 CLICK HERE -->
<td>
<a href="viewBill.jsp?billId=<%=b.getBillId()%>" class="bill-link">
<%=b.getBillId()%>
</a>
</td>

<td><%=b.getCustomerId()%></td>
<td>&#8377; <%=String.format("%.2f", b.getTotalAmount())%></td>
<td><%=b.getPaymentMethod()%></td>
<td><%=b.getStatus()%></td>

</tr>

<%
}
}
%>

</table>

</div>

</body>
</html>