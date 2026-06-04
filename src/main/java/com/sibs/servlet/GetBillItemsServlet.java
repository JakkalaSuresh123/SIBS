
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

@WebServlet("/GetBillItemsServlet")

public class GetBillItemsServlet
extends HttpServlet{

protected void doGet(

HttpServletRequest request,

HttpServletResponse response)

throws IOException{

response.setContentType(
"text/html"
);

try{

int billId = Integer.parseInt(

request.getParameter(
"bill_id"
)
);

Connection con =
DBConnection.getConnection();

/* FETCH PRODUCT NAMES */

PreparedStatement ps =
con.prepareStatement(

"SELECT p.product_name " +

"FROM bill_items bi " +

"JOIN products p " +

"ON bi.product_id = p.id " +

"WHERE bi.bill_id=?"
);

ps.setInt(1, billId);

ResultSet rs =
ps.executeQuery();

StringBuilder html =
new StringBuilder();

while(rs.next()){

html.append(

"<div style='padding:10px;" +

"background:#f8fafc;" +

"border-radius:10px;" +

"margin-bottom:8px;" +

"border:1px solid #e2e8f0;" +

"font-weight:600;'>"

+

"📦 "

+

rs.getString("product_name")

+

"</div>"
);
}

/* NO ITEMS */

if(html.length() == 0){

html.append(

"<div style='padding:10px;" +

"background:#fef2f2;" +

"border-radius:10px;" +

"color:#dc2626;" +

"font-weight:bold;'>"

+

"❌ No items found"

+

"</div>"
);
}

response.getWriter()
.write(html.toString());

rs.close();
ps.close();
con.close();

}catch(Exception e){

e.printStackTrace();

response.getWriter()
.write(

"<div style='color:red;font-weight:bold;'>"

+

"ERROR : "

+

e.getMessage()

+

"</div>"
);
}
}
}

