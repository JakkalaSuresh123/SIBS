<%@ page language="java" contentType="text/plain; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*, com.sibs.util.DBConnection" %>
<%
String ticketId = request.getParameter("ticketId");
String responseText = request.getParameter("response");
try {
    Connection con = DBConnection.getConnection();
    PreparedStatement ps = con.prepareStatement(
        "UPDATE sibs_tickets SET staff_response=?, ticket_status='RESOLVED' WHERE ticket_id=?"
    );
    ps.setString(1, responseText);
    ps.setInt(2, Integer.parseInt(ticketId));
    ps.executeUpdate();
    con.close();
    out.print("SUCCESS");
} catch(Exception e) { out.print("ERROR:" + e.getMessage()); }
%>