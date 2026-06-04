package com.sibs.servlet;

import jakarta.servlet.*;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

import java.io.IOException;

import com.sibs.dao.DeliveryBoyDAO;
import com.sibs.model.DeliveryBoy;
import com.sibs.util.PasswordUtil;

@WebServlet("/deliveryRegister")
public class DeliveryRegisterServlet extends HttpServlet {

    protected void doPost(HttpServletRequest request,
                          HttpServletResponse response)
            throws ServletException, IOException {

        try {

            String name = request.getParameter("name");
            String phone = request.getParameter("phone");
            String password = request.getParameter("password");

            // 🔐 HASH PASSWORD
            String hashedPassword =
                    PasswordUtil.hashPassword(password);

            // 🔥 SET DATA
            DeliveryBoy d = new DeliveryBoy();

            d.setName(name);
            d.setPhone(phone);
            d.setPassword(hashedPassword);

            // 🔥 DAO
            DeliveryBoyDAO dao = new DeliveryBoyDAO();

            // 🔥 REGISTER + GET ID
            int deliveryBoyId = dao.register(d);

            // 🔥 SUCCESS
            if(deliveryBoyId > 0){

                response.sendRedirect(
                    "deliveryKyc.jsp?id=" + deliveryBoyId
                );

            }else{

                response.getWriter().println(
                    "❌ Registration Failed"
                );
            }

        }catch(Exception e){
            e.printStackTrace();
        }
    }
}