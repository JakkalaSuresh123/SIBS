<%@ page import="java.sql.*" %>
<%@ page import="com.sibs.util.DBConnection" %>

<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>Delivery Withdrawals</title>

<style>

body{
background:#0f172a;
font-family:Arial;
padding:25px;
color:white;
}

h2{
margin-bottom:20px;
color:#facc15;
}

.table-box{
background:#111827;
border-radius:14px;
overflow:hidden;
box-shadow:0 10px 25px rgba(0,0,0,0.35);
}

table{
width:100%;
border-collapse:collapse;
}

th{
background:#1e293b;
padding:15px;
font-size:14px;
text-transform:uppercase;
color:#94a3b8;
}

td{
padding:15px;
border-top:1px solid rgba(255,255,255,0.06);
text-align:center;
}

tr:hover{
background:rgba(255,255,255,0.03);
}

img{
width:55px;
height:55px;
border-radius:50%;
object-fit:cover;
border:2px solid #334155;
}

.amount{
color:#22c55e;
font-weight:bold;
font-size:16px;
}

.status{
background:#16a34a;
padding:6px 12px;
border-radius:30px;
font-size:12px;
font-weight:bold;
display:inline-block;
}

.back-btn{
display:inline-block;
margin-bottom:18px;
background:#2563eb;
padding:10px 18px;
border-radius:10px;
color:white;
text-decoration:none;
font-weight:bold;
}

.back-btn:hover{
background:#1d4ed8;
}

</style>

</head>

<body>

<a href="dashboard" class="back-btn">
&#8592; Back
</a>

<h2>
&#128176; Delivery Withdrawals
</h2>

<div class="table-box">

<table>

<tr>

<th>Photo</th>

<th>Name</th>

<th>Phone</th>

<th>Amount</th>

<th>Status</th>

<th>Date</th>

</tr>

<%

Connection con =
DBConnection.getConnection();

PreparedStatement ps =
con.prepareStatement(

"SELECT w.*, d.name, d.phone, d.profile_image " +

"FROM delivery_withdrawals w " +

"JOIN delivery_boys d " +

"ON w.delivery_boy_id=d.id " +

"ORDER BY w.id DESC"

);

ResultSet rs =
ps.executeQuery();

while(rs.next()){

%>

<tr>

<td>

<img
src="images/<%=rs.getString("profile_image")%>">

</td>

<td>
<%=rs.getString("name")%>
</td>

<td>
<%=rs.getString("phone")%>
</td>

<td class="amount">

&#8377;<%=rs.getDouble("amount")%>

</td>

<td>

<span class="status">

SUCCESS

</span>

</td>

<td>

<%=rs.getTimestamp("request_date")%>

</td>

</tr>

<%
}
%>

</table>

</div>

</body>
</html>