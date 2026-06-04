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

@WebServlet("/ClearAllNotificationsServlet")
public class ClearAllNotificationsServlet extends HttpServlet{

protected void doGet(
HttpServletRequest request,
HttpServletResponse response)

throws ServletException,
IOException{

try{

Connection con =
DBConnection.getConnection();

PreparedStatement ps =
con.prepareStatement(

"DELETE FROM notifications"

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