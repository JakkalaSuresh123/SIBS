<%@ page import="java.util.*" %>
<%@ page import="com.sibs.dao.BillDAO" %>
<%@ page import="com.sibs.model.Bill" %>

<%
BillDAO dao = new BillDAO();
List<Bill> list = dao.getCancelRequests();
if(list == null){
    list = new ArrayList<>();
}
%>

<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>Cancel Requests</title>

<style>
*{
margin:0;
padding:0;
box-sizing:border-box;
font-family:'Segoe UI Emoji','Segoe UI',sans-serif;
}

body{
background:#f8fafc;
padding:40px;
color:#1e293b;
}

.container{
max-width:900px;
margin:auto;
}

.title{
font-size:26px;
font-weight:600;
margin-bottom:25px;
color:#334155;
}

.card{
background:white;
border-radius:12px;
padding:18px;
margin-bottom:18px;
box-shadow:0 4px 12px rgba(0,0,0,0.08);
transition:0.2s;
border-left:6px solid #f59e0b;
}

.card:hover{
transform:translateY(-4px);
}

.order-id{
font-size:17px;
font-weight:600;
margin-bottom:6px;
}

.amount{
color:#16a34a;
font-weight:bold;
margin-bottom:6px;
}

.status{
color:#f59e0b;
font-size:13px;
margin-bottom:10px;
}

.actions{
margin-top:10px;
}

.btn{
padding:7px 14px;
border:none;
border-radius:6px;
cursor:pointer;
font-size:13px;
margin-right:10px;
transition:0.2s;
}

.approve{
background:#22c55e;
color:white;
}

.reject{
background:#ef4444;
color:white;
}

.btn:hover{
opacity:0.9;
transform:scale(1.05);
}

.empty{
text-align:center;
margin-top:50px;
color:#64748b;
font-size:16px;
}
</style>

</head>

<body>

<div class="container">

<div class="title">&#10060; Cancel Requests</div>

<% if(!list.isEmpty()){ %>

<% for(Bill b : list){ %>

<div class="card">

<div class="order-id">
&#128230; Order #<%=b.getBillId()%>
</div>

<div class="amount">
&#128176; &#8377; <%=String.format("%.2f", b.getTotalAmount())%>
</div>
Reason: <%=b.getCancelReason()%><br><br>

<div class="status">
&#9203; Waiting for approval
</div>

<div class="actions">

<form action="approveCancel" method="post" style="display:inline;">
<input type="hidden" name="billId" value="<%=b.getBillId()%>">
<button class="btn approve">&#10004; Approve</button>
</form>

<form action="rejectCancel" method="post" style="display:inline;">
<input type="hidden" name="billId" value="<%=b.getBillId()%>">
<button class="btn reject">&#10060; Reject</button>
</form>

</div>

</div>

<% } %>

<% } else { %>

<div class="empty">
&#128683; No cancel requests found
</div>

<% } %>

</div>

</body>
</html>