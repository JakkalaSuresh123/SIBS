package com.sibs.servlet;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

import java.io.IOException;
import java.util.List;

import com.sibs.dao.ProductDAO;
import com.sibs.model.Product;

@WebServlet("/ViewProductsServlet")
public class ViewProductsServlet extends HttpServlet {

protected void doGet(HttpServletRequest request,
HttpServletResponse response)
throws ServletException, IOException {

ProductDAO dao = new ProductDAO();

List<Product> products = dao.getAllProducts();

request.setAttribute("products", products);

request.getRequestDispatcher("staffViewProducts.jsp")
.forward(request, response);

}

}