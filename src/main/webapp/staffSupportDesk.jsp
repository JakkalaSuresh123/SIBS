<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*, com.sibs.util.DBConnection" %>
<!DOCTYPE html>
<html>
<head>
<title>SIBS - Staff Resolution Command Desk</title>
<style>
    body { font-family: 'Segoe UI', sans-serif; background: #f8fafc; padding: 30px; margin:0; }
    .header { background: #0f172a; color: white; padding: 20px 30px; border-radius: 12px; margin-bottom: 25px; }
    .grid { display: grid; grid-template-columns: repeat(auto-fill, minmax(340px, 1fr)); gap: 20px; }
    .ticket-card { background: white; padding: 20px; border-radius: 16px; border: 1px solid #e2e8f0; box-shadow: 0 4px 6px -1px rgba(0,0,0,0.05); }
    .badge { display: inline-block; padding: 4px 10px; font-size: 11px; font-weight: 700; border-radius: 8px; text-transform: uppercase; }
    .badge.open { background: #fee2e2; color: #ef4444; }
    .badge.choice { background: #e0f2fe; color: #0369a1; }
    .action-input { width: 100%; padding: 10px; border-radius: 8px; border: 1px solid #cbd5e1; margin: 12px 0; outline: none; }
    .btn { width: 100%; padding: 10px; border: none; border-radius: 8px; color: white; font-weight: bold; cursor: pointer; transition: 0.2s; }
    .btn.resolve { background: #10b981; } .btn.resolve:hover { background: #059669; }
</style>
<script>
    function resolveTicket(ticketId) {
        let msg = document.getElementById("resp_" + ticketId).value;
        if(!msg.trim()) { alert("Please type resolution diagnostics first!"); return; }
        
        fetch("updateTicketStaff.jsp?ticketId=" + ticketId + "&response=" + encodeURIComponent(msg))
        .then(res => res.text())
        .then(data => {
            if(data.trim() === "SUCCESS") { location.reload(); }
            else { alert("Registry synchronization failed: " + data); }
        });
    }
    // Auto refresh every 5 seconds to get real-time incoming customer requests
    setInterval(() => { location.reload(); }, 5000);
</script>
</head>
<body>
<div class="header">
    <h2>SIBS Operations Control Center</h2>
    <p>Live Queue System Tracking Pipeline</p>
</div>

<div class="grid">
    <%
    try {
        Connection con = DBConnection.getConnection();
        Statement st = con.createStatement();
        ResultSet rs = st.executeQuery("SELECT * FROM sibs_tickets WHERE ticket_status='OPEN' ORDER BY ticket_id DESC");
        boolean hasTickets = false;
        while(rs.next()){
            hasTickets = true;
    %>
        <div class="ticket-card">
            <div style="display:flex; justify-content:space-between; align-items:center;">
                <h3>Ticket #<%=rs.getInt("ticket_id")%></h3>
                <span class="badge open"><%=rs.getString("ticket_status")%></span>
            </div>
            <hr style="border:0; border-top:1px solid #f1f5f9; margin:10px 0;">
            <p><strong>Order Reference:</strong> #<%=rs.getInt("order_id")%></p>
            <p><strong>Category:</strong> <%=rs.getString("issue_category")%></p>
            <p><strong>Specific Issue:</strong> <%=rs.getString("specific_issue")%></p>
            <p><strong>Customer Wanted Action:</strong> <span class="badge choice"><%=rs.getString("customer_choice")%></span></p>
            
            <input type="text" id="resp_<%=rs.getInt("ticket_id")%>" class="action-input" placeholder="Type resolution or system confirmation note...">
            <button class="btn resolve" onclick="resolveTicket(<%=rs.getInt("ticket_id")%>)">Confirm & Close Ticket</button>
        </div>
    <%
        }
        if(!hasTickets) {
            out.print("<h3 style='color:#64748b;'>No unresolved system requests pending in queue. Clear!</h3>");
        }
        con.close();
    } catch(Exception e) { out.print("Error execution trace: " + e.getMessage()); }
    %>
</div>
</body>
</html>