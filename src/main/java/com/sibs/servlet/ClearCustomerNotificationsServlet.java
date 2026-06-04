package com.sibs.servlet;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;

import com.sibs.model.Customer;
import com.sibs.util.DBConnection;

import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

@WebServlet("/clearCustomerNotifications")
public class ClearCustomerNotificationsServlet
extends HttpServlet{

protected void doGet(

HttpServletRequest request,

HttpServletResponse response)

throws IOException{

try{

HttpSession session =
request.getSession();

Customer customer =
(Customer)
session.getAttribute(
"customer"
);

Connection con =
DBConnection.getConnection();

PreparedStatement ps =
con.prepareStatement(

"DELETE FROM notifications " +

"WHERE user_id=?"

);

ps.setInt(
1,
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