package com.sibs.servlet;

import java.io.IOException;

import com.sibs.dao.ProductDAO;
import com.sibs.model.Product;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

@WebServlet("/editProduct")
public class EditProductServlet extends HttpServlet{

protected void doGet(HttpServletRequest request,HttpServletResponse response)
throws ServletException,IOException{

int id=Integer.parseInt(request.getParameter("id"));

ProductDAO dao=new ProductDAO();
Product product=dao.getProductById(id);

request.setAttribute("product", product);

request.getRequestDispatcher("editProduct.jsp").forward(request,response);

}

}