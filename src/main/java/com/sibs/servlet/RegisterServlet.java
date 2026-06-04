package com.sibs.servlet;

import com.sibs.dao.UserDAO;
import com.sibs.model.User;
import com.sibs.util.PasswordUtil;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

import java.io.IOException;

@WebServlet("/register")
public class RegisterServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        // ✅ Get all fields
        String username = req.getParameter("username");
        String email = req.getParameter("email");
        String password = req.getParameter("password");
        String confirmPassword = req.getParameter("confirmPassword");
        String gender = req.getParameter("gender"); // ✅ NEW

        // 🔴 Validation
        if (username == null || username.trim().isEmpty() ||
            email == null || email.trim().isEmpty() ||
            password == null || password.trim().isEmpty() ||
            gender == null || gender.trim().isEmpty()) {

            req.setAttribute("error", "All fields are required!");
            req.getRequestDispatcher("register.jsp").forward(req, resp);
            return;
        }

        // 🔴 Password match check
        if (!password.equals(confirmPassword)) {
            req.setAttribute("error", "Passwords do not match!");
            req.getRequestDispatcher("register.jsp").forward(req, resp);
            return;
        }

        try {
            // 🔐 Hash password
            String hashedPassword = PasswordUtil.hashPassword(password);

            // 📦 Create User object
            User user = new User();
            user.setUsername(username);
            user.setEmail(email);
            user.setPassword(hashedPassword);
            user.setRole("admin");
            user.setStatus("active");
            user.setGender(gender); // ✅ NEW

            // 💾 Save to DB
            UserDAO dao = new UserDAO();
            boolean isRegistered = dao.addUser(user);

            if (isRegistered) {
                req.setAttribute("success", "Registration successful! Please login.");
                req.getRequestDispatcher("login.jsp").forward(req, resp);
            } else {
                req.setAttribute("error", "Registration failed! Try again.");
                req.getRequestDispatcher("register.jsp").forward(req, resp);
            }

        } catch (Exception e) {
            e.printStackTrace();
            req.setAttribute("error", "Something went wrong!");
            req.getRequestDispatcher("register.jsp").forward(req, resp);
        }
    }
}