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

@WebServlet("/ResolveTicketServlet")

public class ResolveTicketServlet
extends HttpServlet{

@Override

protected void doPost(

HttpServletRequest request,

HttpServletResponse response)

throws ServletException, IOException{

try{

int ticketId = Integer.parseInt(

request.getParameter(
"ticket_id"
)
);

Connection con =
DBConnection.getConnection();

PreparedStatement ps =
con.prepareStatement(

"UPDATE sibs_tickets " +

"SET ticket_status='RESOLVED' " +

"WHERE ticket_id=?"
);

ps.setInt(1, ticketId);

ps.executeUpdate();

ps.close();
con.close();

response.sendRedirect(
"staffDashboard.jsp"
);

}catch(Exception e){

e.printStackTrace();
}
}
}