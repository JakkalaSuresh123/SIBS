package com.sibs.servlet;

import jakarta.servlet.*;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;

import com.sibs.dao.*;
import com.sibs.model.*;

@WebServlet("/buyNow")
public class BuyNowServlet extends HttpServlet {

    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        try {

            System.out.println("BUY NOW HIT"); // 🔥 DEBUG

            HttpSession session = request.getSession();
            Customer customer = (Customer) session.getAttribute("customer");

            if(customer == null){
                response.sendRedirect("customerLogin.jsp");
                return;
            }

            String pidStr = request.getParameter("id");

            if(pidStr == null){
                response.getWriter().println("Invalid ID");
                return;
            }

            int pid = Integer.parseInt(pidStr);

            ProductDAO productDAO = new ProductDAO();
            Product p = productDAO.getProductById(pid);

            if(p == null){
                response.getWriter().println("Product not found");
                return;
            }

            CartDAO cartDAO = new CartDAO();

            // 🔥 CLEAR CART
            cartDAO.clearCart(customer.getCustomerId());

            // 🔥 ADD PRODUCT
            Cart c = new Cart();
            c.setCustomerId(customer.getCustomerId());
            c.setProductId(p.getId());
            c.setProductName(p.getProductName());
            c.setPrice(p.getPrice());
            c.setQuantity(1);
            c.setImage(p.getImage());

            boolean added = cartDAO.addToCart(c);

            System.out.println("ADDED: " + added);

            // 🔥 CHECK DB
            System.out.println("Cart size after insert: " +
                cartDAO.getCart(customer.getCustomerId()).size());

            response.sendRedirect("createBill.jsp");

        } catch(Exception e){
            e.printStackTrace();
        }
    }
}