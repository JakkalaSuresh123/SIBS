package com.sibs.servlet;

import jakarta.servlet.*;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;
import com.sibs.dao.AddressDAO;

@WebServlet("/deleteAddress")
public class DeleteAddressServlet extends HttpServlet {

protected void doGet(HttpServletRequest request,HttpServletResponse response)
throws ServletException,IOException{

int id=Integer.parseInt(request.getParameter("id"));

AddressDAO dao=new AddressDAO();
dao.deleteAddress(id);

response.sendRedirect("createBill.jsp"); // or checkout page
}
}