<%@ page import="java.sql.*" %>
<%@ page import="com.sibs.util.DBConnection" %>
<%@ page import="com.sibs.model.DeliveryBoy" %>

<%

int billId =

Integer.parseInt(
request.getParameter(
"billId"));

String reason =
request.getParameter(
"reason");

DeliveryBoy d =

(DeliveryBoy)
session.getAttribute(
"delivery");

Connection con =
DBConnection.getConnection();

/* UPDATE BILL */

String sql =

"UPDATE bills SET " +

"status='REJECTED', " +

"reject_reason=? " +

"WHERE bill_id=?";

PreparedStatement ps =
con.prepareStatement(sql);

ps.setString(1,reason);

ps.setInt(2,billId);

ps.executeUpdate();

/* MAKE DELIVERY BOY ONLINE */

String sql2 =

"UPDATE delivery_boys SET " +

"availability_status='ONLINE' " +

"WHERE id=?";

PreparedStatement ps2 =
con.prepareStatement(sql2);

ps2.setInt(1,d.getId());

ps2.executeUpdate();

response.sendRedirect(
"deliveryDashboard.jsp");

%>