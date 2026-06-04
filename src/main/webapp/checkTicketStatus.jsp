<%@ page language="java" contentType="application/json; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*, com.sibs.util.DBConnection" %>
<%
String ticketId = request.getParameter("ticketId");
if(ticketId == null || ticketId.isEmpty()) {
    out.print("{\"status\":\"ERROR\"}");
    return;
}

try {
    Connection con = DBConnection.getConnection();
    PreparedStatement ps = con.prepareStatement(
        "SELECT ticket_status, customer_choice, staff_response FROM sibs_tickets WHERE ticket_id=?"
    );
    ps.setInt(1, Integer.parseInt(ticketId));
    ResultSet rs = ps.executeQuery();
    
    if(rs.next()) {
        String status = rs.getString("ticket_status");
        String choice = rs.getString("customer_choice");
        String responseText = rs.getString("staff_response");
        if(responseText == null) responseText = "Our operations crew is diagnosing the terminal logs...";
        
        // Escape quotes securely
        responseText = responseText.replace("\"", "\\\"");
        
        out.print("{");
        out.print("\"status\":\"" + status + "\",");
        out.print("\"choice\":\"" + choice + "\",");
        out.print("\"response\":\"" + responseText + "\"");
        out.print("}");
    } else {
        out.print("{\"status\":\"NOT_FOUND\"}");
    }
    con.close();
} catch(Exception e) {
    out.print("{\"status\":\"SERVER_ERROR\"}");
}
%>