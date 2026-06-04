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

@WebServlet("/ResetAllNotificationsServlet")

public class ResetAllNotificationsServlet
extends HttpServlet {

private static final long serialVersionUID = 1L;

protected void doGet(

HttpServletRequest request,

HttpServletResponse response)

throws ServletException, IOException {

try{

Connection con =
DBConnection.getConnection();


// ATTENDANCE RESET

PreparedStatement ps1 =
con.prepareStatement(

"UPDATE notifications SET is_read=1"

);

ps1.executeUpdate();


// LEAVE RESET

PreparedStatement ps2 =
con.prepareStatement(

"UPDATE staff_leaves " +

"SET status='SEEN' " +

"WHERE status='PENDING'"

);

ps2.executeUpdate();


// KYC RESET

PreparedStatement ps3 =
con.prepareStatement(

"UPDATE delivery_boys " +

"SET is_seen=1 " +

"WHERE kyc_status='PENDING'"

);

ps3.executeUpdate();

}catch(Exception e){

e.printStackTrace();
}

response.sendRedirect(
"dashboard"
);

}
}