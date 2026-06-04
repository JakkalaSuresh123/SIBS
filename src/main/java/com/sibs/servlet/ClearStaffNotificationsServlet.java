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

@WebServlet("/ClearStaffNotificationsServlet")
public class ClearStaffNotificationsServlet extends HttpServlet {

protected void doGet(
HttpServletRequest request,
HttpServletResponse response)

throws ServletException, IOException {

try{

Connection con =
DBConnection.getConnection();

PreparedStatement ps =
con.prepareStatement(

"DELETE FROM notifications " +

"WHERE ( " +

"message LIKE '%Delivery Partner%' " +

"OR message LIKE '%support ticket%' " +

"OR message LIKE '%ONLINE%' " +

"OR message LIKE '%OFFLINE%' " +

"OR message LIKE '%BREAK%' " +

"OR message LIKE '%delivered successfully%' " +

")"

);

ps.executeUpdate();

response.sendRedirect(
"staffDashboard.jsp"
);

}catch(Exception e){

e.printStackTrace();

}

}

}