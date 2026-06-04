package com.sibs.servlet;

import java.io.IOException;

import com.sibs.dao.DeliveryBoyDAO;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

@WebServlet("/approveKyc")
public class ApproveKycServlet
extends HttpServlet{

    protected void doGet(
    HttpServletRequest request,
    HttpServletResponse response)

    throws ServletException,
    IOException{

        try{

            int id =
            Integer.parseInt(
            request.getParameter("id"));

            DeliveryBoyDAO dao =
            new DeliveryBoyDAO();

            dao.approveKyc(id);

            HttpSession session =
            request.getSession();

            session.setAttribute(
            "success",
            "Your KYC request is accepted. Please login and continue deliveries.");

            response.sendRedirect(
            "deliveryLogin.jsp");

        }catch(Exception e){
            e.printStackTrace();
        }
    }
}