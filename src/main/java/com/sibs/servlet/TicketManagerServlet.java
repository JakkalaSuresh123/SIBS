package com.sibs.servlet;

import java.io.*;
import java.sql.*;

import jakarta.servlet.*;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

import com.sibs.util.DBConnection;

@WebServlet("/TicketManagerServlet")
public class TicketManagerServlet extends HttpServlet {

    /* ─────────────────────────────────────────────
       HTML ESCAPE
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
       CREATE NEW TICKET
    ───────────────────────────────────────────── */

    @Override

    protected void doPost(
            HttpServletRequest request,
            HttpServletResponse response)

            throws ServletException,
                   IOException {

        response.setContentType(
        "text/plain"
        );

        response.setCharacterEncoding(
        "UTF-8"
        );

        String billIdRaw =

        request.getParameter(
        "bill_id"
        );

        String issue =

        request.getParameter(
        "issue"
        );

        String priority =

        request.getParameter(
        "priority"
        );

        String custIdRaw =

        request.getParameter(
        "cust_id"
        );

        /* VALIDATION */

        if(

           billIdRaw == null ||

           billIdRaw.isBlank() ||

           issue == null ||

           issue.isBlank() ||

           custIdRaw == null ||

           custIdRaw.isBlank()

        ){

            response.getWriter().write(
            "ERROR: Missing Parameters"
            );

            return;
        }

        int billId;
        int custId;

        try{

            billId =

            Integer.parseInt(
            billIdRaw.trim()
            );

            custId =

            Integer.parseInt(
            custIdRaw.trim()
            );

        }catch(Exception e){

            response.getWriter().write(
            "ERROR: Invalid IDs"
            );

            return;
        }

        String safeIssue =

        escHtml(
        issue.trim()
        );

        String safePriority =

        escHtml(

        priority != null
        ? priority.trim()
        : "LOW"
        );

        Connection con = null;

        PreparedStatement ps = null;

        try{

            con =
            DBConnection.getConnection();

            String query =

            "INSERT INTO sibs_tickets " +

            "(" +

            "order_id," +

            "customer_id," +

            "issue_category," +

            "specific_issue," +

            "priority," +

            "ticket_status" +

            ") " +

            "VALUES " +

            "(?,?,?,?,?,?)";

            ps =
            con.prepareStatement(
            query
            );

            ps.setInt(
            1,
            billId
            );

            ps.setInt(
            2,
            custId
            );

            ps.setString(
            3,
            safeIssue
            );

            ps.setString(
            4,
            "User reported: "
            + safeIssue
            );

            ps.setString(
            5,
            safePriority
            );

            ps.setString(
            6,
            "OPEN"
            );

            int rows =
            ps.executeUpdate();

            if(rows > 0){

                response.getWriter().write(
                "SUCCESS"
                );

            }else{

                response.getWriter().write(
                "ERROR"
                );
            }

        }catch(Exception e){

            e.printStackTrace();

            response.getWriter().write(
            "ERROR: "
            + e.getMessage()
            );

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

    /* ─────────────────────────────────────────────
       GET TICKET STATUS
    ───────────────────────────────────────────── */

    @Override

    protected void doGet(
            HttpServletRequest request,
            HttpServletResponse response)

            throws ServletException,
                   IOException {

        response.setContentType(
        "application/json"
        );

        response.setCharacterEncoding(
        "UTF-8"
        );

        String billIdRaw =

        request.getParameter(
        "bill_id"
        );

        if(

           billIdRaw == null ||

           billIdRaw.isBlank()

        ){

            response.getWriter().write(

            "{\"status\":\"ERROR\",\"msg\":\"Missing bill_id\"}"
            );

            return;
        }

        int billId;

        try{

            billId =

            Integer.parseInt(
            billIdRaw.trim()
            );

        }catch(Exception e){

            response.getWriter().write(

            "{\"status\":\"ERROR\",\"msg\":\"Invalid bill_id\"}"
            );

            return;
        }

        Connection con = null;

        PreparedStatement ps = null;

        ResultSet rs = null;

        try{

            con =
            DBConnection.getConnection();

            String query =

            "SELECT " +

            "ticket_status," +

            "staff_response," +

            "priority " +

            "FROM sibs_tickets " +

            "WHERE order_id=? " +

            "ORDER BY ticket_id DESC " +

            "LIMIT 1";

            ps =
            con.prepareStatement(
            query
            );

            ps.setInt(
            1,
            billId
            );

            rs =
            ps.executeQuery();

            if(rs.next()){

                String status =

                rs.getString(
                "ticket_status"
                );

                String msg =

                rs.getString(
                "staff_response"
                );

                String priority =

                rs.getString(
                "priority"
                );

                String safeStatus =

                escHtml(

                status != null
                ? status
                : "OPEN"
                );

                String safeMsg =

                escHtml(

                msg != null
                ? msg
                : "No update yet"
                );

                String safePriority =

                escHtml(

                priority != null
                ? priority
                : "LOW"
                );

                response.getWriter().write(

                "{"

                + "\"status\":\""
                + safeStatus
                + "\"," 

                + "\"priority\":\""
                + safePriority
                + "\","

                + "\"msg\":\""
                + safeMsg
                + "\""

                + "}"
                );

            }else{

                response.getWriter().write(

                "{\"status\":\"NOT_FOUND\",\"msg\":\"\"}"
                );
            }

        }catch(Exception e){

            e.printStackTrace();

            response.getWriter().write(

            "{\"status\":\"ERROR\",\"msg\":\"Server Error\"}"
            );

        }finally{

            try{

                if(rs != null){
                    rs.close();
                }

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