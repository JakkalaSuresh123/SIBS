package com.sibs.servlet;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;

import com.sibs.dao.DeliveryBoyDAO;
import com.sibs.model.DeliveryBoy;
import com.sibs.util.DBConnection;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

@WebServlet("/changeAvailability")

public class ChangeAvailabilityServlet
extends HttpServlet{

protected void doGet(

HttpServletRequest request,

HttpServletResponse response)

throws ServletException,
IOException{

HttpSession session =
request.getSession();

DeliveryBoy d =

(DeliveryBoy)

session.getAttribute(
"delivery");

if(d == null){

response.sendRedirect(
"deliveryLogin.jsp");

return;
}

String status =

request.getParameter(
"status");

DeliveryBoyDAO dao =
new DeliveryBoyDAO();

dao.updateAvailability(
d.getId(),
status);


// 🔔 NOTIFICATION INSERT

try{

Connection notifyCon =
DBConnection.getConnection();

PreparedStatement notifyPs =
notifyCon.prepareStatement(

"INSERT INTO notifications(user_id,message,is_read) VALUES(?,?,0)"

);

notifyPs.setInt(1,1);

String msg = "";

if("ONLINE".equalsIgnoreCase(status)){

msg = "🟢 Delivery Partner " +

d.getName() +

" is ONLINE";

}
else if("OFFLINE".equalsIgnoreCase(status)){

msg = "🔴 Delivery Partner " +

d.getName() +

" is OFFLINE";

}
else if("BREAK".equalsIgnoreCase(status)){

msg = "☕ Delivery Partner " +

d.getName() +

" is on BREAK";

}

notifyPs.setString(2,msg);

notifyPs.executeUpdate();

}catch(Exception e){

e.printStackTrace();
}

response.sendRedirect(
"deliveryDashboard.jsp");
}
}