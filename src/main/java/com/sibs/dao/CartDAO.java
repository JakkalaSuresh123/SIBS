package com.sibs.dao;

import java.sql.*;
import java.util.*;

import com.sibs.model.Cart;
import com.sibs.model.Product;
import com.sibs.util.DBConnection;

public class CartDAO {

    /* ================= ADD TO CART ================= */
    public boolean addToCart(Cart c){

        try{

            Connection con = DBConnection.getConnection();

            ProductDAO productDAO = new ProductDAO();
            Product p = productDAO.getProductById(c.getProductId());

            int currentQty = getProductQuantity(c.getCustomerId(), c.getProductId());

            if(p.getQuantity() <= 0){
                return false; // out of stock
            }
            
            System.out.println("Stock: " + p.getQuantity());
            System.out.println("Current Cart Qty: " + currentQty);

            String check="SELECT * FROM cart WHERE customer_id=? AND product_id=?";
            PreparedStatement ps=con.prepareStatement(check);

            ps.setInt(1,c.getCustomerId());
            ps.setInt(2,c.getProductId());

            ResultSet rs=ps.executeQuery();

            if(rs.next()){

                String update="UPDATE cart SET quantity=quantity+1 WHERE customer_id=? AND product_id=?";
                PreparedStatement ps2=con.prepareStatement(update);

                ps2.setInt(1,c.getCustomerId());
                ps2.setInt(2,c.getProductId());

                ps2.executeUpdate();

            }else{

                String sql="INSERT INTO cart(customer_id,product_id,product_name,price,quantity,image) VALUES(?,?,?,?,?,?)";

                PreparedStatement ps3=con.prepareStatement(sql);

                ps3.setInt(1,c.getCustomerId());
                ps3.setInt(2,c.getProductId());
                ps3.setString(3,c.getProductName());
                ps3.setDouble(4,c.getPrice());
                ps3.setInt(5,1);
                ps3.setString(6,c.getImage());

                ps3.executeUpdate();
            }

            con.close();
            return true;

        }catch(Exception e){
            e.printStackTrace();
        }

        return false;
    }

    /* ================= GET CART ================= */
    public List<Cart> getCart(int customerId){

        List<Cart> list=new ArrayList<>();

        try{

            Connection con = DBConnection.getConnection();

            String sql="SELECT * FROM cart WHERE customer_id=?";
            PreparedStatement ps=con.prepareStatement(sql);

            ps.setInt(1,customerId);

            ResultSet rs=ps.executeQuery();

            while(rs.next()){

                Cart c=new Cart();

                c.setCartId(rs.getInt("cart_id"));
                c.setCustomerId(rs.getInt("customer_id"));
                c.setProductId(rs.getInt("product_id"));
                c.setProductName(rs.getString("product_name"));
                c.setPrice(rs.getDouble("price"));
                c.setQuantity(rs.getInt("quantity"));
                c.setImage(rs.getString("image"));

                list.add(c);
            }

            con.close();

        }catch(Exception e){
            e.printStackTrace();
        }

        return list;
    }

    /* ================= INCREASE QTY ================= */
    public boolean increaseQty(int customerId,int productId){

        try{

            Connection con = DBConnection.getConnection();

            ProductDAO productDAO=new ProductDAO();
            Product p=productDAO.getProductById(productId);

            int currentQty=getProductQuantity(customerId, productId);

            if(currentQty >= p.getQuantity()){
                return false;
            }

            String sql="UPDATE cart SET quantity=quantity+1 WHERE customer_id=? AND product_id=?";
            PreparedStatement ps=con.prepareStatement(sql);

            ps.setInt(1,customerId);
            ps.setInt(2,productId);

            ps.executeUpdate();

            con.close();
            return true;

        }catch(Exception e){
            e.printStackTrace();
        }

        return false;
    }

    /* ================= DECREASE ================= */
    public void decreaseQty(int customerId,int productId){

        try{

            Connection con = DBConnection.getConnection();

            String sql="SELECT quantity FROM cart WHERE customer_id=? AND product_id=?";
            PreparedStatement ps=con.prepareStatement(sql);

            ps.setInt(1,customerId);
            ps.setInt(2,productId);

            ResultSet rs=ps.executeQuery();

            if(rs.next()){

                int qty=rs.getInt("quantity");

                if(qty<=1){

                    String delete="DELETE FROM cart WHERE customer_id=? AND product_id=?";
                    PreparedStatement ps2=con.prepareStatement(delete);

                    ps2.setInt(1,customerId);
                    ps2.setInt(2,productId);

                    ps2.executeUpdate();

                }else{

                    String update="UPDATE cart SET quantity=quantity-1 WHERE customer_id=? AND product_id=?";
                    PreparedStatement ps3=con.prepareStatement(update);

                    ps3.setInt(1,customerId);
                    ps3.setInt(2,productId);

                    ps3.executeUpdate();
                }
            }

            con.close();

        }catch(Exception e){
            e.printStackTrace();
        }
    }

    /* ================= GET PRODUCT QTY ================= */
    public int getProductQuantity(int customerId,int productId){

        int qty=0;

        try{

            Connection con = DBConnection.getConnection();

            String sql="SELECT quantity FROM cart WHERE customer_id=? AND product_id=?";
            PreparedStatement ps=con.prepareStatement(sql);

            ps.setInt(1,customerId);
            ps.setInt(2,productId);

            ResultSet rs=ps.executeQuery();

            if(rs.next()){
                qty=rs.getInt("quantity");
            }

            con.close();

        }catch(Exception e){
            e.printStackTrace();
        }

        return qty;
    }

    /* ================= REMOVE ITEM ================= */
    public void removeItem(int customerId,int productId){

        try{

            Connection con = DBConnection.getConnection();

            String sql="DELETE FROM cart WHERE customer_id=? AND product_id=?";
            PreparedStatement ps=con.prepareStatement(sql);

            ps.setInt(1,customerId);
            ps.setInt(2,productId);

            ps.executeUpdate();

            con.close();

        }catch(Exception e){
            e.printStackTrace();
        }
    }

    /* ================= CLEAR CART ================= */
    public void clearCart(int customerId){

        try{

            Connection con = DBConnection.getConnection();

            String sql="DELETE FROM cart WHERE customer_id=?";
            PreparedStatement ps=con.prepareStatement(sql);

            ps.setInt(1,customerId);

            ps.executeUpdate();

            con.close();

        }catch(Exception e){
            e.printStackTrace();
        }
    }

    /* ================= ADMIN DELETE ================= */
    public void removeProductFromCart(int productId){

        try{

            Connection con = DBConnection.getConnection();

            String sql="DELETE FROM cart WHERE product_id=?";
            PreparedStatement ps=con.prepareStatement(sql);

            ps.setInt(1,productId);

            ps.executeUpdate();

            con.close();

        }catch(Exception e){
            e.printStackTrace();
        }
    }
}