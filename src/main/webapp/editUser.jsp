<%@ page import="com.sibs.dao.UserDAO, com.sibs.model.User" %>
<%
    int id = Integer.parseInt(request.getParameter("id"));
    User u = new UserDAO().getUserById(id);
%>

<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>Edit User</title>

<style>
* {
    margin: 0;
    padding: 0;
    box-sizing: border-box;
}

body {
    font-family: Arial, sans-serif;
    background: linear-gradient(135deg, #74ebd5, #9face6);

    /* ✅ PERFECT CENTER FIX */
    display: flex;
    justify-content: center;
    align-items: center;
    height: 100vh;
    overflow: hidden; /* ❗ scroll remove */
}

/* Container */
.container {
    width: 500px;          /* ✅ width pencham (400 → 500) */
    max-height: 90vh;      /* ✅ height control */
    overflow-y: auto;      /* ✅ content ekkuva unte scroll inside */

    background: #ffffff;
    padding: 20px 25px;    /* ✅ padding konchem taggincham */
    border-radius: 12px;
    box-shadow: 0 10px 25px rgba(0,0,0,0.2);
}

/* Heading */
h2 {
    text-align: center;
    margin-bottom: 20px;
    color: #333;
}

/* Labels */
label {
    font-weight: 600;
    font-size: 14px;
    color: #555;
}

/* Inputs */
input, select {
    width: 100%;
    padding: 12px;
    margin: 8px 0 18px;
    border-radius: 8px;
    border: 1px solid #ccc;
    transition: 0.3s;
}

/* Focus */
input:focus, select:focus {
    border-color: #6c63ff;
    box-shadow: 0 0 5px rgba(108,99,255,0.4);
    outline: none;
}

/* Button */
button {
    width: 100%;
    padding: 12px;
    background: #6c63ff;
    color: white;
    border: none;
    border-radius: 8px;
    cursor: pointer;
}

button:hover {
    background: #574fd6;
}

/* Back link */
.back {
    display: block;
    text-align: center;
    margin-top: 15px;
    text-decoration: none;
    color: #333;
}

.back:hover {
    color: #6c63ff;
}
</style>
</head>

<body>

<div class="container">
    <h2>Edit User</h2>

    <form action="user" method="post">
        <input type="hidden" name="action" value="update">
        <input type="hidden" name="id" value="<%= u.getId() %>">

        <label>Username</label>
        <input type="text" name="username" value="<%= u.getUsername() %>" required>

        <label>Email</label>
        <input type="email" name="email" value="<%= u.getEmail() %>" required>

        <label>Password (Leave blank to keep same)</label>
        <input type="password" name="password" placeholder="Enter new password">

        <label>Role</label>
        <select name="role">
            <option value="admin" <%= "admin".equals(u.getRole()) ? "selected" : "" %>>Admin</option>
            <option value="staff" <%= "staff".equals(u.getRole()) ? "selected" : "" %>>Staff</option>
        </select>

        <!-- ✅ GENDER FIELD (IMPORTANT) -->
        <label>Gender</label>
        <select name="gender" required>
            <option value="male" <%= "male".equals(u.getGender()) ? "selected" : "" %>>Male</option>
            <option value="female" <%= "female".equals(u.getGender()) ? "selected" : "" %>>Female</option>
        </select>

        <!-- ✅ STATUS FIELD -->
        <label>Status</label>
        <select name="status">
            <option value="active" <%= "active".equals(u.getStatus()) ? "selected" : "" %>>Active</option>
            <option value="inactive" <%= "inactive".equals(u.getStatus()) ? "selected" : "" %>>Inactive</option>
        </select>

        <button type="submit">Update User</button>
    </form>

    <a href="viewUsers" class="back">Back to Users</a>
</div>

</body>
</html>