package com.sibs.servlet;

import jakarta.servlet.RequestDispatcher;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.util.List;

import com.sibs.dao.BillDAO;
import com.sibs.model.Bill;

@WebServlet("/RefundedOrdersServlet")
public class RefundedOrdersServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        try {

            // 🔥 DAO object
            BillDAO dao = new BillDAO();

            // 🔥 Fetch refunded orders
            List<Bill> list = dao.getBillsByStatus("REFUNDED");

            // 🔥 Send to JSP
            request.setAttribute("list", list);

            // 🔥 Forward to page
            RequestDispatcher rd = request.getRequestDispatcher("refundedOrders.jsp");
            rd.forward(request, response);

        } catch (Exception e) {

            e.printStackTrace();

            response.getWriter().println("Error loading refunded orders");
        }
    }
}