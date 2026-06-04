package com.sibs.dao;

import java.sql.*;
import java.util.*;

import com.sibs.model.Address;
import com.sibs.util.DBConnection;

public class AddressDAO {

    private String url = "jdbc:mysql://localhost:3306/billing_system";
    private String username = "root";
    private String password = "Lucky@2848";

    private Connection getConnection() throws Exception {
        Class.forName("com.mysql.cj.jdbc.Driver");
        return DriverManager.getConnection(url, username, password);
    }

    /* ================= SAVE ADDRESS ================= */
    public void saveAddress(Address a) {

        try {
            Connection con = getConnection();

            String sql = "INSERT INTO address(customer_id,name,phone,address,city,pincode) VALUES(?,?,?,?,?,?)";

            PreparedStatement ps = con.prepareStatement(sql);

            ps.setInt(1, a.getCustomerId());
            ps.setString(2, a.getName());
            ps.setString(3, a.getPhone());
            ps.setString(4, a.getAddress());
            ps.setString(5, a.getCity());
            ps.setString(6, a.getPincode());

            ps.executeUpdate();

        } catch (Exception e) {
            e.printStackTrace();
        }
    }

    /* ================= GET ADDRESSES BY CUSTOMER ================= */
    public List<Address> getAddressesByCustomer(int customerId) {

        List<Address> list = new ArrayList<>();

        try {
            Connection con = getConnection();

            String sql = "SELECT * FROM address WHERE customer_id=?";
            PreparedStatement ps = con.prepareStatement(sql);
            ps.setInt(1, customerId);

            ResultSet rs = ps.executeQuery();

            while (rs.next()) {

                Address a = new Address();

                a.setAddressId(rs.getInt("address_id"));
                a.setCustomerId(rs.getInt("customer_id"));
                a.setName(rs.getString("name"));
                a.setPhone(rs.getString("phone"));
                a.setAddress(rs.getString("address"));
                a.setCity(rs.getString("city"));
                a.setPincode(rs.getString("pincode"));

                list.add(a);
            }

        } catch (Exception e) {
            e.printStackTrace();
        }

        return list;
    }

    /* ================= GET ADDRESS BY ID ================= */
    public Address getAddressById(int id) {

        Address a = null;

        try {
            Connection con = getConnection();

            String sql = "SELECT * FROM address WHERE address_id=?";
            PreparedStatement ps = con.prepareStatement(sql);
            ps.setInt(1, id);

            ResultSet rs = ps.executeQuery();

            if (rs.next()) {

                a = new Address();

                a.setAddressId(rs.getInt("address_id"));
                a.setCustomerId(rs.getInt("customer_id"));
                a.setName(rs.getString("name"));
                a.setPhone(rs.getString("phone"));
                a.setAddress(rs.getString("address"));
                a.setCity(rs.getString("city"));
                a.setPincode(rs.getString("pincode"));
            }

        } catch (Exception e) {
            e.printStackTrace();
        }

        return a;
    }

    /* ================= UPDATE ADDRESS ================= */
    public void updateAddress(Address a) {

        try {
            Connection con = getConnection();

            String sql = "UPDATE address SET name=?, phone=?, address=?, city=?, pincode=? WHERE address_id=?";

            PreparedStatement ps = con.prepareStatement(sql);

            ps.setString(1, a.getName());
            ps.setString(2, a.getPhone());
            ps.setString(3, a.getAddress());
            ps.setString(4, a.getCity());
            ps.setString(5, a.getPincode());
            ps.setInt(6, a.getAddressId());

            ps.executeUpdate();

        } catch (Exception e) {
            e.printStackTrace();
        }
    }

    /* ================= DELETE ADDRESS ================= */
    public void deleteAddress(int addressId) {

        try {
            Connection con = getConnection();

            String sql = "DELETE FROM address WHERE address_id=?";
            PreparedStatement ps = con.prepareStatement(sql);
            ps.setInt(1, addressId);

            ps.executeUpdate();

        } catch (Exception e) {
            e.printStackTrace();
        }
    }
    
    public boolean updateBillAddress(

    		int billId,

    		String address

    		){

    		try{

    		Connection con =
    		DBConnection.getConnection();

    		PreparedStatement ps =
    		con.prepareStatement(

    		"UPDATE bills " +

    		"SET address=? " +

    		"WHERE bill_id=?"
    		);

    		ps.setString(1,address);

    		ps.setInt(2,billId);

    		int rows =
    		ps.executeUpdate();

    		ps.close();
    		con.close();

    		return rows > 0;

    		}catch(Exception e){

    		e.printStackTrace();

    		return false;
    		}
    		}
    
    
}