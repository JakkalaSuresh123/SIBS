package com.sibs.servlet;

import com.sibs.util.DBConnection;

import jakarta.servlet.ServletException;
import  jakarta.servlet.annotation.WebServlet;
import  jakarta.servlet.http.HttpServlet;
import  jakarta.servlet.http.HttpServletRequest;
import  jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.sql.*;

/**
 * Persists a single chat message into ticket_messages.
 *
 * Required table (run once):
 *
 *   CREATE TABLE IF NOT EXISTS ticket_messages (
 *       id         INT AUTO_INCREMENT PRIMARY KEY,
 *       ticket_id  INT          NOT NULL,
 *       sender     VARCHAR(20)  NOT NULL,   -- 'STAFF' or 'CUSTOMER'
 *       message    TEXT         NOT NULL,
 *       sent_at    TIMESTAMP    DEFAULT CURRENT_TIMESTAMP,
 *       FOREIGN KEY (ticket_id) REFERENCES support_tickets(id)
 *   );
 */
@WebServlet("/SaveTicketMessageServlet")
public class SaveTicketMessageServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String username = (String) request.getSession().getAttribute("username");
        if (username == null) {
            response.setStatus(HttpServletResponse.SC_UNAUTHORIZED);
            return;
        }

        String ticketIdStr = request.getParameter("ticket_id");
        String sender      = request.getParameter("sender");
        String message     = request.getParameter("message");

        if (ticketIdStr == null || sender == null || message == null ||
            ticketIdStr.isBlank() || message.isBlank()) {
            response.setStatus(HttpServletResponse.SC_BAD_REQUEST);
            return;
        }

        // Only allow known sender values
        if (
        		!sender.equals("STAFF")
        		&&
        		!sender.equals("CUSTOMER")
        		&&
        		!sender.equals("SYSTEM")
        		) {
            response.setStatus(HttpServletResponse.SC_BAD_REQUEST);
            return;
        }

        int ticketId;
        try {
            ticketId = Integer.parseInt(ticketIdStr.trim());
        } catch (NumberFormatException e) {
            response.setStatus(HttpServletResponse.SC_BAD_REQUEST);
            return;
        }

        String sql = "INSERT INTO ticket_messages (ticket_id, sender, message) VALUES (?, ?, ?)";

        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setInt(1, ticketId);
            ps.setString(2, sender);
            ps.setString(3, message);
            ps.executeUpdate();

            response.setStatus(HttpServletResponse.SC_OK);
            response.getWriter().write("SAVED");

        } catch (Exception e) {
            e.printStackTrace();
            response.setStatus(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
            response.getWriter().write("ERROR: " + e.getMessage());
        }
    }
}