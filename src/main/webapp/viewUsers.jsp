<%@ page import="java.util.List, com.sibs.model.User" %>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>View Users</title>

<style>
body {
    font-family: Arial;
    background: #f4f6f8;
}

.container {
    width: 90%;
    margin: 50px auto;
    background: #fff;
    padding: 25px;
    border-radius: 10px;
    position: relative; /* needed for absolute positioning of button */
}

table {
    width: 100%;
    border-collapse: collapse;
    margin-top: 50px; /* so table doesn't overlap button */
}

th, td {
    padding: 12px;
    border: 1px solid #ccc;
    text-align: center;
}

th {
    background: #6c63ff;
    color: white;
}

.btn {
    padding: 6px 12px;
    border: none;
    border-radius: 5px;
    cursor: pointer;
}

.update {
    background: #28a745;
    color: white;
}

.delete {
    background: #dc3545;
    color: white;
}

.back {
    background: #007bff;
    color: white;
    position: absolute; /* float inside container */
    top: 25px;
    right: 25px;
}

.btn:hover {
    opacity: 0.8;
}
</style>

</head>
<body>

<div class="container">
<h2>All Users</h2>

<!-- Back to Dashboard Button on top-right -->
<form action="dashboard.jsp" method="get">
    <button class="btn back">Back to Dashboard</button>
</form>

<table>
<tr>
<th>ID</th>
<th>Username</th>
<th>Email</th>
<th>Gender</th>
<th>Role</th>
<th>Status</th>
<th>Actions</th>
</tr>

<%
List<User> users = (List<User>)request.getAttribute("usersList");

if(users != null && !users.isEmpty()) {
    for(User u : users) {
%>

<tr>
<td><%= u.getId() %></td>
<td><%= u.getUsername() %></td>
<td><%= u.getEmail() %></td>
<td><%= u.getGender() %></td>
<td><%= u.getRole() %></td>
<td><%= u.getStatus() %></td>

<td>
    <!-- UPDATE -->
    <form action="editUser.jsp" method="get" style="display:inline;">
        <input type="hidden" name="id" value="<%= u.getId() %>">
        <button class="btn update">Update</button>
    </form>

    <!-- DELETE -->
    <form action="user" method="post" style="display:inline;"
          onsubmit="return confirm('Delete this user?');">
        <input type="hidden" name="action" value="delete">
        <input type="hidden" name="id" value="<%= u.getId() %>">
        <button class="btn delete">Delete</button>
    </form>
</td>

</tr>

<%
    }
} else {
%>
<tr>
<td colspan="6">No users found</td>
</tr>
<%
}
%>

</table>

</div>

</body>
</html>