package com.sibs.servlet;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

import java.io.IOException;

import com.sibs.dao.BillDAO;

@WebServlet("/updatePaymentMode")
public class UpdatePaymentModeServlet extends HttpServlet {

    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        int billId = Integer.parseInt(request.getParameter("billId"));
        String mode = request.getParameter("mode");

        BillDAO dao = new BillDAO();
        dao.updatePaymentMode(billId, mode);

        response.sendRedirect("deliveryDetails.jsp?billId=" + billId);
    }
}