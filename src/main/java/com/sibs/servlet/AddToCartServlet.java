package com.sibs.servlet;

import jakarta.servlet.*;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;

import com.sibs.dao.*;
import com.sibs.model.*;

@WebServlet("/addToCart")
public class AddToCartServlet extends HttpServlet {

    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        try {

            System.out.println("ADD TO CART HIT");

            // 🔥 SAFE PARAM FETCH
            String pidStr = request.getParameter("id");
            System.out.println("Received ID: " + pidStr);

            if (pidStr == null || pidStr.isEmpty()) {
                response.getWriter().println("Invalid Product ID");
                return;
            }

            int pid = Integer.parseInt(pidStr);

            HttpSession session = request.getSession();
            Customer customer = (Customer) session.getAttribute("customer");

            // 🔥 LOGIN CHECK
            if (customer == null) {
                response.getWriter().println("Login Required");
                return;
            }

            CartDAO cartDAO = new CartDAO();
            ProductDAO productDAO = new ProductDAO();

            Product p = productDAO.getProductById(pid);

            // 🔥 PRODUCT CHECK
            if (p == null) {
                response.getWriter().println("Product Not Found");
                return;
            }

            // 🔥 STOCK CHECK
            int cartQty = cartDAO.getProductQuantity(customer.getCustomerId(), pid);

            if (cartQty >= p.getQuantity()) {
                response.getWriter().println("Out of Stock");
                return;
            }

            // 🔥 CREATE CART OBJECT
            Cart c = new Cart();
            c.setCustomerId(customer.getCustomerId());
            c.setProductId(p.getId());
            c.setProductName(p.getProductName());
            c.setPrice(p.getPrice());
            c.setQuantity(1);
            c.setImage(p.getImage());

            // 🔥 ADD ITEM
            boolean added = cartDAO.addToCart(c);

            if (added) {
                System.out.println("ADDED SUCCESS");
                response.getWriter().println("Added");
            } else {
                System.out.println("ADD FAILED");
                response.getWriter().println("Out of Stock");
            }

        } catch (Exception e) {
            e.printStackTrace();
            response.getWriter().println("Error");
        }
    }
}