package com.sibs.servlet;

import java.io.IOException;

import com.sibs.dao.BillDAO;
import com.sibs.dao.NotificationDAO;
import com.sibs.model.Bill;

import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

@WebServlet("/refundOrder")
public class RefundOrderServlet extends HttpServlet {

    protected void doPost(HttpServletRequest request,
                          HttpServletResponse response)
            throws IOException {

        try {

            int billId =
                    Integer.parseInt(
                            request.getParameter("billId"));

            BillDAO dao =
                    new BillDAO();

            Bill bill =
                    dao.getBillById(billId);

            if (bill == null) {

                response.sendRedirect(
                        "refundPage.jsp?billId="
                        + billId
                        + "&msg=notfound");

                return;
            }

            double refundAmount =
                    bill.getPaidAmount() > 0
                    ? bill.getPaidAmount()
                    : bill.getTotalAmount();

            dao.updateRefundAmount(
                    billId,
                    refundAmount);

            dao.updateOrderStatus(
                    billId,
                    "REFUNDED");

            NotificationDAO ndao =
                    new NotificationDAO();

            ndao.addNotification(

                    bill.getCustomerId(),

                    "Refund successful for Order #"
                    + billId
                    + " Amount ₹"
                    + refundAmount
            );

            response.sendRedirect(

                    request.getContextPath()
                    + "/refundSuccess.jsp?billId="
                    + billId

            );

        } catch (Exception e) {

            e.printStackTrace();

            response.sendRedirect(
                    "refundPage.jsp?msg=error");
        }
    }
}