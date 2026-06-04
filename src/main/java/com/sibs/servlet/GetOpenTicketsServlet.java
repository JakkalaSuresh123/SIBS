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

@WebServlet("/GetOpenTicketsServlet")
public class GetOpenTicketsServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request,
                         HttpServletResponse response)
            throws ServletException, IOException {

        response.setContentType("application/json");
        response.setCharacterEncoding("UTF-8");

        PrintWriter out = response.getWriter();

        StringBuilder json = new StringBuilder();

        json.append("[");

        String sql =
                "SELECT " +

                "t.ticket_id AS id, " +
                "t.order_id AS bill_id, " +
                "t.customer_id, " +
                "t.issue_category AS issue_type, " +
                "t.specific_issue AS description, " +
                "t.ticket_status AS status, " +
                "t.staff_response, " +
                "t.created_at, " +

                // CUSTOMER TABLE
                "c.name AS customer_name, " +

                // ADDRESS TABLE
                "a.phone AS customer_phone, " +
                "a.address AS customer_address, " +

                // DELIVERY BOY TABLE
                "db.name AS delivery_boy_name, " +
                "db.phone AS delivery_boy_phone " +

                "FROM sibs_tickets t " +

                // CUSTOMER JOIN
                "LEFT JOIN customer c " +
                "ON t.customer_id = c.id " +

                // ADDRESS JOIN
                "LEFT JOIN address a " +
                "ON t.customer_id = a.customer_id " +

                // BILL JOIN
                "LEFT JOIN bills b " +
                "ON t.order_id = b.bill_id " +

                // DELIVERY BOY JOIN
                "LEFT JOIN delivery_boys db " +
                "ON b.delivery_boy_id = db.id " +

                "WHERE UPPER(t.ticket_status)='OPEN' " +

                "ORDER BY t.ticket_id DESC";

        try (
                Connection con = DBConnection.getConnection();
                PreparedStatement ps = con.prepareStatement(sql);
                ResultSet rs = ps.executeQuery()
        ) {

            boolean first = true;

            while (rs.next()) {

                if (!first) {
                    json.append(",");
                }

                json.append("{");

                // TICKET ID
                json.append("\"id\":")
                        .append(rs.getInt("id"))
                        .append(",");

                // ORDER ID
                json.append("\"bill_id\":")
                        .append(rs.getInt("bill_id"))
                        .append(",");

                // CUSTOMER NAME
                json.append("\"customer_name\":\"")
                        .append(escapeJson(
                                rs.getString("customer_name")))
                        .append("\",");

                // CUSTOMER PHONE
                json.append("\"customer_phone\":\"")
                        .append(escapeJson(
                                rs.getString("customer_phone")))
                        .append("\",");

                // CUSTOMER ADDRESS
                json.append("\"address\":\"")
                        .append(escapeJson(
                                rs.getString("customer_address")))
                        .append("\",");

                // ISSUE TYPE
                json.append("\"issue_type\":\"")
                        .append(escapeJson(
                                rs.getString("issue_type")))
                        .append("\",");

                // DESCRIPTION
                json.append("\"description\":\"")
                        .append(escapeJson(
                                rs.getString("description")))
                        .append("\",");

                // DELIVERY BOY NAME
                json.append("\"delivery_boy_name\":\"")
                        .append(escapeJson(
                                rs.getString("delivery_boy_name")))
                        .append("\",");

                // DELIVERY BOY PHONE
                json.append("\"delivery_boy_phone\":\"")
                        .append(escapeJson(
                                rs.getString("delivery_boy_phone")))
                        .append("\",");

                // CREATED TIME
                json.append("\"created_at\":\"")
                        .append(rs.getTimestamp("created_at"))
                        .append("\",");

                // STATUS
                json.append("\"status\":\"")
                        .append(escapeJson(
                                rs.getString("status")))
                        .append("\",");

                // STAFF RESPONSE
                String resp = rs.getString("staff_response");

                json.append("\"staff_response\":\"")
                        .append(resp == null
                                ? ""
                                : escapeJson(resp))
                        .append("\"");

                json.append("}");

                first = false;
            }

            json.append("]");

            out.write(json.toString());

        } catch (Exception e) {

            e.printStackTrace();

            response.setStatus(
                    HttpServletResponse.SC_INTERNAL_SERVER_ERROR);

            out.write("{\"error\":\""
                    + escapeJson(e.getMessage())
                    + "\"}");
        }
    }

    // JSON ESCAPE
    private String escapeJson(String str) {

        if (str == null) return "";

        return str.replace("\\", "\\\\")
                .replace("\"", "\\\"")
                .replace("\b", "\\b")
                .replace("\f", "\\f")
                .replace("\n", "\\n")
                .replace("\r", "\\r")
                .replace("\t", "\\t");
    }
}