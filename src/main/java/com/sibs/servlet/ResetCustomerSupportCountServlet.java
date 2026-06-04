package com.sibs.servlet;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;

import com.sibs.util.DBConnection;

import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

@WebServlet("/ResetCustomerSupportCountServlet")

public class ResetCustomerSupportCountServlet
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

"UPDATE sibs_tickets " +

"SET seen_by_staff='YES' " +

"WHERE ticket_status='OPEN'"
);

ps.executeUpdate();

ps.close();
con.close();

}catch(Exception e){

e.printStackTrace();
}
}
}