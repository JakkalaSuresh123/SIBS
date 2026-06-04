package com.sibs.servlet;

import jakarta.servlet.*;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

import java.io.IOException;
import java.util.*;

import com.sibs.dao.*;
import com.sibs.model.*;

@WebServlet("/generateBill")
public class BillingServlet extends HttpServlet {

protected void doPost(HttpServletRequest request,HttpServletResponse response)
throws ServletException,IOException{

try{

/* ================= CUSTOMER ================= */
int customerId=Integer.parseInt(request.getParameter("customerId"));

/* ================= ADDRESS ================= */
String selectedAddress=request.getParameter("selectedAddress");

AddressDAO addressDAO=new AddressDAO();
String finalAddress="";

if(selectedAddress==null || selectedAddress.isEmpty()){

    String name=request.getParameter("name");
    String phone=request.getParameter("phone");
    String address=request.getParameter("address");
    String city=request.getParameter("city");
    String pincode=request.getParameter("pincode");

    if(name==null || phone==null || address==null || city==null || pincode==null
        || name.isEmpty() || phone.isEmpty() || address.isEmpty()){

        response.getWriter().println("Please enter complete address");
        return;
    }

    Address addr=new Address();
    addr.setCustomerId(customerId);
    addr.setName(name);
    addr.setPhone(phone);
    addr.setAddress(address);
    addr.setCity(city);
    addr.setPincode(pincode);

    addressDAO.saveAddress(addr);

    finalAddress=name+", "+address+", "+city+" - "+pincode+" ("+phone+")";

}else{

    int addrId = Integer.parseInt(selectedAddress);
    Address addr = addressDAO.getAddressById(addrId);

    if(addr == null){
        response.getWriter().println("Invalid address selected");
        return;
    }

    finalAddress = addr.getName()+", "+addr.getAddress()+", "+addr.getCity()+" - "+addr.getPincode()+" ("+addr.getPhone()+")";
}

/* ================= PRICE ================= */
double subtotal=0,discount=0,tax=0,total=0;

try{
    subtotal=Double.parseDouble(request.getParameter("subtotal"));
    discount=Double.parseDouble(request.getParameter("discount"));
    tax=Double.parseDouble(request.getParameter("tax"));
    total=Double.parseDouble(request.getParameter("total"));
}catch(Exception e){
    response.getWriter().println("Price error");
    return;
}

/* ================= PAYMENT ================= */
String payment=request.getParameter("payment");

/* ================= BILL ================= */
Bill bill=new Bill();
bill.setCustomerId(customerId);
bill.setSubtotal(subtotal);
bill.setDiscount(discount);
bill.setTax(tax);
bill.setTotalAmount(total);
bill.setPaymentMethod(payment);
bill.setAddress(finalAddress);
bill.setStatus("PLACED");

BillDAO billDAO=new BillDAO();
ProductDAO productDAO=new ProductDAO();

/* ================= ITEMS ================= */
String[] productIds=request.getParameterValues("productId");
String[] qty=request.getParameterValues("qty");
String[] price=request.getParameterValues("price");

if(productIds == null || qty == null || price == null){
    response.getWriter().println("No items found");
    return;
}

List<BillItem> items=new ArrayList<>();

/* ================= STOCK CHECK ================= */
for(int i=0;i<productIds.length;i++){

    int pid=Integer.parseInt(productIds[i]);
    int q=Integer.parseInt(qty[i]);

    Product p = productDAO.getProductById(pid);

    if(p == null){
        response.getWriter().println("Product not found");
        return;
    }

    if(p.getQuantity() < q){
        response.getWriter().println("Out of stock: "+p.getProductName());
        return;
    }
}

/* ================= SAVE BILL ================= */
int billId=billDAO.saveBill(bill);

/* ================= SAVE ITEMS ================= */
for(int i=0;i<productIds.length;i++){

    BillItem item=new BillItem();

    int pid=Integer.parseInt(productIds[i]);
    int q=Integer.parseInt(qty[i]);
    double pr=Double.parseDouble(price[i]);

    item.setProductId(pid);
    item.setQuantity(q);
    item.setPrice(pr);
    item.setTotalPrice(pr*q);

    items.add(item);

    // update stock
    productDAO.updateStock(pid,q);
}

billDAO.saveBillItems(billId,items);

/* ================= FIXED CART LOGIC ================= */
CartDAO cartDAO = new CartDAO();

// 🔥 ONLY REMOVE ORDERED ITEMS (NOT FULL CART)
for(int i=0;i<productIds.length;i++){

    int pid = Integer.parseInt(productIds[i]);

    cartDAO.removeItem(customerId, pid);
}

/* ================= SUCCESS ================= */
response.sendRedirect("viewBill.jsp?billId="+billId);

}catch(Exception e){
    e.printStackTrace();
    response.getWriter().println("Something went wrong");
}
}
}