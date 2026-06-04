package com.sibs.servlet;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

import java.io.IOException;

import com.sibs.dao.DeliveryBoyDAO;
import com.sibs.dao.NotificationDAO;
import com.sibs.dao.BillDAO;
import com.sibs.model.Bill;

@WebServlet("/updateDeliveryStatus")
public class UpdateDeliveryStatusServlet extends HttpServlet {

    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);

        // 🔒 session check
        if(session == null || session.getAttribute("delivery") == null){
            response.sendRedirect("deliveryLogin.jsp");
            return;
        }

        try {

            int billId = Integer.parseInt(request.getParameter("billId"));
            String status = request.getParameter("status");

            DeliveryBoyDAO dao = new DeliveryBoyDAO();

            // 🔥 update status
            dao.updateStatus(billId, status);
            
            /* 🔔 STAFF DELIVERY STATUS NOTIFICATION */

            if(

            "Out For Delivery".equalsIgnoreCase(status)

            ||

            "STARTED".equalsIgnoreCase(status)

            ){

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

            "🟢 Delivery Partner started delivery for order #" +

            billId

            );

            ps.executeUpdate();

            ps.close();
            con.close();
            
            /* 🔄 RE-DELIVERY NOTIFICATION */


            }
            /* 🔄 RE-DELIVERY NOTIFICATION */

            if(
            "REDELIVERY".equalsIgnoreCase(status)
            ){

            BillDAO bdao =
            new BillDAO();

            Bill bill =
            bdao.getBillById(
            billId
            );

            NotificationDAO ndao =
            new NotificationDAO();

            ndao.addNotification(

            bill.getDeliveryBoyId(),

            "🔄 Re-delivery assigned for Order #" +

            billId +

            ". Please attempt delivery again."

            );

            }
            /* ✅ DELIVERY COMPLETED NOTIFICATION */

            if(
            "DELIVERED".equalsIgnoreCase(status)
            ){

            BillDAO bdao =
            new BillDAO();

            Bill bill =
            bdao.getBillById(
            billId
            );

            NotificationDAO ndao =
            new NotificationDAO();

            ndao.addNotification(

            bill.getDeliveryBoyId(),

            "✅ Delivery completed successfully for Order #" +

            billId

            );

            }

            response.sendRedirect("deliveryDashboard.jsp");

        } catch (Exception e) {
            e.printStackTrace();
            response.getWriter().println("❌ Error updating delivery status");
        }
    }
}