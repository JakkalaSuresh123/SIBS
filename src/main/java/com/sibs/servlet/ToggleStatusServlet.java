package com.sibs.servlet;

import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

import java.io.IOException;

import com.sibs.dao.DeliveryBoyDAO;
import com.sibs.model.DeliveryBoy;

@WebServlet("/toggleStatus")
public class ToggleStatusServlet extends HttpServlet {

    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws IOException {

        String status = request.getParameter("status");

        HttpSession session = request.getSession();
        DeliveryBoy d = (DeliveryBoy) session.getAttribute("delivery");

        if(d != null){

            DeliveryBoyDAO dao = new DeliveryBoyDAO();

            // 🔥 DB update
            dao.updateDeliveryBoyStatus(d.getId(), status);

            // 🔥 session update
            d.setStatus(status);
            session.setAttribute("delivery", d);
        }

        response.sendRedirect("deliveryDashboard.jsp");
    }
}