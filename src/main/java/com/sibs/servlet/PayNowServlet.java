package com.sibs.servlet;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;

import com.sibs.dao.DeliveryBoyDAO;
import com.sibs.model.DeliveryBoy;
import com.sibs.util.DBConnection;

@WebServlet("/payNow")
public class PayNowServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request,
                         HttpServletResponse response)
            throws ServletException, IOException {

        try {

            HttpSession session =
                    request.getSession(false);

            if(session == null ||
               session.getAttribute("delivery") == null){

                response.sendRedirect(
                        "deliveryLogin.jsp");
                return;
            }

            DeliveryBoy d =
                    (DeliveryBoy)
                    session.getAttribute(
                            "delivery");

            String paymentId =
                    request.getParameter(
                            "paymentId");

            String amtStr =
                    request.getParameter(
                            "amount");

            if(paymentId == null ||
               paymentId.trim().isEmpty()){

                response.sendRedirect(
                        "deliveryDashboard.jsp?paid=false");
                return;
            }

            double amount =
                    Double.parseDouble(
                            amtStr);

            if(amount <= 0){

                response.sendRedirect(
                        "deliveryDashboard.jsp?paid=false");
                return;
            }

            try(Connection con =
                    DBConnection.getConnection()) {

                String insertSql =

                    "INSERT INTO settlements " +
                    "(delivery_boy_id,amount,txn_id) " +
                    "VALUES(?,?,?)";

                PreparedStatement ps =
                        con.prepareStatement(
                                insertSql);

                ps.setInt(
                        1,
                        d.getId());

                ps.setDouble(
                        2,
                        amount);

                ps.setString(
                        3,
                        paymentId);

                ps.executeUpdate();

                ps.close();
            }

            // ONLINE AGAIN
            DeliveryBoyDAO dao =
                    new DeliveryBoyDAO();

            dao.updateAvailability(
                    d.getId(),
                    "ONLINE");

            response.sendRedirect(
                    "deliveryDashboard.jsp?paid=true");

        } catch(Exception e){

            e.printStackTrace();

            response.sendRedirect(
                    "deliveryDashboard.jsp?paid=false");
        }
    }
}