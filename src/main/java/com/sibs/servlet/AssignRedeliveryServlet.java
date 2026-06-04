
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

@WebServlet("/AssignRedeliveryServlet")

public class AssignRedeliveryServlet
extends HttpServlet{

@Override

protected void doPost(

HttpServletRequest request,

HttpServletResponse response)

throws ServletException, IOException{

response.setContentType(
"text/plain"
);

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

int deliveryBoyId = Integer.parseInt(

request.getParameter(
"delivery_boy_id"
)
);

System.out.println(
"BILL ID = " + billId
);

System.out.println(
"TICKET ID = " + ticketId
);

System.out.println(
"DELIVERY BOY ID = " + deliveryBoyId
);

/* DB CONNECTION */

Connection con =
DBConnection.getConnection();

/* UPDATE BILL */

PreparedStatement ps1 =
con.prepareStatement(

"UPDATE bills " +

"SET delivery_boy_id=?," +

"status='Out For Delivery' " +

"WHERE bill_id=?"
);

ps1.setInt(1, deliveryBoyId);

ps1.setInt(2, billId);

int rows1 =
ps1.executeUpdate();

System.out.println(
"UPDATED BILL ROWS = " + rows1
);

/* UPDATE SUPPORT TICKET */

PreparedStatement ps2 =
con.prepareStatement(

"UPDATE support_tickets " +

"SET status='IN PROGRESS' " +

"WHERE id=?"
);

ps2.setInt(1, ticketId);

ps2.executeUpdate();

/* CLOSE */

ps1.close();
ps2.close();
con.close();

/* RESPONSE */

if(rows1 > 0){

response.getWriter()
.write("SUCCESS");

}else{

response.getWriter()
.write("FAILED");
}

}catch(Exception e){

e.printStackTrace();

response.getWriter()
.write(
e.getMessage()
);
}
}
}

