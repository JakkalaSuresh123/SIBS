package com.sibs.servlet;

import com.sibs.dao.UserDAO;
import com.sibs.model.User;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;
import java.util.List;

@WebServlet("/viewUsers")
public class ViewUsersServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        UserDAO dao = new UserDAO();
        List<User> users = dao.getAllUsers(); // fetch from DB

        req.setAttribute("usersList", users); // ✅ set attribute for JSP

        req.getRequestDispatcher("viewUsers.jsp").forward(req, resp);
    }
}