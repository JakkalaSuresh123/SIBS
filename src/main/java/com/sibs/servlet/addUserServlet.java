package com.sibs.servlet;

import com.sibs.dao.UserDAO;
import com.sibs.model.User;
import com.sibs.util.EmailUtil;
import com.sibs.util.PasswordUtil;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;

@WebServlet("/user")
public class addUserServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        String action = req.getParameter("action");

        if ("add".equals(action)) {
            addUser(req, resp);
        } else if ("delete".equals(action)) {
            deleteUser(req, resp);
        } else if ("update".equals(action)) {
            updateUser(req, resp);
        }
    }

    // ✅ ADD USER
    private void addUser(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

    	String name = req.getParameter("username");
        String username = req.getParameter("username");
        String password = req.getParameter("password");
        String role = req.getParameter("role");
        String email = req.getParameter("email");
        String gender = req.getParameter("gender");

        // Validation
        if (username == null || username.trim().isEmpty() ||
            password == null || password.trim().isEmpty() ||
            email == null || email.trim().isEmpty()) {

            req.setAttribute("error", "All fields are required");
            req.getRequestDispatcher("addUser.jsp").forward(req, resp);
            return;
        }

        String hashedPassword = PasswordUtil.hashPassword(password);

        User user = new User();
        user.setUsername(username);
        user.setPassword(hashedPassword);
        user.setRole(role);
        user.setStatus("active");
        user.setEmail(email);
        user.setGender(gender);

        UserDAO dao = new UserDAO();
        boolean isAdded = dao.addUser(user);

        if (isAdded) {

            // 🔥 EMAIL SEND
            String subject = "Your Account Created - " + role;

            String body = "Hi " + name + ",\n\n"
                    + "Your account has been created.\n\n"
                    + "Username: " + username + "\n"
                    + "Password: " + password + "\n\n"
                    + "Please login and update your password.";

            new Thread(() -> EmailUtil.sendEmail(email, subject, body)).start();
            
            try{

            	java.sql.Connection con =
            	com.sibs.util.DBConnection.getConnection();

            	java.sql.PreparedStatement notifyPs =
            	con.prepareStatement(

            	"INSERT INTO notifications(user_id,message,is_read) VALUES(?,?,0)"

            	);

            	notifyPs.setInt(1, 1);

            	notifyPs.setString(2,

            	"👤 New User Added Successfully : "

            	+ username +

            	" (" + role + ")"

            	);

            	notifyPs.executeUpdate();

            	}catch(Exception e){

            	e.printStackTrace();
            	}

            req.setAttribute("success", "User added successfully!");

        } else {
            req.setAttribute("error", "Failed to add user!");
        }

        req.getRequestDispatcher("addUser.jsp").forward(req, resp);
    }

    // ✅ DELETE USER
    private void deleteUser(HttpServletRequest req, HttpServletResponse resp)
            throws IOException {

        int id = Integer.parseInt(req.getParameter("id"));
        UserDAO dao = new UserDAO();
        dao.deleteUser(id);

        resp.sendRedirect("viewUsers");
    }

    // ✅ UPDATE USER (🔥 FIXED)
    private void updateUser(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        try {
            int id = Integer.parseInt(req.getParameter("id"));
            String username = req.getParameter("username");
            String email = req.getParameter("email");
            String password = req.getParameter("password");
            String role = req.getParameter("role");
            String gender = req.getParameter("gender");
            String status = req.getParameter("status"); // ✅ FIX

            User user = new User();
            user.setId(id);
            user.setUsername(username);
            user.setEmail(email);
            user.setRole(role);
            user.setGender(gender);

            // ✅ IMPORTANT FIX (no more hardcoded active)
            if (status != null && !status.isEmpty()) {
                user.setStatus(status);
            }

            // Password update only if entered
            if (password != null && !password.trim().isEmpty()) {
                String hashedPassword = PasswordUtil.hashPassword(password);
                user.setPassword(hashedPassword);
            }

            UserDAO dao = new UserDAO();
            dao.updateUser(user);

            resp.sendRedirect(req.getContextPath() + "/viewUsers");

        } catch (Exception e) {
            e.printStackTrace();
            resp.sendRedirect("viewUsers");
        }
    }
}