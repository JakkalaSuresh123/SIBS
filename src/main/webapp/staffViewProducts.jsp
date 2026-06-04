<%@ page import="java.util.*" %>
<%@ page import="com.sibs.model.Product" %>

<%

String search = request.getParameter("search");
String category = request.getParameter("category");

%>

<!DOCTYPE html>

<html>
<head>
<meta charset="UTF-8">
<title>View Products</title>

<style>

body{
font-family:Arial;
background:#f4f6f9;
padding:30px;
}

.top{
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

/* Search */

.search-box{
margin-bottom:20px;
display:flex;
justify-content:center;
gap:10px;
}

.search-box input,
.search-box select{
padding:8px;
border-radius:5px;
border:1px solid #ccc;
}

.search-box button{
padding:8px 15px;
background:#1e3a8a;
color:white;
border:none;
border-radius:5px;
cursor:pointer;
}

.search-box button:hover{
background:#0f172a;
}

table{
width:100%;
border-collapse:collapse;
background:white;
}

th,td{
padding:12px;
border:1px solid #ddd;
text-align:center;
}

th{
background:#1f2937;
color:white;
}

img{
width:60px;
height:60px;
object-fit:cover;
}

</style>

</head>

<body>

<div class="top">

<h2>Products List</h2>

<a href="staffDashboard.jsp" class="back-btn">
Back
</a>

</div>


<!-- Search -->

<form method="get">

<div class="search-box">

<input type="text"
name="search"
placeholder="Search Product"
value="<%=search!=null?search:""%>">


<select name="category">

<option value="">All Categories</option>
<option value="leafy">Leafy</option>
<option value="daily">Daily</option>
<option value="root">Root</option>
<option value="fruits">Fruits</option>
<option value="milk">Milk</option>
<option value="grocery">Grocery</option>

</select>

<button type="submit">Search</button>

</div>

</form>


<table>

<tr>
<th>Image</th>
<th>Name</th>
<th>Price</th>
<th>Quantity</th>
<th>Category</th>
</tr>

<%

List<Product> list =
(List<Product>)request.getAttribute("products");

for(Product p:list){

if(search!=null && !search.equals("") &&
!p.getProductName().toLowerCase().contains(search.toLowerCase())){
continue;
}

if(category!=null && !category.equals("") &&
!p.getCategory().equalsIgnoreCase(category)){
continue;
}

%>

<tr>

<td>
<img src="images/<%=p.getImage()%>">
</td>

<td><%=p.getProductName()%></td>
<td>&#8377; <%=p.getPrice()%></td>
<td><%=p.getQuantity()%></td>
<td><%=p.getCategory()%></td>

</tr>

<%
}
%>

</table>

</body>
</html>