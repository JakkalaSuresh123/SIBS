<%@ page import="java.util.*" %>
<%@ page import="com.sibs.dao.ProductDAO" %>
<%@ page import="com.sibs.model.Product" %>

<%

String search=request.getParameter("search");
String category=request.getParameter("category");
String stock=request.getParameter("stock");

%>

<!DOCTYPE html>

<html>
<head>
<meta charset="UTF-8">
<title>View Products</title>

<style>

*{
margin:0;
padding:0;
box-sizing:border-box;
font-family:Arial;
}

body{
background:#f4f6f9;
}

.container{
width:95%;
margin:20px auto;
}

.top-bar{
display:flex;
justify-content:space-between;
align-items:center;
margin-bottom:20px;
}

.back-btn{
background:#1e3a8a;
color:white;
padding:8px 15px;
text-decoration:none;
border-radius:5px;
}

.back-btn:hover{
background:#0f172a;
}

h2{
color:#1e3a8a;
}

.search-box{
margin:20px 0;
display:flex;
justify-content:center;
gap:10px;
flex-wrap:wrap;
}

.search-box input,.search-box select{
padding:8px;
border-radius:5px;
border:1px solid #ccc;
}

.search-btn{
background:#16a34a;
color:white;
padding:8px 15px;
border:none;
border-radius:5px;
cursor:pointer;
}

table{
width:100%;
border-collapse:collapse;
background:white;
box-shadow:0 4px 10px rgba(0,0,0,0.1);
}

th,td{
padding:12px;
text-align:center;
border-bottom:1px solid #ddd;
}

th{
background:#1e3a8a;
color:white;
}

tr:hover{
background:#f1f5f9;
}

img{
width:60px;
height:60px;
object-fit:cover;
border-radius:5px;
}

.edit-btn{
background:#2563eb;
color:white;
padding:5px 10px;
text-decoration:none;
border-radius:4px;
font-size:12px;
}

.delete-btn{
background:#dc2626;
color:white;
padding:5px 10px;
text-decoration:none;
border-radius:4px;
font-size:12px;
}

.low{
color:orange;
font-weight:bold;
}

.out{
color:red;
font-weight:bold;
}

.in{
color:green;
font-weight:bold;
}

</style>

</head>

<body>

<div class="container">

<div class="top-bar">

<h2>Available Products</h2>

<a href="dashboard.jsp" class="back-btn">
Back to Dashboard
</a>

</div>


<form method="get">

<div class="search-box">

<input type="text"
name="search"
placeholder="Search Product"
value="<%=search!=null?search:""%>">


<select name="category">

<option value="">All Categories</option>
<option value="Daily Vegetables">Daily Vegetables</option>
<option value="Leafy Vegetables">Leafy Vegetables</option>
<option value="Root Vegetables">Root Vegetables</option>
<option value="Spicy Vegetables">Spicy Vegetables</option>
<option value="Fruits">Fruits</option>
<option value="Milk">Milk</option>
<option value="Curd">Curd</option>
<option value="Butter">Butter</option>
<option value="Paneer">Paneer</option>
<option value="Rice">Rice</option>
<option value="Oil">Oil</option>
<option value="Dal">Dal</option>

</select>


<select name="stock">

<option value="">All Stock</option>
<option value="low">Low Stock</option>
<option value="in">In Stock</option>
<option value="out">Out Of Stock</option>

</select>

<button class="search-btn">Search</button>

</div>

</form>


<table>

<tr>

<th>ID</th>
<th>Image</th>
<th>Product</th>
<th>Price</th>
<th>Quantity</th>
<th>Category</th>
<th>Stock</th>
<th>Action</th>

</tr>

<%

ProductDAO dao=new ProductDAO();
List<Product> list=dao.getAllProducts();

for(Product p:list){

if(search!=null && !search.equals("") &&
!p.getProductName().toLowerCase().contains(search.toLowerCase())){
continue;
}

if(category!=null && !category.equals("") &&
!p.getCategory().equalsIgnoreCase(category)){
continue;
}


if(stock!=null && !stock.equals("")){

if(stock.equals("low") && !(p.getQuantity()<=10 && p.getQuantity()>0)){
continue;
}

if(stock.equals("in") && !(p.getQuantity()>10)){
continue;
}

if(stock.equals("out") && !(p.getQuantity()==0)){
continue;
}

}

%>

<tr>

<td><%=p.getId()%></td>

<td>
<img src="images/<%=p.getImage()%>">
</td>

<td><%=p.getProductName()%></td>

<td>
&#8377; <%=p.getPrice()%>
</td>

<td>
<%=p.getQuantity()%>
</td>

<td>
<%=p.getCategory()%>
</td>

<td>

<%

if(p.getQuantity()==0){
%>

<span class="out">Out Of Stock</span>

<%
}
else if(p.getQuantity()<=10){
%>

<span class="low">Low Stock</span>

<%
}
else{
%>

<span class="in">In Stock</span>

<%
}
%>

</td>


<td>

<a href="editProduct?id=<%=p.getId()%>" class="edit-btn">
Edit
</a>

<a href="deleteProduct?id=<%=p.getId()%>"
class="delete-btn"
onclick="return confirm('Delete Product?')">
Delete
</a>

</td>

</tr>

<%
}
%>

</table>

</div>

</body>

</html>