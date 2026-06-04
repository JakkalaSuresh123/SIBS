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

@WebServlet("/DeleteNotificationServlet")

public class DeleteNotificationServlet
extends HttpServlet{

@Override
protected void doGet(

HttpServletRequest request,

HttpServletResponse response)

throws ServletException,
IOException{

try(

Connection con =
DBConnection.getConnection();

PreparedStatement ps =
con.prepareStatement(

"DELETE FROM notifications " +

"WHERE id=?"

);

){

int id =

Integer.parseInt(
request.getParameter("id")
);

ps.setInt(1,id);

ps.executeUpdate();

}catch(Exception e){

e.printStackTrace();
}

response.sendRedirect(
"dashboard"
);

}
}