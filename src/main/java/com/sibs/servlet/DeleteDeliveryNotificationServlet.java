package com.sibs.servlet;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;

import com.sibs.model.DeliveryBoy;
import com.sibs.util.DBConnection;

import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

@WebServlet("/DeleteDeliveryNotificationServlet")

public class DeleteDeliveryNotificationServlet
extends HttpServlet{

@Override
protected void doGet(

HttpServletRequest request,

HttpServletResponse response)

throws IOException{

try{

HttpSession session =
request.getSession(false);

DeliveryBoy d =
(DeliveryBoy)
session.getAttribute(
"delivery"
);

int id = Integer.parseInt(
request.getParameter("id")
);

Connection con =
DBConnection.getConnection();

PreparedStatement ps =
con.prepareStatement(

"DELETE FROM notifications " +

"WHERE id=? AND user_id=?"

);

ps.setInt(1,id);

ps.setInt(2,d.getId());

ps.executeUpdate();

response.getWriter()
.print("success");

}catch(Exception e){

e.printStackTrace();

response.getWriter()
.print("failed");

}

}
}