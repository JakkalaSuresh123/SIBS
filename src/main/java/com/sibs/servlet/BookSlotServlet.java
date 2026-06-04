package com.sibs.servlet;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;

import com.sibs.util.DBConnection;

@WebServlet("/bookSlot")
public class BookSlotServlet
extends HttpServlet {

protected void doGet(
HttpServletRequest request,
HttpServletResponse response)

throws ServletException,
IOException {

try{

int deliveryBoyId =

Integer.parseInt(
request.getParameter(
"deliveryBoyId"
));

String slotDate =
request.getParameter(
"date"
);

String start =
request.getParameter(
"start"
);

String end =
request.getParameter(
"end"
);

Connection con =
DBConnection.getConnection();

PreparedStatement ps =
con.prepareStatement(

"INSERT INTO delivery_slots " +
"(delivery_boy_id,slot_date,slot_start,slot_end,status,slot_start_time) " +
"VALUES(?,?,?,?,?,NULL)"

);

ps.setInt(1,deliveryBoyId);

ps.setString(2,slotDate);

ps.setString(3,start);

ps.setString(4,end);

ps.setString(5,"BOOKED");

ps.executeUpdate();

response.getWriter().println(
"SUCCESS");

}catch(Exception e){

e.printStackTrace();

response.getWriter().println(
"FAILED");e.printStackTrace();

response.getWriter().println(
e.getMessage()
);
}
}
}