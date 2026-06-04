package com.sibs.servlet;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;

import com.sibs.util.DBConnection;

import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

@WebServlet("/AutoAttendanceServlet")
public class AutoAttendanceServlet extends HttpServlet {

    protected void doGet(
            HttpServletRequest request,
            HttpServletResponse response)
            throws IOException {

        try {

            Connection con =
                    DBConnection.getConnection();

            PreparedStatement ps =
                    con.prepareStatement(

                    "INSERT INTO staff_attendance(" +
                    "staff_id," +
                    "attendance_date," +
                    "login_status," +
                    "attendance_status," +
                    "working_hours," +
                    "total_break_seconds" +
                    ") " +

                    "SELECT " +
                    "u.id," +
                    "CURDATE()," +
                    "'ABSENT'," +
                    "'ABSENT'," +
                    "0," +
                    "0 " +

                    "FROM users u " +

                    "WHERE u.role='STAFF' " +

                    "AND NOT EXISTS(" +

                    "SELECT 1 " +
                    "FROM staff_attendance sa " +

                    "WHERE sa.staff_id=u.id " +
                    "AND sa.attendance_date=CURDATE()" +

                    ")"

                    );

            ps.executeUpdate();

            response.getWriter()
                    .println("Auto Absent Done");

        } catch(Exception e){

            e.printStackTrace();
        }
    }
}