package com.sibs.dao;

import java.sql.*;
import java.util.*;

import com.sibs.model.Product;
import com.sibs.util.DBConnection;

public class ProductDAO {

private String url="jdbc:mysql://localhost:3306/billing_system";
private String username="root";
private String password="Lucky@2848";


/* Database Connection */

private Connection getConnection() throws Exception{

Class.forName("com.mysql.cj.jdbc.Driver");
return DriverManager.getConnection(url,username,password);

}


/* ============================= */
/* Add Product */
/* ============================= */

public void addProduct(Product product){

try{

Connection con=getConnection();

String sql="insert into products(product_name,price,quantity,category,description,image,stock_status,discount,gst) values(?,?,?,?,?,?,?,?,?)";

PreparedStatement ps=con.prepareStatement(sql);

ps.setString(1,product.getProductName());
ps.setDouble(2,product.getPrice());
ps.setInt(3,product.getQuantity());
ps.setString(4,product.getCategory());
ps.setString(5,product.getDescription());
ps.setString(6,product.getImage());
ps.setString(7,product.getStockStatus());
ps.setDouble(8,product.getDiscount());
ps.setDouble(9,product.getGst());

ps.executeUpdate();

}catch(Exception e){
e.printStackTrace();
}

}


/* ============================= */
/* Get All Products */
/* ============================= */

public List<Product> getAllProducts(){

List<Product> list=new ArrayList<>();

try{

Connection con=getConnection();

String sql="select * from products";

PreparedStatement ps=con.prepareStatement(sql);

ResultSet rs=ps.executeQuery();

while(rs.next()){

Product p=new Product();

p.setId(rs.getInt("id"));
p.setProductName(rs.getString("product_name"));
p.setPrice(rs.getDouble("price"));
p.setQuantity(rs.getInt("quantity"));
p.setCategory(rs.getString("category"));
p.setDescription(rs.getString("description"));
p.setImage(rs.getString("image"));
p.setStockStatus(rs.getString("stock_status"));
p.setDiscount(rs.getDouble("discount"));
p.setGst(rs.getDouble("gst"));

list.add(p);

}

}catch(Exception e){
e.printStackTrace();
}

return list;

}


/* ============================= */
/* Get Product By ID */
/* ============================= */

public Product getProductById(int id){

Product p=null;

try{

Connection con=getConnection();

String sql="select * from products where id=?";

PreparedStatement ps=con.prepareStatement(sql);

ps.setInt(1,id);

ResultSet rs=ps.executeQuery();

if(rs.next()){

p=new Product();

p.setId(rs.getInt("id"));
p.setProductName(rs.getString("product_name"));
p.setPrice(rs.getDouble("price"));
p.setQuantity(rs.getInt("quantity"));
p.setCategory(rs.getString("category"));
p.setDescription(rs.getString("description"));
p.setImage(rs.getString("image"));
p.setStockStatus(rs.getString("stock_status"));
p.setDiscount(rs.getDouble("discount"));
p.setGst(rs.getDouble("gst"));

}

}catch(Exception e){
e.printStackTrace();
}

return p;

}


/* ============================= */
/* Update Product */
/* ============================= */

public void updateProduct(Product p){

try{

Connection con=getConnection();

String sql="update products set product_name=?,price=?,quantity=?,category=?,description=?,discount=?,gst=?,stock_status=? where id=?";

PreparedStatement ps=con.prepareStatement(sql);

ps.setString(1,p.getProductName());
ps.setDouble(2,p.getPrice());
ps.setInt(3,p.getQuantity());
ps.setString(4,p.getCategory());
ps.setString(5,p.getDescription());
ps.setDouble(6,p.getDiscount());
ps.setDouble(7,p.getGst());
ps.setString(8,p.getStockStatus());
ps.setInt(9,p.getId());

ps.executeUpdate();

}catch(Exception e){
e.printStackTrace();
}

}


/* ============================= */
/* Delete Product */
/* ============================= */

public void deleteProduct(int id){

try{

Connection con=getConnection();

String sql="delete from products where id=?";

PreparedStatement ps=con.prepareStatement(sql);

ps.setInt(1,id);

ps.executeUpdate();

}catch(Exception e){
e.printStackTrace();
}

}


/* ============================= */
/* Category Wise Products */
/* ============================= */

public List<Product> getProductsByCategory(String category){

List<Product> list=new ArrayList<>();

try{

Connection con=getConnection();

String sql="select * from products where category=?";

PreparedStatement ps=con.prepareStatement(sql);

ps.setString(1,category);

ResultSet rs=ps.executeQuery();

while(rs.next()){

Product p=new Product();

p.setId(rs.getInt("id"));
p.setProductName(rs.getString("product_name"));
p.setPrice(rs.getDouble("price"));
p.setQuantity(rs.getInt("quantity"));
p.setCategory(rs.getString("category"));
p.setDescription(rs.getString("description"));
p.setImage(rs.getString("image"));
p.setStockStatus(rs.getString("stock_status"));
p.setDiscount(rs.getDouble("discount"));
p.setGst(rs.getDouble("gst"));

list.add(p);

}

}catch(Exception e){
e.printStackTrace();
}

return list;

}


/* ============================= */
/* Total Products */
/* ============================= */

public int getTotalProducts(){

int count=0;

try{

Connection con=getConnection();

String sql="select count(*) from products";

PreparedStatement ps=con.prepareStatement(sql);

ResultSet rs=ps.executeQuery();

if(rs.next()){
count=rs.getInt(1);
}

}catch(Exception e){
e.printStackTrace();
}

return count;

}


/* ============================= */
/* Low Stock Count */
/* ============================= */

public int getLowStockCount(){

int count=0;

try{

Connection con=getConnection();

String sql="select count(*) from products where quantity<=10 and quantity>0";

PreparedStatement ps=con.prepareStatement(sql);

ResultSet rs=ps.executeQuery();

if(rs.next()){
count=rs.getInt(1);
}

}catch(Exception e){
e.printStackTrace();
}

return count;

}


/* ============================= */
/* Update Stock After Billing */
/* ============================= */

public void updateStock(int pid,int qty){

try{
Connection con=getConnection();

String sql="UPDATE products SET quantity = quantity - ? WHERE id=? AND quantity >= ?";
PreparedStatement ps=con.prepareStatement(sql);

ps.setInt(1,qty);
ps.setInt(2,pid);
ps.setInt(3,qty);

int rows=ps.executeUpdate();

if(rows==0){
throw new RuntimeException("Stock not available");
}

}catch(Exception e){
e.printStackTrace();
}
}



/* ============================= */
/* Check Stock */
/* ============================= */

public boolean isStockAvailable(int productId,int qty){

boolean available=false;

try{

Connection con=getConnection();

String sql="select quantity from products where id=?";

PreparedStatement ps=con.prepareStatement(sql);

ps.setInt(1,productId);

ResultSet rs=ps.executeQuery();

if(rs.next()){

int stock=rs.getInt("quantity");

if(stock>=qty){
available=true;
}

}

}catch(Exception e){
e.printStackTrace();
}

return available;

}


/* ============================= */
/* Get Product Price */
/* ============================= */

public double getProductPrice(int productId){

double price=0;

try{

Connection con=getConnection();

String sql="select price from products where id=?";

PreparedStatement ps=con.prepareStatement(sql);

ps.setInt(1,productId);

ResultSet rs=ps.executeQuery();

if(rs.next()){
price=rs.getDouble("price");
}

}catch(Exception e){
e.printStackTrace();
}

return price;

}

}

