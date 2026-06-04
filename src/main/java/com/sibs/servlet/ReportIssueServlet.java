package com.sibs.servlet;

import java.io.IOException;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import com.sibs.dao.DeliveryBoyDAO;

@WebServlet("/ReportIssueServlet")
public class ReportIssueServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;

    protected void doPost(

    HttpServletRequest request,
    HttpServletResponse response

    )

    throws ServletException, IOException {

        HttpSession session =
        request.getSession();

        try {

            String staffIdStr =
            request.getParameter(
            "staff_id"
            );

            String billIdStr =
            request.getParameter(
            "bill_id"
            );

            String issueType =
            request.getParameter(
            "issue_type"
            );

            String description =
            request.getParameter(
            "description"
            );

            /* VALIDATION */

            if(

            staffIdStr == null
            ||
            billIdStr == null
            ||
            issueType == null

            ){

                session.setAttribute(

                "errorMsg",
                "Missing required data"

                );

                response.sendRedirect(
                "deliveryDashboard.jsp"
                );

                return;
            }

            /* EMPTY DESCRIPTION */

            if(

            description == null
            ||
            description.trim().equals("")

            ){

                description =
                issueType;
            }

            int staffId =
            Integer.parseInt(
            staffIdStr
            );

            int billId =
            Integer.parseInt(
            billIdStr
            );

            DeliveryBoyDAO dao =
            new DeliveryBoyDAO();

            boolean isSuccess =

            dao.reportIssue(

            staffId,
            billId,
            issueType,
            description

            );

            if(isSuccess){
            	
            	/* 🔔 STAFF SUPPORT NOTIFICATION */

            	java.sql.Connection con =

            	com.sibs.util.DBConnection
            	.getConnection();

            	java.sql.PreparedStatement ps =

            	con.prepareStatement(

            	"INSERT INTO notifications " +

            	"(user_id,message,is_read) " +

            	"VALUES(?,?,0)"

            	);

            	ps.setInt(
            	1,
            	0
            	);

            	ps.setString(
            	2,

            	"🎫 Delivery Partner raised support ticket for order #" +

            	billId

            	);

            	ps.executeUpdate();

            	ps.close();
            	con.close();

                session.setAttribute(

                "succMsg",

                "Support ticket raised successfully!"

                );

            }else{

                session.setAttribute(

                "errorMsg",

                "Failed to raise support ticket"

                );
            }

        }catch(Exception e){

            e.printStackTrace();

            session.setAttribute(

            "errorMsg",

            "Error: " + e.getMessage()

            );
        }

        response.sendRedirect(
        "deliveryDashboard.jsp"
        );
    }
}