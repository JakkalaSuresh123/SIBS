package com.sibs.servlet;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

import java.io.IOException;
import java.util.Random;

import com.sibs.dao.BillDAO;

@WebServlet("/generateOtp")
public class GenerateOtpServlet extends HttpServlet {

    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        int billId = Integer.parseInt(request.getParameter("billId"));

        // 🔥 Generate 4 digit OTP
        Random rand = new Random();
        int otpNum = 1000 + rand.nextInt(9000);
        String otp = String.valueOf(otpNum);

        BillDAO dao = new BillDAO();
        dao.updateOtp(billId, otp);

        // 🔥 For now console (later SMS)
        System.out.println("Generated OTP for Bill " + billId + ": " + otp);

        response.sendRedirect("deliveryDetails.jsp?billId=" + billId);
    }
}