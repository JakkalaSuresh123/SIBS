<%@ page import="java.util.*, com.sibs.model.Bill" %>

<%
List<Bill> list = (List<Bill>) request.getAttribute("list");
int count = (list != null) ? list.size() : 0;
%>

<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>Refunded Orders</title>

<style>
/* ===== BODY ===== */
body{
    margin:0;
    font-family:'Segoe UI',sans-serif;
    background:linear-gradient(135deg,#e0e7ff,#fef9c3,#dcfce7);
    color:#1e293b;
}

/* ===== HEADER ===== */
.header{
    height:70px;
    display:flex;
    align-items:center;
    justify-content:space-between;
    padding:0 40px;
    background:rgba(255,255,255,0.6);
    backdrop-filter:blur(12px);
    border-bottom:1px solid rgba(0,0,0,0.05);
}

.header h1{
    font-size:18px;
    color:#4f46e5;
}

.header a{
    color:#4f46e5;
    text-decoration:none;
    font-weight:500;
}

/* ===== CONTAINER ===== */
.container{
    max-width:1100px;
    margin:30px auto;
    padding:20px;
}

/* ===== TITLE ===== */
.title{
    font-size:20px;
    margin-bottom:20px;
    color:#334155;
}

/* ===== SUMMARY ===== */
.summary{
    display:flex;
    gap:20px;
    margin-bottom:25px;
}

/* ===== CARD ===== */
.card{
    flex:1;
    padding:20px;
    border-radius:16px;
    background:rgba(255,255,255,0.5);
    backdrop-filter:blur(15px);
    border:1px solid rgba(255,255,255,0.4);
    box-shadow:0 10px 30px rgba(0,0,0,0.1);
    text-align:center;
    transition:0.3s;
}

.card:hover{
    transform:translateY(-5px);
    box-shadow:0 15px 40px rgba(0,0,0,0.15);
}

.card h3{
    margin:0;
    font-size:13px;
    color:#64748b;
}

.card h2{
    margin-top:6px;
    color:#4f46e5;
}

/* ===== TABLE CARD ===== */
.table-card{
    background:rgba(255,255,255,0.5);
    backdrop-filter:blur(15px);
    border-radius:16px;
    padding:20px;
    border:1px solid rgba(255,255,255,0.4);
    box-shadow:0 10px 30px rgba(0,0,0,0.1);
}

/* ===== TABLE ===== */
table{
    width:100%;
    border-collapse:collapse;
}

th{
    text-align:left;
    padding:12px;
    font-size:13px;
    color:#475569;
    border-bottom:1px solid rgba(0,0,0,0.1);
}

td{
    padding:12px;
    border-bottom:1px solid rgba(0,0,0,0.05);
}

tr:hover{
    background:rgba(79,70,229,0.08);
}

/* ===== BADGE ===== */
.badge{
    background:linear-gradient(45deg,#22c55e,#4ade80);
    color:white;
    padding:4px 10px;
    border-radius:8px;
    font-size:12px;
    font-weight:600;
}

/* ===== AMOUNT ===== */
.amount{
    color:#16a34a;
    font-weight:600;
}

/* ===== EMPTY ===== */
.empty{
    text-align:center;
    padding:20px;
    color:#64748b;
}

/* ===== BACK BUTTON ===== */
.back{
    display:inline-block;
    margin-top:15px;
    color:#4f46e5;
    text-decoration:none;
    font-weight:500;
}
</style>

</head>

<body>

<!-- HEADER -->
<div class="header">
    <h1>&#128176; SIBS - Refunded Orders</h1>
    <a href="staffDashboard.jsp">Dashboard</a>
</div>

<div class="container">

<div class="title">Refund Overview</div>

<!-- SUMMARY -->
<div class="summary">

<div class="card">
<h3>Total Refunded Orders</h3>
<h2><%=count%></h2>
</div>

</div>

<!-- TABLE -->
<div class="table-card">

<table>

<tr>
<th>Order ID</th>
<th>Amount</th>
<th>Date</th>
<th>Status</th>
</tr>

<% if(list != null && !list.isEmpty()){ %>

<% for(Bill b : list){ %>
<tr>
<td>#<%=b.getBillId()%></td>
<td class="amount">&#8377; <%=b.getTotalAmount()%></td>
<td><%=b.getBillDate()%></td>
<td><span class="badge">Refunded</span></td>
</tr>
<% } %>

<% } else { %>

<tr>
<td colspan="4" class="empty">No Refunded Orders Found</td>
</tr>

<% } %>

</table>

</div>

<a href="staffDashboard.jsp" class="back">&#8592; Back </a>

</div>

</body>
</html>