package com.sibs.servlet;

import java.io.IOException;

import com.sibs.dao.DeliveryBoyDAO;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

@WebServlet("/rejectOrder")

public class RejectOrderServlet
extends HttpServlet{

protected void doPost(

HttpServletRequest request,
HttpServletResponse response

)

throws ServletException,
IOException{

HttpSession session =
request.getSession(false);

if(
session == null
||
session.getAttribute("delivery") == null
){

response.sendRedirect(
"deliveryLogin.jsp"
);

return;
}

try{

String billIdStr =

request.getParameter(
"billId"
);

String reason =

request.getParameter(
"reason"
);

if(

billIdStr == null
||
billIdStr.isBlank()
||
reason == null
||
reason.isBlank()

){

response.sendRedirect(
request.getContextPath()
+
"/deliveryDashboard.jsp"
);

return;
}

int billId =

Integer.parseInt(
billIdStr
);

DeliveryBoyDAO dao =
new DeliveryBoyDAO();

dao.rejectOrder(
billId,
reason
);

response.sendRedirect(

request.getContextPath()
+
"/deliveryDashboard.jsp"

);

}catch(Exception e){

e.printStackTrace();

response.getWriter().println(

"❌ Reject Failed"

);

}

}

}