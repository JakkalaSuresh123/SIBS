package com.sibs.servlet;

import java.io.IOException;

import com.sibs.dao.NotificationDAO;

import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

@WebServlet("/addDeliveryNotification")

public class AddDeliveryNotificationServlet
extends HttpServlet{

@Override
protected void doGet(

HttpServletRequest request,

HttpServletResponse response)

throws IOException{

try{

int deliveryBoyId =

Integer.parseInt(
request.getParameter(
"deliveryBoyId"
));

String msg =
request.getParameter(
"msg"
);

NotificationDAO ndao =
new NotificationDAO();

ndao.addNotification(
deliveryBoyId,
msg
);

response.getWriter()
.print("success");

}catch(Exception e){

e.printStackTrace();

response.getWriter()
.print("failed");

}

}
}