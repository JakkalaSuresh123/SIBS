package com.sibs.servlet;

import java.io.IOException;

import com.sibs.dao.ProductDAO;
import com.sibs.dao.CartDAO;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

@WebServlet("/deleteProduct")
public class DeleteProductServlet extends HttpServlet {

protected void doGet(HttpServletRequest request,
HttpServletResponse response)
throws ServletException, IOException {

int id = Integer.parseInt(request.getParameter("id"));

ProductDAO dao = new ProductDAO();

/* Delete Product */

dao.deleteProduct(id);

/* Remove From Cart */

CartDAO cartDAO=new CartDAO();

cartDAO.removeProductFromCart(id);

response.sendRedirect("ViewProductsServlet");

}

}