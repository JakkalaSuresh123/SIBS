<%@ page language="java" contentType="text/plain; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*, com.sibs.util.DBConnection, com.sibs.model.Customer" %>
<%
Customer customer = (Customer) session.getAttribute("customer");
if(customer == null) {
    out.print("AUTH_ERROR");
    return;
}

String orderId = request.getParameter("orderId");
String category = request.getParameter("category");
String subIssue = request.getParameter("subIssue");
String choice = request.getParameter("choice");

if(orderId == null || category == null) {
    out.print("INVALID_DATA");
    return;
}

try {
    Connection con = DBConnection.getConnection();
    
    // Check if open ticket exists to prevent duplicate polling matrix
    PreparedStatement check = con.prepareStatement(
        "SELECT ticket_id FROM sibs_tickets WHERE order_id=? AND ticket_status='OPEN'"
    );
    check.setInt(1, Integer.parseInt(orderId));
    ResultSet rs = check.executeQuery();
    
    if(rs.next()) {
        // Update choice criteria parameters if changing live
        int ticketId = rs.getInt("ticket_id");
        PreparedStatement update = con.prepareStatement(
            "UPDATE sibs_tickets SET issue_category=?, specific_issue=?, customer_choice=? WHERE ticket_id=?"
        );
        update.setString(1, category);
        update.setString(2, subIssue);
        update.setString(3, choice);
        update.setInt(4, ticketId);
        update.executeUpdate();
        out.print("TICKET_UPDATED:" + ticketId);
    } else {
        // Insert new structural live event registry
        PreparedStatement insert = con.prepareStatement(
            "INSERT INTO sibs_tickets (order_id, customer_id, issue_category, specific_issue, customer_choice) VALUES (?, ?, ?, ?, ?)",
            Statement.RETURN_GENERATED_KEYS
        );
        insert.setInt(1, Integer.parseInt(orderId));
        insert.setInt(2, customer.getCustomerId());
        insert.setString(3, category);
        insert.setString(4, subIssue);
        insert.setString(5, choice);
        insert.executeUpdate();
        
        ResultSet keys = insert.getGeneratedKeys();
        if(keys.next()) {
            out.print("TICKET_CREATED:" + keys.getInt(1));
        } else {
            out.print("SUCCESS");
        }
    }
    con.close();
} catch(Exception e) {
    e.printStackTrace();
    out.print("SERVER_ERROR:" + e.getMessage());
}
%>