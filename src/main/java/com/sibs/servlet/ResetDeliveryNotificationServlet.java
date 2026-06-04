package com.sibs.servlet;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;

import com.sibs.util.DBConnection;

import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

@WebServlet("/ResetDeliveryNotificationServlet")
public class ResetDeliveryNotificationServlet
extends HttpServlet {

    protected void doGet(
            HttpServletRequest request,
            HttpServletResponse response)
            throws IOException {

        try {

            Connection con =
                    DBConnection.getConnection();

            PreparedStatement ps =
                    con.prepareStatement(

                    "UPDATE notifications " +
                    "SET is_read=1 " +
                    "WHERE is_read=0 " +
                    "AND ( " +
                    "message LIKE '%Delivery Partner%' " +
                    "OR message LIKE '%delivered successfully%' " +
                    ")"

                    );

            ps.executeUpdate();

            ps.close();
            con.close();

        } catch(Exception e) {

            e.printStackTrace();
        }

        response.setStatus(200);
    }
}