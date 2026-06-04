package com.sibs.servlet;

import com.sibs.util.DBConnection;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.io.PrintWriter;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;

@WebServlet("/GetTicketMessagesServlet")
public class GetTicketMessagesServlet extends HttpServlet {

    @Override
    protected void doGet(
    HttpServletRequest request,
    HttpServletResponse response
    ) throws ServletException, IOException {

        // SESSION CHECK
        String username =
        (String) request
        .getSession()
        .getAttribute("username");

        if(username == null){

            response.setStatus(
            HttpServletResponse.SC_UNAUTHORIZED
            );

            return;
        }

        // GET TICKET ID
        String ticketIdStr =
        request.getParameter(
        "ticket_id"
        );

        if(
        ticketIdStr == null
        ||
        ticketIdStr.isBlank()
        ){

            response.setStatus(
            HttpServletResponse.SC_BAD_REQUEST
            );

            return;
        }

        int ticketId;

        try{

            ticketId =
            Integer.parseInt(
            ticketIdStr.trim()
            );

        }catch(NumberFormatException e){

            response.setStatus(
            HttpServletResponse.SC_BAD_REQUEST
            );

            return;
        }

        response.setContentType(
        "application/json"
        );

        response.setCharacterEncoding(
        "UTF-8"
        );

        PrintWriter out =
        response.getWriter();

        StringBuilder json =
        new StringBuilder();

        json.append("[");

        String sql =

        "SELECT " +
        "sender, " +
        "message, " +
        "sent_at " +

        "FROM ticket_messages " +

        "WHERE ticket_id=? " +

        "ORDER BY id ASC";

        try(

        Connection con =
        DBConnection.getConnection();

        PreparedStatement ps =
        con.prepareStatement(sql)

        ){

            ps.setInt(
            1,
            ticketId
            );

            try(
            ResultSet rs =
            ps.executeQuery()
            ){

                boolean first = true;

                while(rs.next()){

                    if(!first){

                        json.append(",");
                    }

                    json.append("{");

                    json.append("\"sender\":\"")
                    .append(
                    rs.getString("sender")
                    )
                    .append("\",");

                    json.append("\"message\":\"")
                    .append(
                    rs.getString("message")
                    .replace("\"","'")
                    )
                    .append("\",");

                    json.append("\"sent_at\":\"")
                    .append(
                    rs.getString("sent_at")
                    )
                    .append("\"");

                    json.append("}");

                    first = false;
                }
            }

            json.append("]");

            out.write(
            json.toString()
            );

        }catch(Exception e){

            e.printStackTrace();

            response.setStatus(
            HttpServletResponse
            .SC_INTERNAL_SERVER_ERROR
            );

            out.write(

            "{\"error\":\"Database Error\"}"

            );
        }
    }
}