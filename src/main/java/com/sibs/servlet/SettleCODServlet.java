package com.sibs.servlet;

import java.io.IOException;

import com.sibs.dao.DeliveryBoyDAO;
import com.sibs.model.DeliveryBoy;

import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

public class SettleCODServlet extends HttpServlet {

    @Override
    protected void doGet(
            HttpServletRequest request,
            HttpServletResponse response)

            throws ServletException, IOException {

        try {

            HttpSession session =
                    request.getSession(false);

            if (session == null ||
                session.getAttribute("delivery") == null) {

                response.sendRedirect(
                        "deliveryLogin.jsp");

                return;
            }

            DeliveryBoy d =
                    (DeliveryBoy)
                    session.getAttribute("delivery");

            String paymentId =
                    request.getParameter("paymentId");

            String amountStr =
                    request.getParameter("amount");

            if(paymentId == null ||
               paymentId.trim().isEmpty()){

                session.setAttribute(
                        "msg",
                        "❌ Payment ID required");

                response.sendRedirect(
                        "deliveryDashboard.jsp");

                return;
            }

            double amount =
                    Double.parseDouble(amountStr);

            if(amount <= 0){

                session.setAttribute(
                        "msg",
                        "❌ Invalid amount");

                response.sendRedirect(
                        "deliveryDashboard.jsp");

                return;
            }

            DeliveryBoyDAO dao =
                    new DeliveryBoyDAO();

            // SAVE SETTLEMENT AS PAID
            dao.addSettlement(
                    d.getId(),
                    amount,
                    paymentId);

            // PAYMENT SUCCESS → ONLINE
            dao.updateAvailability(
                    d.getId(),
                    "ONLINE");

            session.setAttribute(
                    "msg",
                    "✅ Deposit successful. You are ONLINE now.");

            response.sendRedirect(
                    "deliveryDashboard.jsp");

        } catch (Exception e) {

            e.printStackTrace();

            HttpSession session =
                    request.getSession(false);

            if(session != null){

                session.setAttribute(
                        "msg",
                        "❌ Settlement failed");
            }

            response.sendRedirect(
                    "deliveryDashboard.jsp");
        }
    }
}