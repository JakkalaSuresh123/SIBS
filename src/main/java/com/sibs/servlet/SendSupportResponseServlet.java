package com.sibs.servlet;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;

import com.sibs.util.DBConnection;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

@WebServlet("/SendSupportResponseServlet")
public class SendSupportResponseServlet
extends HttpServlet {

    private static final long serialVersionUID = 1L;

    protected void doPost(

    HttpServletRequest request,
    HttpServletResponse response

    )

    throws ServletException, IOException {

        try{

            String ticketIdStr =
            request.getParameter(
            "ticket_id"
            );

            String responseMsg =
            request.getParameter(
            "staff_response"
            );

            if(
            ticketIdStr != null
            &&
            responseMsg != null
            ){

                int ticketId =
                Integer.parseInt(
                ticketIdStr
                );

                Connection con =
                DBConnection.getConnection();

                PreparedStatement ps =
                con.prepareStatement(

                "UPDATE support_tickets " +

                "SET staff_response=? " +

                "WHERE id=?"

                );

                ps.setString(1, responseMsg);

                ps.setInt(2, ticketId);

                ps.executeUpdate();

                ps.close();
                con.close();
            }

        }catch(Exception e){

            e.printStackTrace();
        }

        response.sendRedirect(
        "staffDashboard.jsp"
        );
    }
}