
package com.sibs.servlet;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;

import com.sibs.util.DBConnection;

import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

@WebServlet("/GetOnlineDeliveryBoysServlet")

public class GetOnlineDeliveryBoysServlet
extends HttpServlet{

@Override

protected void doGet(

HttpServletRequest request,

HttpServletResponse response)

throws IOException{

response.setContentType(
"application/json"
);

response.setCharacterEncoding(
"UTF-8"
);

StringBuilder json =
new StringBuilder();

json.append("[");

try{

Connection con =
DBConnection.getConnection();

PreparedStatement ps =
con.prepareStatement(

"SELECT id,name,availability_status " +

"FROM delivery_boys " +

"ORDER BY id DESC"
);

ResultSet rs =
ps.executeQuery();

boolean first = true;

while(rs.next()){

if(!first){

json.append(",");
}

json.append("{");

json.append("\"id\":\"")
.append(rs.getInt("id"))
.append("\",");

json.append("\"name\":\"")
.append(rs.getString("name"))
.append("\",");

json.append("\"status\":\"")
.append(rs.getString("availability_status"))
.append("\"");

json.append("}");

first = false;
}

rs.close();
ps.close();
con.close();

}catch(Exception e){

e.printStackTrace();
}

json.append("]");

response.getWriter()
.write(json.toString());
}
}
