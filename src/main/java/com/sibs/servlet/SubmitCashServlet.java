package com.sibs.servlet;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

import java.io.IOException;

import com.sibs.dao.DeliveryBoyDAO;
import com.sibs.model.DeliveryBoy;

@WebServlet("/submitCash")
public class SubmitCashServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        try {

            // 🔐 Session nundi delivery boy object
            HttpSession session = request.getSession();
            DeliveryBoy d = (DeliveryBoy) session.getAttribute("delivery");

            if (d == null) {
                response.sendRedirect("deliveryLogin.jsp");
                return;
            }

            // 💰 JSP nundi amount
            String amtStr = request.getParameter("amount");

            double amount = 0;

            if (amtStr != null && !amtStr.isEmpty()) {
                amount = Double.parseDouble(amtStr);
            }

            // ⚠️ Safety check
            if (amount <= 0) {
                response.sendRedirect("deliveryDashboard.jsp");
                return;
            }

            // 📦 DAO call
            DeliveryBoyDAO dao = new DeliveryBoyDAO();
            dao.submitCash(d.getId(), amount);

            // 🔁 Redirect back
            response.sendRedirect("deliveryDashboard.jsp");

        } catch (Exception e) {
            e.printStackTrace();

            // ❌ Error case
            response.sendRedirect("deliveryDashboard.jsp");
        }
    }
}