package com.sibs.servlet;

import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;

import com.sibs.util.DBConnection;

@WebServlet("/approveCancel")   // 🔥 IMPORTANT
public class ApproveCancelServlet extends HttpServlet {

    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws IOException {

        int billId = Integer.parseInt(req.getParameter("billId"));

        try {
            Connection con = DBConnection.getConnection();

            String sql = "UPDATE bills SET status='CANCELLED' WHERE bill_id=?";
            PreparedStatement ps = con.prepareStatement(sql);
            ps.setInt(1, billId);

            ps.executeUpdate();

        } catch (Exception e) {
            e.printStackTrace();
        }

        resp.sendRedirect("cancelRequests.jsp");
    }
}