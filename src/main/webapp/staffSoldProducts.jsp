<%@ page import="java.util.*" %>
<%@ page import="com.sibs.dao.BillDAO" %>
<%@ page import="com.sibs.model.*" %>
<%@ page import="com.sibs.dao.ProductDAO" %>

<%
BillDAO dao = new BillDAO();
ProductDAO pdao = new ProductDAO();

List<BillItem> items = dao.getAllSoldProducts();

/* 🔥 Load all products once */
Map<Integer, Product> productMap = new HashMap<>();

for(Product prod : pdao.getAllProducts()){
    productMap.put(prod.getId(), prod);
}

/* 🔥 Total Revenue */
double grandTotal = 0;
%>

<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>Sold Products</title>

<style>
*{
margin:0;
padding:0;
box-sizing:border-box;
font-family:"Segoe UI",sans-serif;
}

body{
background:linear-gradient(135deg,#0f172a,#1e293b,#020617);
min-height:100vh;
padding:30px;
}

/* Container */
.container{
background:rgba(255,255,255,0.08);
backdrop-filter:blur(12px);
border:1px solid rgba(255,255,255,0.18);
padding:30px;
border-radius:16px;
box-shadow:0 8px 32px rgba(0,0,0,0.3);
color:white;
}

/* Header */
.header{
display:flex;
justify-content:space-between;
align-items:center;
margin-bottom:25px;
padding-bottom:15px;
border-bottom:1px solid rgba(255,255,255,0.2);
}

.title{
font-size:24px;
font-weight:600;
display:flex;
align-items:center;
gap:8px;
}

.back-btn{
background:rgba(255,255,255,0.15);
color:white;
padding:10px 20px;
border-radius:8px;
text-decoration:none;
transition:0.3s;
}

.back-btn:hover{
background:rgba(255,255,255,0.25);
transform:translateY(-2px);
}

/* Table */
table{
width:100%;
border-collapse:collapse;
table-layout:fixed; /* 🔥 alignment fix */
}

th{
background:rgba(255,255,255,0.12);
padding:14px;
font-size:14px;
}

td{
padding:14px;
border-bottom:1px solid rgba(255,255,255,0.1);
white-space:nowrap;
}

tr:hover{
background:rgba(255,255,255,0.05);
}

/* Column alignment */
th:nth-child(1), td:nth-child(1){
width:10%;
text-align:center;
}

th:nth-child(2), td:nth-child(2){
width:35%;
text-align:left;
padding-left:20px;
}

th:nth-child(3), td:nth-child(3){
width:15%;
text-align:center;
}

th:nth-child(4), td:nth-child(4){
width:20%;
text-align:right;
padding-right:20px;
}

th:nth-child(5), td:nth-child(5){
width:20%;
text-align:right;
padding-right:20px;
}

/* Total highlight */
.total{
color:#22c55e;
font-weight:bold;
}

/* Footer total */
.footer{
margin-top:20px;
text-align:right;
font-size:18px;
font-weight:600;
color:#4ade80;
}

/* Empty */
.empty{
text-align:center;
padding:30px;
color:#cbd5f5;
}
</style>

</head>

<body>

<div class="container">

<div class="header">
<div class="title">&#128230; Sold Products</div>
<a href="staffDashboard.jsp" class="back-btn">&#8377; Back</a>
</div>

<table>

<tr>
<th>Bill ID</th>
<th>Product Name</th>
<th>Quantity</th>
<th>Price (&#8377;)</th>
<th>Total (&#8377;)</th>
</tr>

<%
if(items.isEmpty()){
%>

<tr>
<td colspan="5" class="empty">No Products Sold Yet</td>
</tr>

<%
}else{

for(BillItem item:items){

Product p = productMap.get(item.getProductId());

String productName = (p != null) ? p.getProductName() 
        : "Deleted Product (ID: " + item.getProductId() + ")";

double total = item.getPrice() * item.getQuantity();

/* add to grand total */
grandTotal += total;
%>

<tr>

<td><%=item.getBillId()%></td>

<td><%=productName%></td>

<td><%=item.getQuantity()%></td>

<td>&#8377; <%=String.format("%.2f", item.getPrice())%></td>

<td class="total">
&#8377; <%=String.format("%.2f", total)%>
</td>

</tr>

<%
}
}
%>

</table>

<!-- 🔥 GRAND TOTAL -->
<% if(!items.isEmpty()){ %>
<div class="footer">
Total Revenue: ₹ <%=String.format("%.2f", grandTotal)%>
</div>
<% } %>

</div>

</body>
</html>