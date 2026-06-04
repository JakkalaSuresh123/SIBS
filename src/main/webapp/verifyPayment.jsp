<%@ page import="java.sql.*" %>
<%@ page import="com.sibs.model.*" %>
<%@ page import="com.sibs.util.DBConnection" %>

<%

DeliveryBoy d =
(DeliveryBoy)session.getAttribute("delivery");

if(d == null){

    response.sendRedirect(
    "deliveryLogin.jsp");

    return;
}

String paymentId =
request.getParameter("payment_id");

double amount =
Double.parseDouble(
request.getParameter("amount"));

try{

    Connection con =
    DBConnection.getConnection();

    /* INSERT SETTLEMENT */

    String sql =
    "insert into settlements(delivery_boy_id,amount,payment_id,date) values(?,?,?,now())";

    PreparedStatement ps =
    con.prepareStatement(sql);

    ps.setInt(1,d.getId());
    ps.setDouble(2,amount);
    ps.setString(3,paymentId);

    ps.executeUpdate();

    /* ONLINE AGAIN */

    String sql2 =
    "update delivery_boys set availability_status='ONLINE',status='ACTIVE' where id=?";

    PreparedStatement ps2 =
    con.prepareStatement(sql2);

    ps2.setInt(1,d.getId());

    ps2.executeUpdate();

    /* REDIRECT */

    response.sendRedirect(
    "deliveryDashboard.jsp?payment=success");

}catch(Exception e){

    response.sendRedirect(
    "deliveryDashboard.jsp?payment=failed");
}

%>