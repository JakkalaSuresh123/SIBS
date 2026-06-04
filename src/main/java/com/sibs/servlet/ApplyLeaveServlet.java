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

// Tomcat 10+ వాడుతున్నారు కాబట్టి jakarta.servlet ఉపయోగించాలి
@WebServlet("/ApplyLeaveServlet")
public class ApplyLeaveServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        HttpSession session = request.getSession();
        String username = (String) session.getAttribute("username");

        if (username == null) {
            response.sendRedirect("login.jsp");
            return;
        }

        String startDate = request.getParameter("startDate");
        String endDate = request.getParameter("endDate");
        String reason = request.getParameter("reason");

        try {
            Connection con = DBConnection.getConnection();
            
            // 1. యూజర్ ఐడీ ని తెలుసుకోవడం
            int staffId = 0;
            PreparedStatement psUser = con.prepareStatement("SELECT id FROM users WHERE username = ?");
            psUser.setString(1, username);
            ResultSet rsUser = psUser.executeQuery();
            if (rsUser.next()) {
                staffId = rsUser.getInt("id");
            }

            if (staffId != 0) {
                // 2. లీవ్ రిక్వెస్ట్‌ను టేబుల్‌లోకి ఇన్సర్ట్ చేయడం
                // ఇక్కడ స్టేటస్ డిఫాల్ట్‌గా 'PENDING' గా సేవ్ అవుతుంది
                PreparedStatement psLeave = con.prepareStatement(
                    "INSERT INTO staff_leaves (staff_id, start_date, end_date, reason, status) VALUES (?, ?, ?, ?, 'PENDING')"
                );
                psLeave.setInt(1, staffId);
                psLeave.setString(2, startDate);
                psLeave.setString(3, endDate);
                psLeave.setString(4, reason);
                
                int rows = psLeave.executeUpdate();
                if (rows > 0) {
                    // సక్సెస్ అయ్యాక మళ్ళీ అదే డ్యాష్‌బోర్డ్ పేజీకి రీడైరెక్ట్ అవుతుంది
                    response.sendRedirect("staffDashboard.jsp?leaveStatus=success");
                    return;
                }
            }
            
            response.sendRedirect("staffDashboard.jsp?leaveStatus=failed");

        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect("staffDashboard.jsp?leaveStatus=error");
        }
    }
}