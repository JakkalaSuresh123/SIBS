package com.sibs.servlet;

import jakarta.servlet.*;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

import java.io.IOException;
import java.util.List;

import com.sibs.dao.BillDAO;
import com.sibs.model.Bill;

@WebServlet("/RevenueServlet")
public class RevenueServlet extends HttpServlet {

    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        BillDAO dao = new BillDAO();

        // 🔥 Only delivered orders
        List<Bill> list = dao.getBillsByStatus("DELIVERED");

        double totalRevenue = dao.getTotalRevenue();

        request.setAttribute("list", list);
        request.setAttribute("revenue", totalRevenue);

        RequestDispatcher rd = request.getRequestDispatcher("revenue.jsp");
        rd.forward(request, response);
    }
}