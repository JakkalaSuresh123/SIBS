package com.sibs.servlet;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;

import com.sibs.model.DeliveryBoy;
import com.sibs.util.DBConnection;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

@WebServlet("/GetAssignedOrdersServlet")

public class GetAssignedOrdersServlet
extends HttpServlet{

protected void doGet(

HttpServletRequest request,

HttpServletResponse response)

throws ServletException, IOException{

try{

DeliveryBoy boy =

(DeliveryBoy)

request.getSession()
.getAttribute("deliveryBoy");

if(boy == null){

response.sendRedirect(
"deliveryLogin.jsp"
);

return;
}

int deliveryBoyId =
boy.getId();

Connection con =
DBConnection.getConnection();

PreparedStatement ps =
con.prepareStatement(

"SELECT * FROM bills " +

"WHERE delivery_boy_id=? " +

"AND status='Out For Delivery' " +

"ORDER BY bill_id DESC"
);

ps.setInt(1,deliveryBoyId);

ResultSet rs =
ps.executeQuery();

request.setAttribute(
"orders",
rs
);

request.getRequestDispatcher(

"deliveryDashboard.jsp"

).forward(request,response);

}catch(Exception e){

e.printStackTrace();
}
}
}