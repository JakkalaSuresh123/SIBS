<%@ page import="com.sibs.dao.*,com.sibs.model.*,java.util.*" %>

<%
int billId = Integer.parseInt(request.getParameter("billId"));

BillDAO dao = new BillDAO();
ProductDAO pdao = new ProductDAO();

Bill b = dao.getBillById(billId);
List<BillItem> items = dao.getBillItems(billId);

// 🔥 product image
String image = "images/default.png";
if(items != null && !items.isEmpty()){
    Product p = pdao.getProductById(items.get(0).getProductId());
    if(p != null && p.getImage() != null){
        image = "images/" + p.getImage();
    }
}

// 🔥 check payment
String paymentId = b.getPaymentId();
boolean isOnline = (paymentId != null && paymentId.startsWith("pay_"));
%>

<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>Refund Order</title>

<style>
body{
margin:0;
font-family:Segoe UI;
background:linear-gradient(135deg,#eef2ff,#f8fafc);
display:flex;
justify-content:center;
align-items:center;
height:100vh;
}

.card{
width:380px;
background:white;
border-radius:18px;
padding:20px;
box-shadow:0 15px 40px rgba(0,0,0,0.12);
text-align:center;
}

.img{
width:90px;
height:90px;
border-radius:12px;
object-fit:cover;
margin-bottom:10px;
}

h2{
margin:10px 0;
color:#111827;
}

.row{
display:flex;
justify-content:space-between;
margin:6px 0;
font-size:14px;
}

.label{color:#6b7280;}
.value{font-weight:600;color:#111827;}

.items{
margin-top:10px;
text-align:left;
border-top:1px solid #eee;
padding-top:10px;
max-height:120px;
overflow:auto;
}

.item{
font-size:13px;
margin-bottom:5px;
}

.total{
margin-top:10px;
font-size:16px;
font-weight:bold;
color:#16a34a;
}

.btn{
margin-top:15px;
width:100%;
background:linear-gradient(90deg,#22c55e,#4ade80);
color:white;
border:none;
padding:12px;
border-radius:10px;
font-size:15px;
cursor:pointer;
transition:0.3s;
}

.btn:hover{
transform:scale(1.03);
box-shadow:0 5px 15px rgba(34,197,94,0.4);
}

.disabled{
background:#9ca3af;
cursor:not-allowed;
}

.msg{
margin-top:12px;
font-weight:600;
}
</style>

</head>

<body>

<div class="card">

<!-- IMAGE -->
<img src="<%=request.getContextPath()%>/<%=image%>" class="img"
     onerror="this.src='<%=request.getContextPath()%>/images/default.png'">

<h2>Refund Order</h2>

<div class="row">
<span class="label">Order ID</span>
<span class="value">#<%=b.getBillId()%></span>
</div>

<div class="row">
<span class="label">Date</span>
<span class="value"><%=b.getBillDate()%></span>
</div>

<!-- ITEMS -->
<div class="items">
<% for(BillItem it:items){ %>
<div class="item">
&#8226; Product #<%=it.getProductId()%> &#215; <%=it.getQuantity()%>
</div>
<% } %>
</div>

<!-- TOTAL -->
<div class="total">
Total: &#8377; <%=String.format("%.2f", b.getTotalAmount())%>
</div>

<!-- REFUND BUTTON -->

<% if(isOnline && !"REFUNDED".equalsIgnoreCase(b.getStatus())){ %>

<form action="<%=request.getContextPath()%>/refundOrder"
      method="post"
      onsubmit="alert('Form Submitted');">
<input type="hidden" name="billId" value="<%=b.getBillId()%>">

<button type="submit"
        class="btn"
        onclick="alert('clicked')">
    Confirm Refund
</button>
</form>

<% } else if("REFUNDED".equalsIgnoreCase(b.getStatus())){ %>

<div class="msg" style="color:#16a34a;">
&#128176; Already Refunded
</div>

<% } else { %>

<div class="msg" style="color:#ef4444;">
&#10060; Refund not allowed (COD / Invalid)
</div>

<% } %>

<br>

<a href="staffTotalBills.jsp">&#8592; Back</a>

</div>

</body>
</html>