package com.sibs.servlet;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;

import com.sibs.util.DBConnection;

@WebServlet("/requestCancel")
public class RequestCancelServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        int billId = Integer.parseInt(req.getParameter("billId"));

        // 🔥 NEW: get reason
        String reason = req.getParameter("reason");

        Connection con = null;
        PreparedStatement ps = null;
        ResultSet rs = null;

        try {
            con = DBConnection.getConnection();

            String checkSql = "SELECT status FROM bills WHERE bill_id=?";
            ps = con.prepareStatement(checkSql);
            ps.setInt(1, billId);
            rs = ps.executeQuery();

            if (rs.next()) {

                String status = rs.getString("status");

                if ("OUT_FOR_DELIVERY".equalsIgnoreCase(status) ||
                    "ASSIGNED".equalsIgnoreCase(status)) {

                    // 🔥 UPDATED QUERY (reason store)
                    String updateSql = "UPDATE bills SET status='CANCEL_REQUESTED', cancel_reason=? WHERE bill_id=?";
                    ps = con.prepareStatement(updateSql);

                    ps.setString(1, reason);   // store reason
                    ps.setInt(2, billId);

                    ps.executeUpdate();

                    req.getSession().setAttribute("msg", "Cancel request sent successfully");

                } else {
                    req.getSession().setAttribute("msg", "Cannot request cancel at this stage");
                }

            } else {
                req.getSession().setAttribute("msg", "Order not found");
            }

        } catch (Exception e) {
            e.printStackTrace();
            req.getSession().setAttribute("msg", "Something went wrong");
        } finally {
            try { if (rs != null) rs.close(); } catch (Exception e) {}
            try { if (ps != null) ps.close(); } catch (Exception e) {}
            try { if (con != null) con.close(); } catch (Exception e) {}
        }

        resp.sendRedirect("myOrders.jsp");
    }
}