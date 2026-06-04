package com.sibs.servlet;

import jakarta.servlet.ServletException;
import com.razorpay.RazorpayClient;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

import java.io.IOException;
import java.util.ArrayList;
import java.util.List;

import org.json.JSONObject;

import java.time.LocalDate;

import com.sibs.dao.BillDAO;
import com.sibs.dao.ProductDAO;
import com.sibs.dao.CartDAO;
import com.sibs.dao.NotificationDAO;
import com.sibs.model.*;
import com.sibs.util.EmailUtil;   // 🔥 ADDED

@WebServlet("/paymentSuccess")
public class PaymentSuccessServlet extends HttpServlet {

    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession();

        Customer customer = (Customer) session.getAttribute("customer");

        if(customer == null){
            response.sendRedirect("login.jsp");
            return;
        }

        CartDAO cartDAO = new CartDAO();

     // 🔥 ALWAYS FETCH FROM DB
        List<Cart> cartList = cartDAO.getCart(customer.getCustomerId());

        System.out.println("Cart Size: " + cartList.size());

        for(Cart c : cartList){

            System.out.println(
                "Product ID: " + c.getProductId() +
                " Qty: " + c.getQuantity()
            );
        }

        try {

            String paymentMethod = request.getParameter("paymentMethod");
            String paymentId = request.getParameter("razorpay_payment_id");
            String paymentStatus = request.getParameter("paymentStatus");

            if(paymentMethod == null){
                paymentMethod = "COD";
            }

            if(paymentId == null || paymentId.equals("COD")){
                paymentId = "COD";
            }

            double subtotal = Double.parseDouble(request.getParameter("subtotal"));
            double tax = Double.parseDouble(request.getParameter("tax"));
            double total = Double.parseDouble(request.getParameter("total"));

            String address =
            		request.getParameter("selectedAddress");

            		if(address == null || address.trim().isEmpty()){

            		address =
            		request.getParameter(
            		"deliveryAddress"
            		);

            		}

            Bill bill = new Bill();

            LocalDate today = LocalDate.now();
            LocalDate expectedDate = "COD".equalsIgnoreCase(paymentMethod) 
                    ? today.plusDays(5) 
                    : today.plusDays(2);

            bill.setExpectedDelivery(java.sql.Date.valueOf(expectedDate));
            bill.setCustomerId(customer.getCustomerId());
            bill.setSubtotal(subtotal);
            bill.setDiscount(0);
            bill.setTax(tax);
            bill.setTotalAmount(total);
            bill.setPaidAmount(total);   // 🔥 VERY IMPORTANT
            bill.setPaymentMethod(paymentMethod);
            bill.setPaymentId(paymentId);
            bill.setAddress(address);

            if("FAILED".equalsIgnoreCase(paymentStatus)){
                bill.setStatus("FAILED");
            } else {
                bill.setStatus("PLACED");
            }

            BillDAO dao = new BillDAO();
            ProductDAO pdao = new ProductDAO();

            int billId = dao.saveBill(bill);
         // 🔥 ADD THIS BLOCK
            try {
                if(paymentId != null && paymentId.startsWith("pay_")){

                	RazorpayClient client = new RazorpayClient(
                		    "rzp_test_SfgJ4HJXuXDWqy",
                		    "INWHXnUaPSn1FHUccL600axK"
                		);

                		int amount = (int) Math.round(total * 100);

                		JSONObject options = new JSONObject();
                		options.put("amount", amount);

                		client.payments.capture(paymentId, options);

                		System.out.println("Payment Captured Successfully ✔");
                }
            } catch (Exception ex) {
                System.out.println("Capture Failed ❌ " + ex.getMessage());
            }

            if(billId == 0){
                response.getWriter().println("❌ Bill save failed");
                return;
            }

            if(cartList == null || cartList.isEmpty()){
                response.getWriter().println("❌ Cart is empty.");
                return;
            }

            List<BillItem> items = new ArrayList<>();

            for(Cart c : cartList){

                BillItem item = new BillItem();
                item.setBillId(billId);
                item.setProductId(c.getProductId());
                item.setQuantity(c.getQuantity());
                item.setPrice(c.getPrice());
                item.setTotalPrice(c.getQuantity() * c.getPrice());

                items.add(item);
            }

            dao.saveBillItems(billId, items);

            // 🔥 STOCK + TRACKING + NOTIFICATION + EMAIL
            if("PLACED".equalsIgnoreCase(bill.getStatus())){

                for(Cart c : cartList){
                    pdao.updateStock(c.getProductId(), c.getQuantity());
                }

                // ✅ ORDER TRACKING
                dao.updateOrderStatus(billId, "CONFIRMED");

                // 🔔 Notification
                NotificationDAO ndao = new NotificationDAO();

                ndao.addNotification(
                    customer.getCustomerId(),
                    "✔ Order placed successfully! Order ID: " + billId
                );

                // 📧 EMAIL (SIBS BRAND)
                EmailUtil.sendEmail(
                    customer.getEmail(),
                    "SIBS - Order Placed Successfully",
                    "Hello " + customer.getName() + ",\n\n"
                    + "Your order has been placed successfully!\n\n"
                    + "Order ID: " + billId + "\n"
                    + "Total Amount: ₹ " + total + "\n"
                    + "Expected Delivery: " + bill.getExpectedDelivery() + "\n\n"
                    + "Thank you for shopping with SIBS ❤️"
                );
            }

            CartDAO cdao = new CartDAO();
            cdao.clearCart(customer.getCustomerId());

//            session.removeAttribute("cart");
//            session.removeAttribute("buyNow");

            if("FAILED".equalsIgnoreCase(bill.getStatus())){
                response.setStatus(HttpServletResponse.SC_OK);
                return;
            }

            response.sendRedirect("viewBill.jsp?billId=" + billId);

        } catch (Exception e) {
            e.printStackTrace();
            response.getWriter().println("❌ Error: " + e.getMessage());
        }
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        try {

            int billId = Integer.parseInt(request.getParameter("billId"));
            String paymentId = request.getParameter("paymentId");

            BillDAO dao = new BillDAO();
            ProductDAO pdao = new ProductDAO();
            NotificationDAO ndao = new NotificationDAO();

            dao.updateStatus(billId, "PLACED");
            dao.updatePaymentStatus(billId, "SUCCESS", "ONLINE");
            dao.updatePaymentId(billId, paymentId);

            List<BillItem> items = dao.getBillItemsByBillId(billId);

            for(BillItem item : items){
                pdao.updateStock(item.getProductId(), item.getQuantity());
            }

            dao.updateOrderStatus(billId, "CONFIRMED");

            // 🔔 Notification
            ndao.addNotification(
                0, // optional
                "✔ Order placed successfully! Order ID: " + billId
            );

            response.sendRedirect("myOrders.jsp");

        } catch (Exception e) {
            e.printStackTrace();
            response.getWriter().println("❌ Retry Payment Failed");
        }
    }
}