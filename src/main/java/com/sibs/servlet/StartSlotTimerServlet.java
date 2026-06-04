package com.sibs.servlet;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;

import com.sibs.util.DBConnection;

import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

@WebServlet("/startSlotTimer")
public class StartSlotTimerServlet extends HttpServlet {

    protected void doGet(
            HttpServletRequest request,
            HttpServletResponse response)
            throws IOException {

        try {

            int deliveryBoyId =
                    Integer.parseInt(
                            request.getParameter("deliveryBoyId"));

            String slotDate =
                    request.getParameter("slotDate");

            String slotStart =
                    request.getParameter("slotStart");

            System.out.println("===== START SLOT TIMER =====");
            System.out.println("deliveryBoyId = " + deliveryBoyId);
            System.out.println("slotDate = " + slotDate);
            System.out.println("slotStart = " + slotStart);

            Connection con =
                    DBConnection.getConnection();

            PreparedStatement ps =
            		con.prepareStatement(

            		    "UPDATE delivery_slots " +
            		    "SET slot_start_time = NOW(), " +
            		    "status='ONGOING' " +
            		    "WHERE delivery_boy_id = ? " +
            		    "AND slot_date = ? " +
            		    "AND slot_start = ? " +
            		    "AND slot_start_time IS NULL"

            		);

            ps.setInt(1, deliveryBoyId);
            ps.setString(2, slotDate);
            ps.setString(3, slotStart);

            int rows = ps.executeUpdate();

            System.out.println("Updated Rows = " + rows);

            response.setContentType("text/plain");
            response.getWriter().println("Updated Rows = " + rows);

            ps.close();
            con.close();

        } catch (Exception e) {

            e.printStackTrace();

            response.getWriter().println(
                    "ERROR : " + e.getMessage());

        }
    }
}