package com.sibs.servlet;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

import java.io.IOException;

import com.sibs.dao.BillDAO;
import com.sibs.dao.NotificationDAO;
import com.sibs.dao.CustomerDAO;
import com.sibs.model.Bill;
import com.sibs.util.EmailUtil;
import com.sibs.socket.SupportChatSocket;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;

import com.sibs.util.DBConnection;

@WebServlet("/cancelOrder")
public class CancelOrderServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;

    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        try {

            int billId = Integer.parseInt(request.getParameter("billId"));

            BillDAO dao = new BillDAO();
            Bill bill = dao.getBillById(billId);
            
            /* 🔄 RESTORE STOCK */

            Connection con =
            DBConnection.getConnection();

            PreparedStatement itemPs =
            con.prepareStatement(

            "SELECT product_id, quantity " +

            "FROM bill_items " +

            "WHERE bill_id=?"

            );

            itemPs.setInt(
            1,
            billId
            );

            ResultSet itemRs =
            itemPs.executeQuery();

            while(itemRs.next()){

            int productId =
            itemRs.getInt("product_id");

            int qty =
            itemRs.getInt("quantity");

            PreparedStatement stockPs =
            con.prepareStatement(

            "UPDATE products " +

            "SET quantity = quantity + ? " +

            "WHERE id=?"

            );

            stockPs.setInt(
            1,
            qty
            );

            stockPs.setInt(
            2,
            productId
            );

            stockPs.executeUpdate();

            stockPs.close();

            }

            itemRs.close();
            itemPs.close();
            con.close();

            String status = bill.getStatus();
            String paymentMethod = bill.getPaymentMethod();

            // 🔥 CASE 1: FAILED ORDER → NO REFUND
            if ("FAILED".equalsIgnoreCase(status)) {

                dao.updateOrderStatus(billId, "FAILED_CANCELLED");

                System.out.println("❌ Failed Order Cancelled (No Refund): " + billId);
            }

            // 🔥 CASE 2: CASH (COD) ORDER → NO REFUND
            else if ("CASH".equalsIgnoreCase(paymentMethod)) {

                dao.updateOrderStatus(billId, "CANCELLED");
                
                SupportChatSocket
                .broadcastSystemMessage(

                String.valueOf(billId),

                "❌ Your order has been cancelled"

                );

                // 🔔 Notification
                NotificationDAO ndao = new NotificationDAO();
                ndao.addNotification(
                        bill.getCustomerId(),
                        "Your order #" + billId + " has been cancelled (COD - No Refund)"
                );

                System.out.println("COD Order Cancelled (No Refund): " + billId);
            }

            // 🔥 CASE 3: ONLINE PAYMENT → REFUND
            else {

                double refundAmount = bill.getTotalAmount();

                dao.updateOrderStatus(billId, "CANCELLED");
                dao.updateRefundAmount(billId, refundAmount);

                // 🔔 Notification
                NotificationDAO ndao = new NotificationDAO();
                ndao.addNotification(
                        bill.getCustomerId(),
                        "Your order #" + billId +
                        " has been cancelled. Refund ₹" +
                        String.format("%.2f", refundAmount) +
                        " initiated"
                );

                // 📧 Email
                CustomerDAO cdao = new CustomerDAO();
                String email = cdao.getEmailById(bill.getCustomerId());

                String subject = "Refund Initiated - Order #" + billId;

                String body =
                        "Hello Customer,\n\n" +
                        "Your order #" + billId + " has been cancelled.\n" +
                        "Refund Amount: ₹" + String.format("%.2f", refundAmount) + "\n\n" +
                        "Amount will be credited within 3-5 working days.\n\n" +
                        "Thank you.";

                EmailUtil.sendEmail(email, subject, body);

                System.out.println("Refund Initiated for Order: " + billId);
            }

            // 🔁 Redirect
            response.sendRedirect(request.getContextPath() + "/staffTotalBills.jsp");

        } catch (Exception e) {

            e.printStackTrace();
            response.getWriter().println("Error while cancelling order");
        }
    }
}