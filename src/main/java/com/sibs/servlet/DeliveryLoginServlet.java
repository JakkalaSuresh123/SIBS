package com.sibs.servlet;

import jakarta.servlet.*;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

import java.io.IOException;

import com.sibs.dao.DeliveryBoyDAO;
import com.sibs.model.DeliveryBoy;
import com.sibs.util.PasswordUtil;

@WebServlet("/deliveryLogin")
public class DeliveryLoginServlet
extends HttpServlet {

    protected void doPost(
    HttpServletRequest request,
    HttpServletResponse response)

    throws ServletException,
    IOException {

        String name =
        request.getParameter("name");

        String phone =
        request.getParameter("phone");

        String password =
        request.getParameter("password");

        // 🔥 HASH PASSWORD

        String hashedPassword =
        PasswordUtil.hashPassword(
        password);

        DeliveryBoyDAO dao =
        new DeliveryBoyDAO();

        DeliveryBoy d =
        dao.login(
        name,
        phone,
        hashedPassword);

        if(d != null){

            /* 🔥 SAVE LOGIN TIME */

            dao.updateLoginTime(
            d.getId());

            /* 🔥 DEFAULT ONLINE */

            dao.updateAvailability(
            d.getId(),
            "ONLINE");

            /* 🔥 SESSION */

            request.getSession()
            .setAttribute(
            "delivery",
            d);

            response.sendRedirect(
            "deliveryDashboard.jsp");

        } else {

            request.setAttribute(
            "error",
            "Invalid Credentials");

            request.getRequestDispatcher(
            "deliveryLogin.jsp")
            .forward(
            request,
            response);
        }
    }
}