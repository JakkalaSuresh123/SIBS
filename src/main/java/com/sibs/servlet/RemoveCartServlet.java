package com.sibs.servlet;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

import java.io.IOException;
import java.util.List;

import com.sibs.model.Cart;

@WebServlet("/removeCart")
public class RemoveCartServlet extends HttpServlet{

protected void doGet(HttpServletRequest request,
HttpServletResponse response)
throws ServletException, IOException{

int id=Integer.parseInt(request.getParameter("id"));

HttpSession session=request.getSession();

List<Cart> cartList=
(List<Cart>)session.getAttribute("cart");

if(cartList!=null){

for(int i=0;i<cartList.size();i++){

Cart c=cartList.get(i);

if(c.getProductId()==id){

// Decrease quantity

if(c.getQuantity()>1){

c.setQuantity(c.getQuantity()-1);

}

// Remove completely

else{

cartList.remove(i);

}

break;

}

}

}

session.setAttribute("cart",cartList);

// redirect back to cart

response.sendRedirect("viewCart.jsp");

}

}