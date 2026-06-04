<%@ page import="java.util.*, java.sql.*, com.sibs.model.* , com.sibs.dao.*" %>

<%
int id = Integer.parseInt(request.getParameter("billId"));

BillDAO dao = new BillDAO();
ProductDAO pdao = new ProductDAO();

Bill b = dao.getBillById(id);

/* 🛑 NULL SAFETY */
if(b == null){
    out.println("Invalid Order");
    return;
}

/* 🔥 GET IMAGE */
String image = "images/default.png";

List<BillItem> items = dao.getBillItems(id);
if(items != null && !items.isEmpty()){
    Product p = pdao.getProductById(items.get(0).getProductId());
    if(p != null && p.getImage()!=null && !p.getImage().equals("")){
        image = "images/" + p.getImage();
    }
}

/* 🔥 STATUS */
String s = b.getStatus()!=null ? b.getStatus().toUpperCase().trim() : "PLACED";

int step = 1;

switch(s){
    case "PLACED": step = 1; break;
    case "CONFIRMED": step = 2; break;
    case "ASSIGNED": step = 3; break;
    case "OUT FOR DELIVERY": step = 3; break;
    case "DELIVERED": step = 4; break;
    default: step = 1;
}
%>

<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>Track Order</title>

<style>

body{
background:#f5f7fa;
font-family:Segoe UI;
display:flex;
justify-content:center;
align-items:center;
height:100vh;
}

.container{
width:340px;
background:white;
border-radius:16px;
padding:20px;
box-shadow:0 10px 25px rgba(0,0,0,0.1);
text-align:center;
}

.img{
width:70px;
height:70px;
border-radius:12px;
object-fit:cover;
margin-bottom:10px;
}

.header{
font-weight:600;
margin-bottom:5px;
}

.sub{
font-size:13px;
color:#6b7280;
margin-bottom:10px;
}

.timeline{
margin-top:15px;
position:relative;
padding-left:30px;
text-align:left;
}

.timeline::before{
content:"";
position:absolute;
left:10px;
top:0;
width:2px;
height:100%;
background:#e5e7eb;
}

.step{
margin-bottom:25px;
position:relative;
}

.circle{
width:26px;
height:26px;
border-radius:50%;
background:#e5e7eb;
position:absolute;
left:-5px;
display:flex;
align-items:center;
justify-content:center;
font-size:13px;
}

.active{
background:#4f46e5;
color:white;
box-shadow:0 0 8px rgba(79,70,229,0.5);
}

.content{
margin-left:30px;
}

.title{
font-weight:600;
font-size:14px;
color:#111827;
}

.subtext{
font-size:12px;
color:#6b7280;
}

</style>

</head>

<body>

<div class="container">

<!-- IMAGE -->
<img src="<%=request.getContextPath()%>/<%=image%>"
     class="img"
     onerror="this.src='<%=request.getContextPath()%>/images/default.png'">

<div class="header">Order #<%=b.getBillId()%></div>
<div class="sub">Status: <%=s%></div>

<div class="timeline">

<div class="step">
<div class="circle <%= (step>=1?"active":"") %>">📦</div>
<div class="content">
<div class="title">Order Placed</div>
<div class="subtext">We received your order</div>
</div>
</div>

<div class="step">
<div class="circle <%= (step>=2?"active":"") %>">✔</div>
<div class="content">
<div class="title">Order Confirmed</div>
<div class="subtext">Your order is confirmed</div>
</div>
</div>

<div class="step">
<div class="circle <%= (step>=3?"active":"") %>">🚚</div>
<div class="content">
<div class="title">Out for Delivery</div>
<div class="subtext">Delivery boy is on the way</div>
</div>
</div>

<div class="step">
<div class="circle <%= (step>=4?"active":"") %>">🏁</div>
<div class="content">
<div class="title">Delivered</div>
<div class="subtext">Package delivered successfully</div>
</div>
</div>

</div>

</div>

</body>
</html>