<%@ page import="java.util.*" %>
<%@ page import="com.sibs.model.Cart" %>
<%@ page import="com.sibs.dao.CartDAO" %>
<%@ page import="com.sibs.model.Customer" %>
<%@ page import="com.sibs.dao.ProductDAO" %>
<%@ page import="com.sibs.model.Product" %>

<%
Customer customer=(Customer)session.getAttribute("customer");

if(customer==null){
response.sendRedirect("customerLogin.jsp");
return;
}

CartDAO dao=new CartDAO();
ProductDAO pdao=new ProductDAO();

List<Cart> cartList=dao.getCart(customer.getCustomerId());

// ❌ REMOVED THIS (IMPORTANT FIX)
// session.setAttribute("cart", cartList);

double grandTotal=0;
%>

<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>My Cart</title>

<style>
*{margin:0;padding:0;box-sizing:border-box;font-family:Segoe UI;}
body{background:#f4f6f9;padding:30px;}

.top-bar{
display:flex;
justify-content:space-between;
align-items:center;
margin-bottom:20px;
}

.title{
font-size:24px;
font-weight:600;
color:#1e293b;
}

.continue a{
background:#2563eb;
color:white;
padding:8px 18px;
border-radius:6px;
text-decoration:none;
}

table{
width:100%;
background:white;
border-collapse:collapse;
border-radius:10px;
overflow:hidden;
box-shadow:0 5px 15px rgba(0,0,0,0.05);
}

th,td{
padding:15px;
border-bottom:1px solid #eee;
text-align:center;
}

th{
background:#1e293b;
color:white;
}

img{
width:60px;
height:60px;
border-radius:8px;
}

.qty-box{
display:flex;
justify-content:center;
align-items:center;
gap:10px;
}

.plus,.minus{
color:white;
padding:5px 12px;
border-radius:5px;
text-decoration:none;
cursor:pointer;
}

.plus{background:#16a34a;}
.minus{background:#ef4444;}

.disabled{
background:gray !important;
pointer-events:none;
}

.buy{
background:#f59e0b;
color:white;
padding:6px 15px;
border-radius:5px;
text-decoration:none;
}

.out{
color:red;
font-weight:bold;
}

.cart-footer{
display:flex;
justify-content:flex-end;
gap:20px;
margin-top:20px;
}

.total{
font-size:20px;
font-weight:bold;
}

.checkout-btn{
background:#16a34a;
color:white;
padding:10px 22px;
border:none;
border-radius:7px;
cursor:pointer;
}
</style>

</head>

<body>

<div class="top-bar">
<div class="title">&#128722; My Cart</div>
<div class="continue">
<a href="customerDashboard.jsp?view=products">&#8592; Continue Shopping</a>
</div>
</div>

<table>

<tr>
<th>Image</th>
<th>Product</th>
<th>Price</th>
<th>Quantity</th>
<th>Total</th>
<th>Buy</th>
</tr>

<%
if(cartList!=null && !cartList.isEmpty()){

for(Cart c:cartList){

Product p=pdao.getProductById(c.getProductId());

double total=c.getPrice()*c.getQuantity();
grandTotal+=total;
%>

<tr>

<td>
<img src="<%=request.getContextPath()%>/images/<%=c.getImage()%>">
</td>

<td><%=c.getProductName()%></td>

<td>&#8377; <%=c.getPrice()%></td>

<td>

<div class="qty-box">

<a onclick="decreaseQty(<%=c.getProductId()%>)" class="minus">-</a>

<b id="qty_<%=c.getProductId()%>"><%=c.getQuantity()%></b>

<%
if(c.getQuantity() >= p.getQuantity()){   // ✅ FIXED
%>
<a class="plus disabled">+</a>
<%
}else{
%>
<a onclick="increaseQty(<%=c.getProductId()%>)" class="plus">+</a>
<%
}
%>

</div>

</td>

<td>&#8377; <%=total%></td>

<td>

<%
if(p.getQuantity() <= 0){
%>
<span class="out">Out of Stock</span>
<%
}else{
%>
<a href="buyNow?id=<%=c.getProductId()%>" class="buy">Buy Now</a>
<%
}
%>

</td>

</tr>

<%
}

}else{
%>

<tr>
<td colspan="6">Your cart is empty</td>
</tr>

<%
}
%>

</table>

<div class="cart-footer">

<div class="total">
Grand Total : &#8377; <%=String.format("%.2f",grandTotal)%>
</div>

<% if(cartList!=null && !cartList.isEmpty()){ %>
<form action="createBill.jsp">
<button class="checkout-btn">Proceed to Checkout</button>
</form>
<% } %>

</div>

<script>

function increaseQty(id){

fetch("addToCart?id="+id)
.then(res=>res.text())
.then(data=>{

if(data.includes("Out of Stock")){
alert("Stock limit reached ❌");
return;
}

location.reload();

});
}

function decreaseQty(id){

fetch("decreaseCart?id="+id)
.then(()=>location.reload());

}

</script>

</body>
</html>