<%@ page import="java.util.*" %>
<%@ page import="java.sql.Connection" %>
<%@ page import="java.sql.PreparedStatement" %>
<%@ page import="com.sibs.util.DBConnection" %>

<%@ page import="com.sibs.dao.*" %>
<%@ page import="com.sibs.model.*" %>

<%

try{

Connection resetCon =
DBConnection.getConnection();

PreparedStatement resetPs =
resetCon.prepareStatement(

"UPDATE delivery_boys " +

"SET is_seen=1 " +

"WHERE kyc_status='PENDING'"

);

resetPs.executeUpdate();

}catch(Exception e){

e.printStackTrace();
}
%>

<%

DeliveryBoyDAO dao =
new DeliveryBoyDAO();

List<DeliveryBoy> list =
dao.getPendingKyc();

%>

<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>SIBS - Delivery KYC Requests</title>

<style>

*{
margin:0;
padding:0;
box-sizing:border-box;
font-family:'Segoe UI',sans-serif;
}

/* BODY */

body{

background:
linear-gradient(135deg,#0f172a,#1e293b);

padding:30px;

color:white;
}

/* HEADER */

.header{

margin-bottom:25px;
}

.title{

font-size:34px;

font-weight:bold;

color:#facc15;
}

.subtitle{

margin-top:8px;

font-size:14px;

color:#cbd5e1;
}

/* CARD */

.card{

background:rgba(15,23,42,0.95);

padding:25px;

border-radius:22px;

box-shadow:0 10px 35px rgba(0,0,0,0.5);

overflow-x:auto;
}

/* TABLE */

table{

width:100%;

border-collapse:collapse;

min-width:1800px;
}

th{

background:#111827;

color:#facc15;

padding:15px;

font-size:13px;

text-transform:uppercase;

border-bottom:2px solid #334155;
}

td{

padding:16px;

text-align:center;

border-bottom:1px solid #334155;

font-size:14px;

color:#e2e8f0;
}

tr:hover{

background:rgba(255,255,255,0.03);
}

/* USER */

.user-box{

display:flex;

flex-direction:column;

gap:4px;
}

.user-name{

font-weight:bold;

font-size:15px;

color:white;
}

.user-phone{

font-size:13px;

color:#94a3b8;
}

/* IMAGE */

.doc-img{

width:120px;
height:80px;

object-fit:cover;

border-radius:10px;

border:2px solid #334155;

transition:0.3s;

cursor:pointer;
}

.doc-img:hover{

transform:scale(1.08);

border-color:#facc15;
}

/* STATUS */

.status{

display:inline-block;

padding:8px 14px;

background:rgba(250,204,21,0.12);

border:1px solid #facc15;

border-radius:30px;

font-size:12px;

font-weight:bold;

color:#fde68a;
}

/* APPROVE BUTTON */

.btn{

display:inline-block;

padding:10px 18px;

background:
linear-gradient(135deg,#22c55e,#16a34a);

color:white;

text-decoration:none;

border-radius:10px;

font-weight:bold;

transition:0.3s;
}

.btn:hover{

transform:translateY(-2px);

box-shadow:0 6px 15px rgba(34,197,94,0.4);
}

/* REJECT BUTTON */

.reject-btn{

padding:10px 18px;

border:none;

border-radius:10px;

cursor:pointer;

font-weight:bold;

color:white;

background:
linear-gradient(135deg,#ef4444,#b91c1c);

transition:0.3s;
}

.reject-btn:hover{

transform:translateY(-2px);
}

/* EMPTY */

.empty{

padding:50px;

text-align:center;

font-size:18px;

color:#cbd5e1;
}

/* MODAL */

.modal{

display:none;

position:fixed;

top:0;
left:0;

width:100%;
height:100%;

background:rgba(0,0,0,0.7);

justify-content:center;

align-items:center;

z-index:999;
}

.modal-box{

width:420px;

background:#0f172a;

padding:25px;

border-radius:18px;

box-shadow:0 10px 35px rgba(0,0,0,0.5);
}

.modal-box h3{

margin-bottom:15px;

color:#facc15;
}

.modal-box textarea{

width:100%;

height:120px;

padding:14px;

border:none;

border-radius:12px;

resize:none;

background:#1e293b;

color:white;
}

.modal-box textarea:focus{

outline:none;

box-shadow:0 0 8px #ef4444;
}

/* SUBMIT BUTTON */

.submit-btn{

margin-top:15px;

padding:12px 20px;

border:none;

border-radius:10px;

cursor:pointer;

font-weight:bold;

background:#dc2626;

color:white;

width:100%;
}

</style>

</head>

<body>

<!-- HEADER -->

<div class="header">

<div class="title">
&#128666; SIBS Delivery KYC Requests
</div>

<div class="subtitle">

Delivery partner KYC verification management portal

</div>

</div>

<!-- CARD -->

<div class="card">

<%

if(list == null || list.isEmpty()){

%>

<div class="empty">

&#9989; No Pending KYC Requests

</div>

<%

}else{

%>

<table>

<tr>

<th>Delivery Boy</th>

<th>Aadhaar</th>

<th>PAN</th>

<th>Aadhaar Front</th>

<th>Aadhaar Back</th>

<th>PAN Card</th>

<th>License Front</th>

<th>License Back</th>

<th>Profile Photo</th>

<th>Status</th>

<th>Action</th>

</tr>

<%

for(DeliveryBoy d:list){

%>

<tr>

<!-- USER -->

<td>

<div class="user-box">

<div class="user-name">
<%=d.getName()%>
</div>

<div class="user-phone">
&#128222; <%=d.getPhone()%>
</div>

</div>

</td>

<!-- AADHAAR -->

<td>

<%=d.getAadhaar()%>

</td>

<!-- PAN -->

<td>

<%=d.getPanNumber()%>

</td>

<!-- AADHAAR FRONT -->

<td>

<a href="kyc/<%=d.getAadhaarFront()%>"
target="_blank">

<img src="kyc/<%=d.getAadhaarFront()%>"
class="doc-img">

</a>

</td>

<!-- AADHAAR BACK -->

<td>

<a href="kyc/<%=d.getAadhaarBack()%>"
target="_blank">

<img src="kyc/<%=d.getAadhaarBack()%>"
class="doc-img">

</a>

</td>

<!-- PAN IMAGE -->

<td>

<a href="kyc/<%=d.getPanImage()%>"
target="_blank">

<img src="kyc/<%=d.getPanImage()%>"
class="doc-img">

</a>

</td>

<!-- LICENSE FRONT -->

<td>

<a href="kyc/<%=d.getLicenseFront()%>"
target="_blank">

<img src="kyc/<%=d.getLicenseFront()%>"
class="doc-img">

</a>

</td>

<!-- LICENSE BACK -->

<td>

<a href="kyc/<%=d.getLicenseBack()%>"
target="_blank">

<img src="kyc/<%=d.getLicenseBack()%>"
class="doc-img">

</a>

</td>

<!-- PROFILE -->

<td>

<a href="kyc/<%=d.getProfileImage()%>"
target="_blank">

<img src="kyc/<%=d.getProfileImage()%>"
class="doc-img">

</a>

</td>

<!-- STATUS -->

<td>

<div class="status">

&#9203; Pending

</div>

</td>

<!-- ACTION -->

<td>

<div style="display:flex;
gap:10px;
justify-content:center;">

<!-- APPROVE -->

<a class="btn"
href="approveKyc?id=<%=d.getId()%>">

Approve &#9989;

</a>

<!-- REJECT -->

<button class="reject-btn"

onclick="openRejectBox(
'<%=d.getId()%>'
)">

Reject &#10060;

</button>

</div>

</td>

</tr>

<%

}

%>

</table>

<%

}

%>

</div>

<!-- REJECT MODAL -->

<div class="modal"
id="rejectModal">

<div class="modal-box">

<h3>
Reject KYC Request
</h3>

<form action="rejectKyc"
method="post">

<input type="hidden"
name="id"
id="rejectId">

<textarea
name="reason"
placeholder="Enter reject reason..."
required></textarea>

<button type="submit"
class="submit-btn">

Submit Reject

</button>

</form>

</div>

</div>

<script>

function openRejectBox(id){

document.getElementById(
"rejectModal"
).style.display="flex";

document.getElementById(
"rejectId"
).value=id;
}

/* CLOSE MODAL */

window.onclick=function(e){

let modal=
document.getElementById(
"rejectModal"
);

if(e.target==modal){

modal.style.display="none";

}

}

</script>

</body>
</html>