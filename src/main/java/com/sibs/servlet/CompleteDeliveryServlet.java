package com.sibs.servlet;

import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;

import com.sibs.dao.BillDAO;
import com.sibs.dao.CustomerDAO;
import com.sibs.dao.NotificationDAO;
import com.sibs.dao.DeliveryBoyDAO;

import com.sibs.model.Bill;
import com.sibs.model.Customer;

import com.sibs.util.EmailUtil;

@WebServlet("/completeDelivery")
public class CompleteDeliveryServlet
extends HttpServlet {

protected void doPost(
HttpServletRequest request,
HttpServletResponse response)

throws IOException {

try {

int billId =

Integer.parseInt(
request.getParameter(
"billId"
));

String mode =
request.getParameter(
"mode"
); // CASH / UPI / null

BillDAO dao =
new BillDAO();

/* 🔥 PAYMENT MODE */

if (mode == null) {

dao.updatePaymentMode(
billId,
"ONLINE"
);

dao.updatePaymentStatus(
billId,
"SUCCESS",
"ONLINE"
);

}

else if (
"CASH".equalsIgnoreCase(
mode
)) {

dao.updatePaymentMode(
billId,
"CASH"
);

dao.updatePaymentStatus(
billId,
"SUCCESS",
"CASH"
);

}

else if (
"UPI".equalsIgnoreCase(
mode
)) {

dao.updatePaymentMode(
billId,
"UPI"
);

dao.updatePaymentStatus(
billId,
"SUCCESS",
"UPI"
);

}

/* 🔥 DELIVERY COMPLETE */

dao.updateStatus(
billId,
"DELIVERED"
);

/* 🔥 CLEAR OTP */

dao.updateOtp(
billId,
null
);

/* 🔍 FETCH DETAILS */

CustomerDAO cdao =
new CustomerDAO();

NotificationDAO ndao =
new NotificationDAO();

Bill bill =
dao.getBillById(
billId
);

/* 🔥 UPDATE SLOT DELIVERY */

DeliveryBoyDAO dbdao =
new DeliveryBoyDAO();

dbdao.updateSlotAfterDelivery(
bill.getDeliveryBoyId()
);

Customer customer =
cdao.getCustomerById(
bill.getCustomerId()
);

/* 🔔 NOTIFICATION */

ndao.addNotification(

customer.getCustomerId(),

"✔ Your order has been delivered successfully"
);

/* 🔔 STAFF DELIVERY SUCCESS NOTIFICATION */

java.sql.Connection con =
com.sibs.util.DBConnection.getConnection();

java.sql.PreparedStatement staffNotifyPs =
con.prepareStatement(

"INSERT INTO notifications " +

"(user_id,message,is_read) " +

"VALUES(?,?,0)"

);

staffNotifyPs.setInt(
1,
0
);

staffNotifyPs.setString(
2,

"✅ Order #" +

billId +

" delivered successfully"

);

staffNotifyPs.executeUpdate();

/* 📧 EMAIL */

try {

EmailUtil.sendEmail(

customer.getEmail(),

"SIBS - Order Delivered",

"Hello "
+ customer.getName()
+ ",\n\n"

+ "🎉 Your order has been delivered successfully!\n\n"

+ "📦 Order ID: "
+ billId
+ "\n"

+ "Payment Mode: "
+ (mode == null ? "ONLINE" : mode)
+ "\n\n"

+ "We hope you enjoy your purchase 😊\n\n"

+ "Thank you for choosing SIBS ❤️"
);

}

catch (Exception e) {

System.out.println(
"Email failed but delivery updated"
);

}

/* 🔁 REDIRECT */

response.sendRedirect(

"deliveryDetails.jsp?billId="
+ billId

);

}

catch (Exception e) {

e.printStackTrace();

response.getWriter().println(

"❌ Delivery Error: "
+ e.getMessage()

);

}

}

}