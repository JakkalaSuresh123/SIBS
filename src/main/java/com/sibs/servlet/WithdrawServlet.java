package com.sibs.servlet;

import java.io.IOException;

import com.sibs.dao.DeliveryBoyDAO;
import com.sibs.dao.NotificationDAO;
import com.sibs.model.DeliveryBoy;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

@WebServlet("/withdrawEarnings")

public class WithdrawServlet
extends HttpServlet{

@Override
protected void doPost(

HttpServletRequest request,

HttpServletResponse response)

throws ServletException,
IOException{

try{

HttpSession session =
request.getSession();

DeliveryBoy d =

(DeliveryBoy)
session.getAttribute(
"delivery"
);

/* 🔒 SESSION CHECK */

if(d == null){

response.sendRedirect(
"deliveryLogin.jsp"
);

return;
}

/* 💰 AMOUNT */

double amount =

Double.parseDouble(
request.getParameter(
"amount"
));

DeliveryBoyDAO dao =
new DeliveryBoyDAO();

/* 💸 WITHDRAW */

boolean success =

dao.withdrawAmount(
d.getId(),
amount
);

/* 🔔 NOTIFICATION DAO */

NotificationDAO ndao =
new NotificationDAO();

if(success){

/* 🔔 SUCCESS NOTIFICATION */

ndao.addNotification(

d.getId(),

"💸 Withdrawal successful ₹" +

String.format("%.2f", amount)

);

/* ✅ SUCCESS MESSAGE */

session.setAttribute(

"success",

"Withdrawal successful ₹" +

String.format("%.2f", amount)

);

}else{

/* ❌ FAILED NOTIFICATION */

ndao.addNotification(

d.getId(),

"❌ Withdrawal failed due to insufficient balance"

);

/* ❌ ERROR MESSAGE */

session.setAttribute(

"error",

"Insufficient earnings balance"

);

}

/* 🔁 REDIRECT */

response.sendRedirect(
"deliveryDashboard.jsp"
);

}catch(Exception e){

e.printStackTrace();

response.getWriter().println(
"❌ Withdrawal Error"
);

}

}
}