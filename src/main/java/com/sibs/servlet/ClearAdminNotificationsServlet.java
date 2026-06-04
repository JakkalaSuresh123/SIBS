package com.sibs.servlet;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;

import com.sibs.util.DBConnection;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

@WebServlet("/ClearAdminNotificationsServlet")
public class ClearAdminNotificationsServlet extends HttpServlet {

protected void doGet(
HttpServletRequest request,
HttpServletResponse response)

throws ServletException, IOException {

try {

Connection con =
DBConnection.getConnection();

PreparedStatement ps =
con.prepareStatement(

"DELETE FROM notifications " +

"WHERE (" +

"message LIKE '%Check-In%' " +
"OR message LIKE '%Break%' " +
"OR message LIKE '%Attendance%' " +
"OR message LIKE '%checked in%' " +
"OR message LIKE '%checked out%' " +

"OR message LIKE '%ONLINE%' " +
"OR message LIKE '%OFFLINE%' " +
"OR message LIKE '%Delivery Partner%' " +

"OR message LIKE '%New User Added%'" +

")"

);

ps.executeUpdate();

response.getWriter().print("success");

} catch(Exception e) {

e.printStackTrace();

response.getWriter().print("failed");

}

}

}