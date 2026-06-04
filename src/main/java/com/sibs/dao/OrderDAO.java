package com.sibs.dao;

import java.sql.*;
import com.sibs.util.DBConnection;

public class OrderDAO {

    private String url="jdbc:mysql://localhost:3306/billing_system";
    private String username="root";
    private String password="Lucky@2848";

    // 🔹 DB Connection (same as your ProductDAO)
    private Connection getConnection() throws Exception {
        Class.forName("com.mysql.cj.jdbc.Driver");
        return DriverManager.getConnection(url, username, password);
    }

    // ✅ 1. Create Order
    public int createOrder(int userId, double totalAmount, String address) {

        int orderId = 0;

        try {
            Connection con = getConnection();

            String sql = "INSERT INTO orders(user_id, total_amount, status, payment_status, address) VALUES (?, ?, ?, ?, ?)";

            PreparedStatement ps = con.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS);

            ps.setInt(1, userId);
            ps.setDouble(2, totalAmount);
            ps.setString(3, "PENDING");
            ps.setString(4, "SUCCESS");
            ps.setString(5, address);

            ps.executeUpdate();

            ResultSet rs = ps.getGeneratedKeys();
            if (rs.next()) {
                orderId = rs.getInt(1);
            }

        } catch (Exception e) {
            e.printStackTrace();
        }

        return orderId;
    }

    // ✅ 2. Add Order Item
    public void addOrderItem(int orderId, int productId, int qty, double price) {

        try {
            Connection con = getConnection();

            String sql = "INSERT INTO order_items(order_id, product_id, quantity, price, total_price) VALUES (?, ?, ?, ?, ?)";

            PreparedStatement ps = con.prepareStatement(sql);

            ps.setInt(1, orderId);
            ps.setInt(2, productId);
            ps.setInt(3, qty);
            ps.setDouble(4, price);
            ps.setDouble(5, qty * price);

            ps.executeUpdate();

        } catch (Exception e) {
            e.printStackTrace();
        }
    }

    // ✅ 3. Update Order Status + History
    public void updateOrderStatus(int orderId, String status) {

        try {
            Connection con = getConnection();

            // 🔹 Update main table
            String sql = "UPDATE orders SET status=? WHERE order_id=?";
            PreparedStatement ps = con.prepareStatement(sql);
            ps.setString(1, status);
            ps.setInt(2, orderId);
            ps.executeUpdate();

            // 🔹 Insert into history
            String historySql = "INSERT INTO order_status_history(order_id, status) VALUES (?, ?)";
            PreparedStatement ps2 = con.prepareStatement(historySql);
            ps2.setInt(1, orderId);
            ps2.setString(2, status);
            ps2.executeUpdate();

        } catch (Exception e) {
            e.printStackTrace();
        }
    }
}