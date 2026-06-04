
package com.sibs.servlet;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;

import com.sibs.socket.SupportChatSocket;
import com.sibs.util.DBConnection;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

@WebServlet("/CreateReplacementServlet")

public class CreateReplacementServlet
extends HttpServlet{

@Override

protected void doPost(

HttpServletRequest request,

HttpServletResponse response)

throws ServletException, IOException{

try{

/* GET VALUES */

int billId = Integer.parseInt(

request.getParameter(
"bill_id"
)
);

int ticketId = Integer.parseInt(

request.getParameter(
"ticket_id"
)
);

String wrongItem =

request.getParameter(
"wrong_item"
);

String correctItem =

request.getParameter(
"correct_item"
);

int deliveryBoyId =

Integer.parseInt(

request.getParameter(
"delivery_boy_id"
)
);

Connection con =
DBConnection.getConnection();

/* INSERT REPLACEMENT */

PreparedStatement ps =
con.prepareStatement(

"INSERT INTO replacement_requests(" +

"bill_id," +
"ticket_id," +
"wrong_item," +
"correct_item," +
"delivery_boy_id" +

") VALUES(?,?,?,?,?)"
);

ps.setInt(1, billId);

ps.setInt(2, ticketId);

ps.setString(3, wrongItem);

ps.setString(4, correctItem);

ps.setInt(5, deliveryBoyId);

ps.executeUpdate();

/* UPDATE SUPPORT TICKET */

PreparedStatement ps2 =
con.prepareStatement(

"UPDATE support_tickets " +

"SET status='REPLACEMENT_CREATED' " +

"WHERE id=?"
);

ps2.setInt(1, ticketId);

ps2.executeUpdate();

/* UPDATE BILL */

PreparedStatement ps3 =
con.prepareStatement(

"UPDATE bills " +

"SET delivery_boy_id=?," +

"status='REPLACEMENT_OUT_FOR_DELIVERY' " +

"WHERE bill_id=?"
);

ps3.setInt(1, deliveryBoyId);

ps3.setInt(2, billId);

ps3.executeUpdate();

/* SEND LIVE MESSAGE TO CUSTOMER */

SupportChatSocket.broadcastSystemMessage(

String.valueOf(billId),

"🔁 Replacement order created successfully. " +

"Correct item will be delivered shortly."

);

/* CLOSE */

ps.close();
ps2.close();
ps3.close();
con.close();

/* REDIRECT */

response.sendRedirect(

"staffSupport.html?order_id="

+ billId

);

}catch(Exception e){

e.printStackTrace();

response.getWriter().write(

"ERROR : "

+ e.getMessage()

);
}
}
}

