package com.sibs.servlet;

import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;

import com.sibs.util.DBConnection;

@WebServlet("/cancelSlot")
public class CancelSlotServlet
extends HttpServlet {

protected void doGet(
HttpServletRequest request,
HttpServletResponse response)

throws IOException {

try{

int deliveryBoyId =

Integer.parseInt(
request.getParameter(
"deliveryBoyId"
));

String date =
request.getParameter(
"date"
);

String start =
request.getParameter(
"start"
);

Connection con =
DBConnection.getConnection();

PreparedStatement ps =

con.prepareStatement(

"UPDATE delivery_slots " +

"SET status='CANCELLED' " +

"WHERE delivery_boy_id=? " +

"AND slot_date=? " +

"AND slot_start=?"

);

ps.setInt(1, deliveryBoyId);

ps.setString(2, date);

ps.setString(3, start);

int rows =
ps.executeUpdate();

if(rows > 0){

response.getWriter().println(
"Slot Cancelled"
);

}
else{

response.getWriter().println(
"No Slot Found"
);

}

}catch(Exception e){

e.printStackTrace();

response.getWriter().println(
"Cancel Failed"
);

}

}

}