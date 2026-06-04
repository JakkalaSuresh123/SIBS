package com.sibs.servlet;

import jakarta.servlet.*;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

import java.io.IOException;
import java.util.List;

import com.sibs.dao.BillDAO;
import com.sibs.model.Bill;

@WebServlet("/FailedOrdersServlet")
public class FailedOrdersServlet extends HttpServlet {

    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        BillDAO dao = new BillDAO();

        // 🔥 only FAILED orders
        List<Bill> list = dao.getBillsByStatus("FAILED");

        request.setAttribute("list", list);

        RequestDispatcher rd = request.getRequestDispatcher("failedOrders.jsp");
        rd.forward(request, response);
    }
}