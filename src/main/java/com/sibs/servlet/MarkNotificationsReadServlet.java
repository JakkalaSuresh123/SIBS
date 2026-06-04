package com.sibs.servlet;

import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;
import com.sibs.dao.NotificationDAO;
import com.sibs.model.Customer;

@WebServlet("/markNotificationsRead")
public class MarkNotificationsReadServlet extends HttpServlet {

    protected void doGet(HttpServletRequest req, HttpServletResponse res) throws IOException {

        HttpSession session = req.getSession();
        Customer c = (Customer) session.getAttribute("customer");

        if(c != null){
            NotificationDAO dao = new NotificationDAO();
            dao.markAllAsRead(c.getId());
        }
    }
}