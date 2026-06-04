<%@ page import="com.sibs.dao.AddressDAO" %>
<%@ page import="com.sibs.model.Address" %>

<%
String idParam = request.getParameter("id");

if(idParam == null){
%>
<h2 style="color:red;text-align:center;">Invalid Address ID</h2>
<%
return;
}

int id = Integer.parseInt(idParam);

AddressDAO dao = new AddressDAO();
Address a = dao.getAddressById(id);

if(a == null){
%>
<h2 style="color:red;text-align:center;">Address Not Found</h2>
<%
return;
}
%>

<!DOCTYPE html>
<html>
<head>
<title>Edit Address</title>

<style>

body{
font-family:Segoe UI;
background:#f4f6f9;
display:flex;
justify-content:center;
align-items:center;
height:100vh;
}

.box{
width:400px;
background:white;
padding:25px;
border-radius:12px;
box-shadow:0 8px 20px rgba(0,0,0,0.1);
}

h3{
text-align:center;
margin-bottom:15px;
}

input,textarea{
width:100%;
padding:10px;
margin-bottom:12px;
border:1px solid #ccc;
border-radius:6px;
}

button{
background:#16a34a;
color:white;
padding:10px;
border:none;
width:100%;
border-radius:6px;
cursor:pointer;
font-weight:600;
}

button:hover{
background:#15803d;
}

</style>

</head>

<body>

<div class="box">

<h3>Edit Address</h3>

<form action="updateAddress" method="post">

<input type="hidden" name="id" value="<%=a.getAddressId()%>">

<input type="text" name="name" value="<%=a.getName()%>" required>
<input type="text" name="phone" value="<%=a.getPhone()%>" required>
<textarea name="address" required><%=a.getAddress()%></textarea>
<input type="text" name="city" value="<%=a.getCity()%>" required>
<input type="text" name="pincode" value="<%=a.getPincode()%>" required>

<button>Update Address</button>

</form>

</div>

</body>
</html>