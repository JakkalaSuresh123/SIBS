package com.sibs.servlet;

import java.io.IOException;

import com.sibs.dao.ProductDAO;
import com.sibs.model.Product;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

@WebServlet("/updateProduct")
public class UpdateProductServlet extends HttpServlet {

protected void doPost(HttpServletRequest request,
HttpServletResponse response)
throws ServletException, IOException {

int id = Integer.parseInt(request.getParameter("id"));
String name = request.getParameter("name");
double price = Double.parseDouble(request.getParameter("price"));
int quantity = Integer.parseInt(request.getParameter("quantity"));
String category = request.getParameter("category");
String description = request.getParameter("description");

Product p = new Product();

p.setId(id);
p.setProductName(name);
p.setPrice(price);
p.setQuantity(quantity);
p.setCategory(category);
p.setDescription(description);

ProductDAO dao = new ProductDAO();
dao.updateProduct(p);

response.sendRedirect("viewProducts.jsp");

}
}