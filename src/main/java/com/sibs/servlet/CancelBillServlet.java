package com.sibs.servlet;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

import java.io.IOException;

import com.sibs.dao.BillDAO;

@WebServlet("/cancelBill")
public class CancelBillServlet extends HttpServlet {

    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        try {
            // 🔹 Get billId from URL
            int billId = Integer.parseInt(request.getParameter("billId"));

            BillDAO dao = new BillDAO();

            // 🔥 Optional check (recommended)
            String status = dao.getBillStatus(billId);

            if ("FAILED".equalsIgnoreCase(status)) {

                // ✅ Update status to CANCELLED
                dao.updateStatus(billId, "CANCELLED");

            }

            // 🔁 Redirect back to dashboard
            response.sendRedirect(request.getContextPath() + "/staffTotalBills.jsp");

        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect(request.getContextPath() + "/staffTotalBills.jsp");
        }
    }
}