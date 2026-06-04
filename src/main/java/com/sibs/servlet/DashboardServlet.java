package com.sibs.servlet;

import java.io.IOException;

import com.sibs.dao.ProductDAO;
import com.sibs.dao.UserDAO;
import com.sibs.dao.BillDAO;   // 🔥 NEW IMPORT

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

@WebServlet("/dashboard")
public class DashboardServlet extends HttpServlet {

protected void doGet(HttpServletRequest request, HttpServletResponse response)
throws ServletException, IOException {

try{

// ================= USER =================
UserDAO userDao = new UserDAO();
int totalUsers = userDao.getTotalUsers();

// ================= PRODUCT =================
ProductDAO productDao = new ProductDAO();
int totalProducts = productDao.getTotalProducts();

// ================= LOW STOCK =================
int lowStock = productDao.getLowStockCount();

// ================= BILL (🔥 NEW) =================
BillDAO billDAO = new BillDAO();
double totalSales = billDAO.getTotalRevenue();   // 🔥 TOTAL SALES

// ================= SET ATTRIBUTES =================
request.setAttribute("totalUsers", totalUsers);
request.setAttribute("totalProducts", totalProducts);
request.setAttribute("lowStock", lowStock);
request.setAttribute("totalSales", totalSales); // 🔥 ADD THIS

// ================= FORWARD =================
request.getRequestDispatcher("dashboard.jsp").forward(request, response);

}catch(Exception e){
e.printStackTrace();
}
}
}