package com.sibs.servlet;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.MultipartConfig;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

import java.io.File;
import java.io.IOException;

import com.sibs.dao.ProductDAO;
import com.sibs.model.Product;

@WebServlet("/addProduct")
@MultipartConfig
public class ProductServlet extends HttpServlet {

protected void doPost(HttpServletRequest request,
HttpServletResponse response)
throws ServletException, IOException {

request.setCharacterEncoding("UTF-8");

String name = request.getParameter("productName");
String priceStr = request.getParameter("price");
String quantityStr = request.getParameter("quantity");
String category = request.getParameter("category");
String description = request.getParameter("description");
String stockStatus = request.getParameter("stockStatus");

String discountStr = request.getParameter("discount");
String gstStr = request.getParameter("gst");

/* Debug */

System.out.println("Discount Raw : "+discountStr);
System.out.println("GST Raw : "+gstStr);

double price = Double.parseDouble(priceStr);
int quantity = Integer.parseInt(quantityStr);

/* Discount & GST */

double discount = (discountStr == null || discountStr.isEmpty()) 
? 0 : Double.parseDouble(discountStr);

double gst = (gstStr == null || gstStr.isEmpty()) 
? 0 : Double.parseDouble(gstStr);

System.out.println("Discount : "+discount);
System.out.println("GST : "+gst);


/* Auto Stock Logic */

if(quantity == 0){
stockStatus = "Out Of Stock";
}
else if(quantity <= 10){
stockStatus = "Low Stock";
}
else{
stockStatus = "In Stock";
}


/* Image Upload */

Part filePart = request.getPart("image");
String fileName = filePart.getSubmittedFileName();

String uploadPath = getServletContext().getRealPath("") 
+ File.separator + "images";

File uploadDir = new File(uploadPath);

if(!uploadDir.exists()){
uploadDir.mkdir();
}

filePart.write(uploadPath + File.separator + fileName);


/* Save Product */

Product product = new Product();

product.setProductName(name);
product.setPrice(price);
product.setQuantity(quantity);
product.setCategory(category);
product.setDescription(description);
product.setImage(fileName);
product.setStockStatus(stockStatus);

product.setDiscount(discount);
product.setGst(gst);


ProductDAO dao = new ProductDAO();
dao.addProduct(product);

response.sendRedirect("viewProducts.jsp");

}

}