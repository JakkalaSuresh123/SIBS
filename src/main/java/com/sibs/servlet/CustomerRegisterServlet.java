package com.sibs.servlet;

import com.sibs.dao.CustomerDAO;
import com.sibs.model.Customer;
import com.sibs.util.PasswordUtil;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

import java.io.IOException;

@WebServlet("/customerRegister")
public class CustomerRegisterServlet extends HttpServlet {

    protected void doPost(HttpServletRequest request,
            HttpServletResponse response)
            throws ServletException, IOException {

        String name = request.getParameter("name");
        String email = request.getParameter("email");
        String password = request.getParameter("password");

        // Hash Password
        String hashedPassword =
                PasswordUtil.hashPassword(password);

        Customer customer = new Customer();

        customer.setName(name);
        customer.setEmail(email);
        customer.setPassword(hashedPassword);

        CustomerDAO dao = new CustomerDAO();

        boolean status = dao.registerCustomer(customer);

        if (status) {

            response.sendRedirect("customerLogin.jsp");

        } else {

            // 🔥 Change Here
            response.sendRedirect("customerRegistraion.jsp?error");

        }

    }

}