package com.sibs.servlet;

import jakarta.servlet.*;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

import java.io.IOException;

import com.sibs.dao.AddressDAO;
import com.sibs.model.Address;

@WebServlet("/updateAddress")

public class UpdateAddressServlet
extends HttpServlet {

protected void doPost(

HttpServletRequest request,

HttpServletResponse response)

throws ServletException, IOException {

try{

/* ─────────────────────────────
   SUPPORT CHAT ADDRESS UPDATE
───────────────────────────── */

String billIdParam =

request.getParameter("bill_id");

if(billIdParam != null){

try{

int billId =

Integer.parseInt(billIdParam);

String address =

request.getParameter("address");

AddressDAO dao =
new AddressDAO();

boolean updated =

dao.updateBillAddress(

billId,

address
);

if(updated){

response.getWriter()
.write("SUCCESS");

}else{

response.getWriter()
.write("FAILED");
}

return;

}catch(Exception e){

e.printStackTrace();

response.getWriter()
.write("ERROR");

return;
}
}

/* ─────────────────────────────
   NORMAL CUSTOMER ADDRESS UPDATE
───────────────────────────── */

int id = Integer.parseInt(
request.getParameter("id")
);

Address a = new Address();

a.setAddressId(id);

a.setName(
request.getParameter("name")
);

a.setPhone(
request.getParameter("phone")
);

a.setAddress(
request.getParameter("address")
);

a.setCity(
request.getParameter("city")
);

a.setPincode(
request.getParameter("pincode")
);

AddressDAO dao =
new AddressDAO();

dao.updateAddress(a);

response.sendRedirect(
"createBill.jsp"
);

}catch(Exception e){

e.printStackTrace();
}
}
}