package com.sibs.servlet;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

import java.io.IOException;

import com.sibs.dao.CartDAO;
import com.sibs.model.Customer;

@WebServlet("/decreaseCart")
public class DecreaseCartServlet extends HttpServlet{

protected void doGet(HttpServletRequest request,
HttpServletResponse response)
throws ServletException, IOException{

int productId=Integer.parseInt(request.getParameter("id"));

HttpSession session=request.getSession();

Customer customer=(Customer)session.getAttribute("customer");

CartDAO dao=new CartDAO();

dao.decreaseQty(customer.getCustomerId(),productId);

response.sendRedirect("viewCart.jsp");

}

}