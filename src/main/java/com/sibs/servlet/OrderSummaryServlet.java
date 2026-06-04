package com.sibs.servlet;

import jakarta.servlet.RequestDispatcher;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.util.Map;

import com.sibs.dao.BillDAO;

@WebServlet("/OrderSummaryServlet")
public class OrderSummaryServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        try {

            // 🔥 DAO call
            BillDAO dao = new BillDAO();

            // 🔥 Get status-wise counts
            Map<String, Integer> map = dao.getOrderSummary();

            // 🔥 Send to JSP
            request.setAttribute("map", map);

            // 🔥 Forward
            RequestDispatcher rd = request.getRequestDispatcher("orderSummary.jsp");
            rd.forward(request, response);

        } catch (Exception e) {

            e.printStackTrace();

            response.getWriter().println("Error loading order summary");
        }
    }
}