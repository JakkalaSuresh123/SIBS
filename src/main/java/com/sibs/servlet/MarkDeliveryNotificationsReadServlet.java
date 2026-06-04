package com.sibs.servlet;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;

import com.sibs.model.DeliveryBoy;
import com.sibs.util.DBConnection;

import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

@WebServlet("/markDeliveryNotificationsRead")

public class MarkDeliveryNotificationsReadServlet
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

Connection con =
DBConnection.getConnection();

PreparedStatement ps =
con.prepareStatement(

"UPDATE notifications " +

"SET is_read=1 " +

"WHERE user_id=?"

);

ps.setInt(1,d.getId());

ps.executeUpdate();

response.getWriter()
.print("success");

}catch(Exception e){

e.printStackTrace();

}

}
}