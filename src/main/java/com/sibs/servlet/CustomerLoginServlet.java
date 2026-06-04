package com.sibs.servlet;

import com.sibs.dao.CustomerDAO;
import com.sibs.model.Customer;
import com.sibs.util.PasswordUtil;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

import java.io.IOException;

@WebServlet("/customerLogin")
public class CustomerLoginServlet extends HttpServlet {

    protected void doPost(HttpServletRequest request,
            HttpServletResponse response)
            throws ServletException, IOException {

        String email = request.getParameter("email");
        String password = request.getParameter("password");

        // Hash Password
        String hashedPassword =
                PasswordUtil.hashPassword(password);

        CustomerDAO dao = new CustomerDAO();

        Customer customer =
                dao.loginCustomer(email, hashedPassword);

        if (customer != null) {

            HttpSession session =
                    request.getSession();

            session.setAttribute("customer", customer);

            response.sendRedirect("customerDashboard.jsp?view=products");

        } else {

            response.sendRedirect(
                    "customerLogin.jsp?error");

        }

    }

}