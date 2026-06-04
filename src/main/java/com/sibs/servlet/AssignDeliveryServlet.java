package com.sibs.servlet;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;

import com.sibs.util.DBConnection;

import com.sibs.dao.BillDAO;
import com.sibs.dao.CustomerDAO;
import com.sibs.dao.NotificationDAO;
import com.sibs.dao.DeliveryBoyDAO;

import com.sibs.model.Bill;
import com.sibs.model.Customer;
import com.sibs.model.DeliveryBoy;

import com.sibs.util.EmailUtil;
import com.sibs.socket.SupportChatSocket;

@WebServlet("/assignDelivery")
public class AssignDeliveryServlet
extends HttpServlet {

protected void doPost(
HttpServletRequest request,
HttpServletResponse response)

throws ServletException,
IOException {

try {

int billId =
Integer.parseInt(
request.getParameter(
"billId"));

int deliveryBoyId =
Integer.parseInt(
request.getParameter(
"deliveryBoyId"));

/* 🔥 DAO OBJECTS */

BillDAO dao =
new BillDAO();

DeliveryBoyDAO dbdao =
new DeliveryBoyDAO();

CustomerDAO cdao =
new CustomerDAO();

/* 🔥 FETCH DELIVERY BOY */

DeliveryBoy boy =

dbdao.getDeliveryBoyById(
deliveryBoyId
);

/* 🔥 CHECK ONLINE */

String availability =

boy.getAvailabilityStatus();

if(!"ONLINE".equalsIgnoreCase(
availability)){

response.getWriter().println(

"❌ Delivery boy is not ONLINE"

);

return;

}

/* 🔥 CHECK ACTIVE SLOT */

boolean hasSlot =

dbdao.hasActiveSlot(
deliveryBoyId
);

if(!hasSlot){

response.getWriter().println(

"❌ Delivery boy has no active slot"

);

return;

}


/* 🔥 CHECK COD PENDING CASH */

double totalCashCollected =
dbdao.getTotalCashCollected(
deliveryBoyId
);

double settledAmount =
dbdao.getTotalSettledAmount(
deliveryBoyId
);

double pendingCash =
Math.round(
(totalCashCollected - settledAmount)
* 100.0
) / 100.0;

System.out.println(
"TOTAL CASH = " + totalCashCollected
);

System.out.println(
"SETTLED = " + settledAmount
);

System.out.println(
"PENDING = " + pendingCash
);

if(pendingCash >= 5){

dbdao.updateAvailability(
deliveryBoyId,
"OFFLINE"
);

response.getWriter().println(

"❌ Delivery boy has pending COD cash ₹"
+ pendingCash +
". Deposit required before new assignment."

);

return;
}

/* 🔥 DB CONNECTION */

Connection con =
DBConnection.getConnection();

/* 🔥 ASSIGN ORDER */

String sql =

"UPDATE bills SET " +

"delivery_boy_id=?, " +

"status='ASSIGNED' " +

"WHERE bill_id=?";

PreparedStatement ps =
con.prepareStatement(sql);

ps.setInt(1,deliveryBoyId);

ps.setInt(2,billId);

ps.executeUpdate();

System.out.println(
"ASSIGN SERVLET RUNNING");

/* 🔥 MAKE DELIVERY BOY ONGOING */

dbdao.updateAvailability(
deliveryBoyId,
"ONGOING");

System.out.println(
"ONGOING UPDATED");

/* 🔥 FETCH DETAILS */

Bill bill =
dao.getBillById(
billId);

Customer customer =
cdao.getCustomerById(
bill.getCustomerId());

/* 🔔 NOTIFICATION */

NotificationDAO ndao =
new NotificationDAO();

ndao.addNotification(

customer.getCustomerId(),

"🚚 Your order has been assigned to delivery partner"
);

/* 🔔 STAFF DELIVERY NOTIFICATION */

PreparedStatement staffNotifyPs =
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

"🚚 Delivery Partner " +

boy.getName() +

" assigned order #" +

billId
);

staffNotifyPs.executeUpdate();


/* 🔔 DELIVERY BOY ORDER ASSIGN POPUP */

PreparedStatement deliveryNotifyPs =
con.prepareStatement(

"INSERT INTO notifications " +

"(user_id,message,is_read) " +

"VALUES(?,?,0)"

);

deliveryNotifyPs.setInt(
1,
deliveryBoyId
);

deliveryNotifyPs.setString(

2,

"📦 New Order Assigned #" +

billId +

" - Start delivery now"

);

deliveryNotifyPs.executeUpdate();


SupportChatSocket
.broadcastSystemMessage(

String.valueOf(billId),

"🚚 Delivery partner assigned to your order"

);
/* 📧 EMAIL */

EmailUtil.sendEmail(

customer.getEmail(),

"SIBS - Delivery Assigned",

"Hello "
+ customer.getName()

+ ",\n\n"

+ "Good news! "

+ "Your order has been assigned "

+ "for delivery 🚚\n\n"

+ "📦 Order ID: "
+ billId
+ "\n\n"

+ "👤 Delivery Partner Details:\n"

+ "Name: "
+ boy.getName()
+ "\n"

+ "Phone: "
+ boy.getPhone()
+ "\n\n"

+ "Your order will reach you soon!\n\n"

+ "Thanks for choosing SIBS ❤️"
);

response.sendRedirect(
"staffDashboard.jsp");

} catch (Exception e) {

e.printStackTrace();

response.getWriter().println(
"❌ Assign failed");
}
}
}