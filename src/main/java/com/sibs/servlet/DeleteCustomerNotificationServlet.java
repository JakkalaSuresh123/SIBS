package com.sibs.servlet;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;

import com.sibs.model.Customer;
import com.sibs.util.DBConnection;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

@WebServlet("/DeleteCustomerNotificationServlet")

public class DeleteCustomerNotificationServlet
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

"WHERE id=? " +

"AND user_id=?"

);

){

HttpSession session =
request.getSession();

Customer customer =
(Customer)
session.getAttribute(
"customer"
);

int id =

Integer.parseInt(
request.getParameter("id")
);

ps.setInt(1,id);

ps.setInt(
2,
customer.getCustomerId()
);

ps.executeUpdate();

response.getWriter()
.print("success");

}catch(Exception e){

e.printStackTrace();
}

}
}