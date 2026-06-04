package com.sibs.servlet;

import jakarta.servlet.*;
import jakarta.servlet.http.*;
import jakarta.servlet.annotation.WebServlet;

import java.io.*;
import java.sql.*;

import com.sibs.util.DBConnection;
import com.sibs.socket.SupportChatSocket;

@WebServlet("/UpdateTicketServlet")

public class UpdateTicketServlet
extends HttpServlet {

    /* ─────────────────────────────────────────────
       ESCAPE HTML
    ───────────────────────────────────────────── */

    private String escHtml(String raw){

        if(raw == null){
            return "";
        }

        return raw

        .replace("&","&amp;")

        .replace("<","&lt;")

        .replace(">","&gt;")

        .replace("\"","&quot;")

        .replace("'","&#x27;");
    }

    /* ─────────────────────────────────────────────
       UPDATE TICKET
    ───────────────────────────────────────────── */

    @Override

    protected void doPost(

            HttpServletRequest request,

            HttpServletResponse response)

            throws ServletException,
                   IOException {

        String ticketType =

        request.getParameter(
        "ticket_type"
        );

        String responseMsg =

        request.getParameter(
        "response"
        );

        if(

           ticketType == null ||

           responseMsg == null ||

           responseMsg.isBlank()

        ){

            response.getWriter()
            .write("ERROR");

            return;
        }

        String safeResponse =

        escHtml(
        responseMsg.trim()
        );

        Connection con = null;

        PreparedStatement ps = null;

        try{

            con =
            DBConnection.getConnection();

            /* ─────────────────────────────
               CUSTOMER SUPPORT TICKET
            ───────────────────────────── */

            if(
               "customer".equals(ticketType)
            ){

                String ticketIdRaw =

                request.getParameter(
                "ticket_id"
                );

                if(

                   ticketIdRaw == null ||

                   ticketIdRaw.isBlank()

                ){

                    response.getWriter()
                    .write("ERROR");

                    return;
                }

                int ticketId;

                try{

                    ticketId =

                    Integer.parseInt(
                    ticketIdRaw.trim()
                    );

                }catch(Exception e){

                    response.getWriter()
                    .write("ERROR");

                    return;
                }

                /* UPDATE TICKET */

                String query =

                "UPDATE sibs_tickets " +

                "SET " +

                "staff_response=?, " +

                "ticket_status='RESOLVED' " +

                "WHERE ticket_id=?";

                ps =
                con.prepareStatement(
                query
                );

                ps.setString(
                1,
                safeResponse
                );

                ps.setInt(
                2,
                ticketId
                );

                ps.executeUpdate();

                /* GET ORDER ID */

                PreparedStatement ps2 =
                con.prepareStatement(

                "SELECT order_id " +

                "FROM sibs_tickets " +

                "WHERE ticket_id=?"
                );

                ps2.setInt(
                1,
                ticketId
                );

                ResultSet rs =
                ps2.executeQuery();

                int orderId = 0;

                if(rs.next()){

                    orderId =
                    rs.getInt("order_id");
                }

                rs.close();
                ps2.close();

                /* SEND LIVE MESSAGE */

                SupportChatSocket
                .broadcastSystemMessage(

                String.valueOf(orderId),

                "✅ Your issue has been RESOLVED by support team"
                );

                response.getWriter()
                .write("SUCCESS");
            }

            /* ─────────────────────────────
               DELIVERY SUPPORT TICKET
            ───────────────────────────── */

            else{

                String billIdRaw =

                request.getParameter(
                "bill_id"
                );

                String status =

                request.getParameter(
                "status"
                );

                if(

                   billIdRaw == null ||

                   billIdRaw.isBlank()

                ){

                    response.getWriter()
                    .write("ERROR");

                    return;
                }

                int billId;

                try{

                    billId =

                    Integer.parseInt(
                    billIdRaw.trim()
                    );

                }catch(Exception e){

                    response.getWriter()
                    .write("ERROR");

                    return;
                }

                if(

                   status == null ||

                   status.isBlank()

                ){

                    status = "RESOLVED";
                }

                String safeStatus =

                escHtml(
                status.trim()
                );

                String query =

                "UPDATE support_tickets " +

                "SET " +

                "status=?, " +

                "staff_response=? " +

                "WHERE bill_id=? " +

                "ORDER BY id DESC LIMIT 1";

                ps =
                con.prepareStatement(
                query
                );

                ps.setString(
                1,
                safeStatus
                );

                ps.setString(
                2,
                safeResponse
                );

                ps.setInt(
                3,
                billId
                );

                ps.executeUpdate();

                /* SEND LIVE MESSAGE */

                SupportChatSocket
                .broadcastSystemMessage(

                String.valueOf(billId),

                "✅ Your support request has been resolved"
                );

                response.getWriter()
                .write("SUCCESS");
            }

        }catch(Exception e){

            e.printStackTrace();

            response.getWriter()
            .write("ERROR");

        }finally{

            try{

                if(ps != null){
                    ps.close();
                }

                if(con != null){
                    con.close();
                }

            }catch(Exception e){

                e.printStackTrace();
            }
        }
    }
}