<%@ page import="com.sibs.model.Product" %>

<%
Product p=(Product)request.getAttribute("product");
%>

<!DOCTYPE html>

<html>
<head>
<meta charset="UTF-8">
<title>Edit Product</title>

<style>

*{
margin:0;
padding:0;
box-sizing:border-box;
font-family:Arial;
}

/* Mixed Background */

body{
background:linear-gradient(135deg,#1e3a8a,#9333ea,#0ea5e9,#16a34a);
background-size:400% 400%;
animation:gradientBG 10s ease infinite;

display:flex;
justify-content:center;
align-items:center;
height:100vh;
}

@keyframes gradientBG{
0%{background-position:0% 50%;}
50%{background-position:100% 50%;}
100%{background-position:0% 50%;}
}

.container{
background:white;
padding:30px;
width:450px;
border-radius:12px;
box-shadow:0 10px 30px rgba(0,0,0,0.3);
}

h2{
text-align:center;
margin-bottom:20px;
color:#1e3a8a;
}

label{
font-weight:bold;
color:#374151;
}

input,select,textarea{
width:100%;
padding:10px;
margin-bottom:15px;
border:1px solid #ddd;
border-radius:6px;
transition:0.3s;
}

input:focus,
textarea:focus{
border-color:#3b82f6;
box-shadow:0 0 5px rgba(59,130,246,0.3);
outline:none;
}

button{
width:100%;
padding:12px;
background:linear-gradient(135deg,#1e3a8a,#2563eb);
color:white;
border:none;
border-radius:6px;
cursor:pointer;
font-size:16px;
transition:0.3s;
}

button:hover{
background:linear-gradient(135deg,#0f172a,#1e3a8a);
transform:translateY(-2px);
}

.form-row{
display:flex;
gap:10px;
}

</style>

</head>

<body>

<div class="container">

<h2>Edit Product</h2>

<form action="updateProduct" method="post">

<input type="hidden" name="id" value="<%=p.getId()%>">

<label>Product Name</label> 
<input type="text" name="name" value="<%=p.getProductName()%>" required>

<div class="form-row">

<div>
<label>Price</label> 
<input type="number" name="price" value="<%=p.getPrice()%>" required>
</div>

<div>
<label>Quantity</label> 
<input type="number" name="quantity" value="<%=p.getQuantity()%>" required>
</div>

</div>

<!-- Discount & GST Added -->

<div class="form-row">

<div>
<label>Discount (%)</label>
<input type="number" name="discount" 
value="<%=p.getDiscount()%>" step="0.1">
</div>

<div>
<label>GST (%)</label>
<input type="number" name="gst" 
value="<%=p.getGst()%>" step="0.1">
</div>

</div>

<label>Category</label> 
<input type="text" name="category" value="<%=p.getCategory()%>">

<label>Description</label>
<textarea name="description"><%=p.getDescription()%></textarea>

<button type="submit">Update Product</button>

</form>

</div>

</body>
</html>