package com.sibs.servlet;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;

import com.sibs.util.DBConnection;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;

@WebServlet("/ResetLeaveNotificationServlet")
public class ResetLeaveNotificationServlet
extends HttpServlet{

protected void doGet(

jakarta.servlet.http.HttpServletRequest request,

jakarta.servlet.http.HttpServletResponse response)

throws ServletException, IOException {

try{

Connection con =
DBConnection.getConnection();

PreparedStatement ps =
con.prepareStatement(

"UPDATE staff_leaves " +
"SET status='SEEN' " +
"WHERE status='PENDING'"

);

ps.executeUpdate();

}catch(Exception e){

e.printStackTrace();
}
}
}