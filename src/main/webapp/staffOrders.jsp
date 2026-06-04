<%@ page contentType="text/html;charset=UTF-8" %>
<%@ page import="java.util.*" %>
<%@ page import="com.sibs.dao.BillDAO, com.sibs.dao.ProductDAO" %>
<%@ page import="com.sibs.model.*" %>

<%
BillDAO dao = new BillDAO();
ProductDAO pdao = new ProductDAO();

List<Bill> orders = dao.getAllBills();
%>

<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>Staff Orders</title>

<style>

body{
margin:0;
font-family:Segoe UI;
background:linear-gradient(120deg,#f8fafc,#e2e8f0);
display:flex;
justify-content:center;
align-items:center;
height:100vh;
}

.wrapper{ display:flex; gap:25px; }

/* LEFT */
.left{
width:330px;
background:white;
border-radius:18px;
padding:15px;
height:520px;
overflow-y:auto;
box-shadow:0 10px 30px rgba(0,0,0,0.08);
}

.order{
display:flex;
align-items:center;
justify-content:space-between;
padding:12px;
border-radius:12px;
margin-bottom:10px;
cursor:pointer;
transition:0.3s;
}

.order:hover{ background:#f1f5f9; }

.order.active{
background:#ffe7d6;
border:1px solid #ff6b00;
}

.order img{
width:45px;
height:45px;
border-radius:10px;
object-fit:cover;
}

.info{ flex:1; margin-left:10px; }

.title{ font-weight:600; }

.status{ font-size:12px; color:#16a34a; }

.btn{
background:#ff6b00;
color:white;
padding:6px 12px;
border-radius:6px;
border:none;
}

/* RIGHT */
.right{
width:330px;
background:white;
border-radius:18px;
padding:20px;
box-shadow:0 10px 30px rgba(0,0,0,0.08);
}

/* PROGRESS */
.progress{
width:100%;
height:8px;
background:#e5e7eb;
border-radius:10px;
overflow:hidden;
margin-bottom:15px;
}

.progress-bar{
height:100%;
background:linear-gradient(90deg,#ff6b00,#ff9f40);
transition:width 0.5s;
}

/* TIMELINE */
.timeline{
margin-top:10px;
padding-left:30px;
position:relative;
}

.timeline::before{
content:"";
position:absolute;
left:10px;
top:0;
width:3px;
height:100%;
background:#e2e8f0;
}

.step{ margin-bottom:20px; position:relative; }

.circle{
width:26px;
height:26px;
border-radius:50%;
background:#e2e8f0;
position:absolute;
left:-5px;
display:flex;
align-items:center;
justify-content:center;
}

.active-step{
background:#ff6b00;
color:white;
}

.current{
font-weight:bold;
color:#ff6b00;
}

.content{
margin-left:35px;
}

</style>

<script>
function loadOrder(el){

// highlight
document.querySelectorAll('.order').forEach(e=>e.classList.remove("active"));
el.classList.add("active");

// get status
let status = el.getAttribute("data-status");
if(!status) status="PLACED";

status = status.toUpperCase().trim();

// 🔥 HANDLE FAILED / CANCELLED / REFUNDED
if(status === "FAILED" || status === "CANCELLED" || status === "REFUNDED"){

    let html = "";

    html += "<h3>🚚 Order Tracking</h3>";

    // ❌ FAILED
    if(status === "FAILED"){
        html += "<div style='padding:12px;background:#fee2e2;border-radius:10px;margin:10px 0;color:#dc2626;'>";
        html += "<b>Status:</b> FAILED ❌";
        html += "</div>";

        html += "<div style='padding:12px;background:#fff7ed;border-radius:10px;color:#f97316;'>";
        html += "⚠️ Payment Failed. Retry required.";
        html += "</div>";
    }

    // ❌ CANCELLED / REFUNDED
    else{
        html += "<div style='padding:12px;background:#ffe4e6;border-radius:10px;margin:10px 0;color:#dc2626;'>";
        html += "<b>Status:</b> CANCELLED ❌";
        html += "</div>";

        html += "<div style='padding:12px;background:#ecfdf5;border-radius:10px;color:#16a34a;'>";
        html += "💰 Refund Initiated Successfully";
        html += "</div>";
    }

    document.getElementById("right").innerHTML = html;

    return; // 🔥 stop normal tracking
}

// 🟢 NORMAL FLOW
let step=1, progress=25;

if(status==="PLACED"){ step=1; progress=25; }
else if(status==="CONFIRMED"){ step=2; progress=50; }
else if(status==="ASSIGNED" || status==="SHIPPED"){ step=3; progress=75; }
else if(status==="DELIVERED"){ step=4; progress=100; }

// render
let html = "";

html += "<h3>🚚 Order Tracking</h3>";

html += "<div style='padding:10px;background:#fff3e8;border-radius:10px;margin:10px 0;'>";
html += "<b>Current Status:</b> " + status;
html += "</div>";

html += "<div class='progress'>";
html += "<div class='progress-bar' style='width:"+progress+"%'></div>";
html += "</div>";

html += "<div class='timeline'>";

html += "<div class='step'><div class='circle "+(step>=1?"active-step":"")+"'>📦</div><div class='content "+(step==1?"current":"")+"'>Order Placed</div></div>";

html += "<div class='step'><div class='circle "+(step>=2?"active-step":"")+"'>✔</div><div class='content "+(step==2?"current":"")+"'>Confirmed</div></div>";

html += "<div class='step'><div class='circle "+(step>=3?"active-step":"")+"'>🚚</div><div class='content "+(step==3?"current":"")+"'>Shipped</div></div>";

html += "<div class='step'><div class='circle "+(step>=4?"active-step":"")+"'>🏁</div><div class='content "+(step==4?"current":"")+"'>Delivered</div></div>";

html += "</div>";

document.getElementById("right").innerHTML = html;
}
</script>
</head>

<body>

<div class="wrapper">

<div class="left">
<h3>📦 Orders</h3>

<%
for(Bill b:orders){

List<BillItem> items = dao.getBillItems(b.getBillId());

if(items!=null && !items.isEmpty()){

Product p = pdao.getProductById(items.get(0).getProductId());

String img="images/default.png";
if(p!=null && p.getImage()!=null){
    img="images/"+p.getImage();
}
%>

<div class="order"
     data-status="<%=b.getStatus()%>"
     onclick="loadOrder(this)">

<img src="<%=request.getContextPath()%>/<%=img%>">

<div class="info">
<div class="title">Order #<%=b.getBillId()%></div>
<div class="status"><%=b.getStatus()%></div>
</div>

<button class="btn">Track</button>

</div>

<%
}
}
%>

</div>

<div class="right" id="right">
<h3>Select Order</h3>
</div>

</div>

</body>
</html>