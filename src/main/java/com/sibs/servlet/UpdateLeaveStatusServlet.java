package com.sibs.servlet;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import com.sibs.util.DBConnection;
import com.sibs.util.EmailUtil; // నీ మెయిల్ యుటిలిటీ క్లాస్ ఇంపోర్ట్

@WebServlet("/UpdateLeaveStatusServlet")
public class UpdateLeaveStatusServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    protected void doGet(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        HttpSession session = request.getSession(false);
        // కేవలం అడ్మిన్ మాత్రమే లీవ్స్ అప్రూవ్/రిజెక్ట్ చేయాలి కాబట్టి చెక్ చేస్తున్నాం
        if (session == null || session.getAttribute("user") == null) {
            response.sendRedirect("login.jsp");
            return;
        }

        String leaveId = request.getParameter("id");
        String status = request.getParameter("status"); // APPROVED లేదా REJECTED వస్తుంది
        String adminReason = request.getParameter("adminReason"); // 👈 జేఎస్ పాపప్ నుండి వచ్చే రీజన్

        if (leaveId != null && status != null) {
            try {
                Connection con = DBConnection.getConnection();
                
                // 1. మెయిల్ పంపడానికి స్టాఫ్ యొక్క ఇమెయిల్, పేరు, లీవ్ డేట్స్ డేటాబేస్ నుండి తెచ్చుకోవడం
                String staffEmail = null;
                String staffName = null;
                String startDate = null;
                String endDate = null;
                
                PreparedStatement psInfo = con.prepareStatement(
                    "SELECT u.email, u.username, sl.start_date, sl.end_date " +
                    "FROM staff_leaves sl " +
                    "JOIN users u ON sl.staff_id = u.id " +
                    "WHERE sl.id = ?"
                );
                psInfo.setInt(1, Integer.parseInt(leaveId));
                ResultSet rsInfo = psInfo.executeQuery();
                
                if (rsInfo.next()) {
                    staffEmail = rsInfo.getString("email");
                    staffName = rsInfo.getString("username");
                    startDate = rsInfo.getString("start_date");
                    endDate = rsInfo.getString("end_date");
                }
                rsInfo.close();
                psInfo.close();

                // 2. లీవ్ టేబుల్‌లో స్టేటస్‌ను మరియు అడ్మిన్ రీజన్‌ను అప్‌డేట్ చేసే క్వెరీ
                PreparedStatement ps = con.prepareStatement(
                    "UPDATE staff_leaves SET status = ?, admin_reason = ? WHERE id = ?"
                );
                ps.setString(1, status);
                ps.setString(2, adminReason); // APPROVED అయితే ఆటోమేటిక్‌గా null వెళ్తుంది, REJECTED అయితే కారణం సేవ్ అవుతుంది
                ps.setInt(3, Integer.parseInt(leaveId));
                
                int rowsUpdated = ps.executeUpdate();
                ps.close();
                
                // 3. డేటాబేస్ అప్‌డేట్ సక్సెస్ అయి, స్టాఫ్ మెయిల్ ఐడీ ఉంటే మెయిల్ సెండ్ చేయడం
                if (rowsUpdated > 0 && staffEmail != null && !staffEmail.trim().isEmpty()) {
                    
                    String subject = "SIBS - Leave Application Status: " + status;
                    
                    // బేసిక్ మెయిల్ బాడీ టెంప్లేట్
                    String body = "Dear " + staffName + ",\n\n" +
                                  "Your leave request for the dates from " + startDate + " to " + endDate + " " +
                                  "has been " + status.toUpperCase() + " by the Administrator.\n";
                    
                    // ఒకవేళ లీవ్ రిజెక్ట్ అయి అడ్మిన్ రీజన్ పంపించి ఉంటే, దాన్ని మెయిల్‌లో యాడ్ చేస్తున్నాం
                    if ("REJECTED".equals(status) && adminReason != null && !adminReason.trim().isEmpty()) {
                        body += "Reason for Rejection: " + adminReason + "\n";
                    }
                    
                    body += "\nLog in to the SIBS Portal to view your dynamic Leave History.\n\n" +
                            "Best Regards,\n" +
                            "SIBS Admin Management";

                    // నువ్వు ఆల్రెడీ రాసి ఉంచిన మెయిల్ ప్రాసెస్ మెథడ్ ని ఇక్కడ రన్ చేస్తున్నాం
                    EmailUtil.sendEmail(staffEmail, subject, body);
                }
                
                // అప్‌డేట్ అయిపోయాక మళ్ళీ అడ్మిన్ డ్యాష్‌బోర్డ్‌కే రిటర్న్ వెళ్ళిపోతుంది
                response.sendRedirect("dashboard?update=success");
                return;
                
            } catch (Exception e) {
                e.printStackTrace();
            }
        }
        
        response.sendRedirect("dashboard?update=failed");
    }
}