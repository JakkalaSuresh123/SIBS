package com.sibs.servlet;

import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

import java.io.IOException;

import com.sibs.dao.DeliveryBoyDAO;
import com.sibs.model.DeliveryBoy;

@WebServlet("/deliveryLogout")
public class DeliveryLogoutServlet
extends HttpServlet {

    protected void doGet(
    HttpServletRequest request,
    HttpServletResponse response)

    throws IOException {

        HttpSession session =
        request.getSession(false);

        if(session != null){

            /* GET DELIVERY BOY */

            DeliveryBoy d =

            (DeliveryBoy)
            session.getAttribute(
            "delivery"
            );

            if(d != null){

                DeliveryBoyDAO dao =
                new DeliveryBoyDAO();

                /* SAVE LOGOUT TIME */

                dao.updateLogoutTime(
                d.getId()
                );
            }

            session.invalidate();
        }

        response.sendRedirect(
        "deliveryLogin.jsp"
        );
    }
}