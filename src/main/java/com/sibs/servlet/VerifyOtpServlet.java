package com.sibs.servlet;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

import java.io.IOException;

import com.sibs.dao.BillDAO;

@WebServlet("/verifyOtp")
public class VerifyOtpServlet extends HttpServlet {

    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws IOException {

        int billId = Integer.parseInt(request.getParameter("billId"));
        String enteredOtp = request.getParameter("otp");

        BillDAO dao = new BillDAO();
        String dbOtp = dao.getOtp(billId);

        if(dbOtp != null && dbOtp.equals(enteredOtp)){

            // 🔥 NOT delivered yet
            dao.updateStatus(billId, "OTP_VERIFIED");

        }

        response.sendRedirect("deliveryDetails.jsp?billId=" + billId);
    }
}