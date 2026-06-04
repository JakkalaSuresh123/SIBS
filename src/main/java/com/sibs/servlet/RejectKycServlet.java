package com.sibs.servlet;

import java.io.IOException;

import com.sibs.dao.DeliveryBoyDAO;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

@WebServlet("/rejectKyc")
public class RejectKycServlet
extends HttpServlet{

    protected void doPost(
    HttpServletRequest request,
    HttpServletResponse response)

    throws ServletException,
    IOException{

        try{

            int id =
            Integer.parseInt(
            request.getParameter("id"));

            String reason =
            request.getParameter("reason");

            DeliveryBoyDAO dao =
            new DeliveryBoyDAO();

            dao.rejectKyc(id,reason);

            response.sendRedirect(
            "deliveryKyc.jsp?id="
            + id);

        }catch(Exception e){
            e.printStackTrace();
        }
    }
}