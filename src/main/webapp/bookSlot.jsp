<%@ page import="java.sql.*" %>
<%@ page import="com.sibs.model.DeliveryBoy" %>
<%@ page import="com.sibs.dao.DeliveryBoyDAO" %>

<%

DeliveryBoy d =
(DeliveryBoy)session.getAttribute(
"delivery");

if(d == null){

response.sendRedirect(
"deliveryLogin.jsp");

return;
}

String start =
request.getParameter("start");

String end =
request.getParameter("end");

String date =
request.getParameter("date");

Connection con = null;

PreparedStatement ps = null;

try{

Class.forName(
"com.mysql.cj.jdbc.Driver");

con =
DriverManager.getConnection(

"jdbc:mysql://localhost:3306/billing_system",
"Lucky@2848",
"root"

);

/* SAVE SLOT */

ps =
con.prepareStatement(

"INSERT INTO delivery_slots(delivery_boy_id,slot_date,slot_start,slot_end,status) VALUES(?,?,?,?,?)"

);

ps.setInt(
1,
d.getId());

ps.setString(
2,
date);

ps.setString(
3,
start);

ps.setString(
4,
end);

ps.setString(
5,
"BOOKED");

ps.executeUpdate();

/* AUTO ONLINE */

DeliveryBoyDAO dao =
new DeliveryBoyDAO();

dao.updateAvailability(
d.getId(),
"ONLINE");

/* SUCCESS MESSAGE */

session.setAttribute(
"success",
"Slot Booked Successfully!");

response.sendRedirect(
"deliveryDashboard.jsp");

}catch(Exception e){

out.println(e);

}

%>