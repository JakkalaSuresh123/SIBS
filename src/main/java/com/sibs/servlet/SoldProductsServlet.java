package com.sibs.servlet;

import jakarta.servlet.*;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

import java.io.IOException;
import java.util.List;

import com.sibs.dao.BillDAO;
import com.sibs.model.BillItem;

@WebServlet("/SoldProductsServlet")
public class SoldProductsServlet extends HttpServlet {

    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        BillDAO dao = new BillDAO();

        // 🔥 already method undi
        List<BillItem> list = dao.getAllSoldProducts();

        request.setAttribute("list", list);

        RequestDispatcher rd = request.getRequestDispatcher("soldProducts.jsp");
        rd.forward(request, response);
    }
}