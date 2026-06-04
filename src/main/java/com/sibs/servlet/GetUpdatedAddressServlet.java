package com.sibs.servlet;

import java.io.IOException;
import java.sql.*;

import com.sibs.util.DBConnection;

import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

@WebServlet("/GetUpdatedAddressServlet")

public class GetUpdatedAddressServlet
extends HttpServlet{

protected void doGet(

HttpServletRequest request,

HttpServletResponse response)

throws IOException{

try{

int billId = Integer.parseInt(
request.getParameter("bill_id")
);

Connection con =
DBConnection.getConnection();

PreparedStatement ps =
con.prepareStatement(

"SELECT address " +

"FROM bills " +

"WHERE bill_id=?"
);

ps.setInt(1,billId);

ResultSet rs =
ps.executeQuery();

if(rs.next()){

response.getWriter()
.write(

rs.getString("address")
);
}

rs.close();
ps.close();
con.close();

}catch(Exception e){

e.printStackTrace();
}
}
}