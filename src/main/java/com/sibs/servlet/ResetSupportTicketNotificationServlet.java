package com.sibs.servlet;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;

import com.sibs.util.DBConnection;

import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

@WebServlet("/ResetSupportTicketNotificationServlet")

public class ResetSupportTicketNotificationServlet
extends HttpServlet{

protected void doGet(

HttpServletRequest request,

HttpServletResponse response)

throws IOException{

try{

Connection con =
DBConnection.getConnection();

PreparedStatement ps =
con.prepareStatement(

"UPDATE notifications " +

"SET is_read=1 " +

"WHERE message LIKE '%support ticket%'"

);

ps.executeUpdate();

}catch(Exception e){

e.printStackTrace();
}

response.setStatus(200);

}
}