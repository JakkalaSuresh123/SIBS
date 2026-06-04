package com.sibs.servlet;

import java.io.IOException;

import com.sibs.dao.BillDAO;

import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

@WebServlet("/cancelFailedOrder")
public class CancelFailedOrderServlet extends HttpServlet {

    protected void doPost(HttpServletRequest request,
                          HttpServletResponse response)
            throws IOException {

        try {

            int billId =
                Integer.parseInt(
                    request.getParameter("billId")
                );

            BillDAO dao = new BillDAO();

            dao.updateOrderStatus(
                billId,
                "CANCELLED"
            );
            
            dao.updateCancelType(
            	    billId,
            	    "FAILED"
            	);

            response.sendRedirect(
                request.getContextPath()
                + "/staffTotalBills.jsp"
            );

        } catch(Exception e) {

            e.printStackTrace();

            response.sendRedirect(
                request.getContextPath()
                + "/staffTotalBills.jsp"
            );
        }
    }
}