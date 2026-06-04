package com.sibs.dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;

import com.sibs.model.Customer;
import com.sibs.util.DBConnection;

public class CustomerDAO {

    Connection con;

    public CustomerDAO() {
        con = DBConnection.getConnection();
    }

    // Register Customer

    public boolean registerCustomer(Customer customer) {

        boolean status = false;

        try {

            String sql = "insert into customer(name,email,password) values(?,?,?)";

            PreparedStatement ps = con.prepareStatement(sql);

            ps.setString(1, customer.getName());
            ps.setString(2, customer.getEmail());
            ps.setString(3, customer.getPassword());

            int i = ps.executeUpdate();

            if (i > 0) {
                status = true;
            }

        } catch (Exception e) {
            e.printStackTrace();
        }

        return status;

    }

    // Login Customer

    public Customer loginCustomer(String email, String password) {

        Customer customer = null;

        try {

            String sql = "select * from customer where email=? and password=?";

            PreparedStatement ps = con.prepareStatement(sql);

            ps.setString(1, email);
            ps.setString(2, password);

            ResultSet rs = ps.executeQuery();

            if (rs.next()) {

                customer = new Customer();

                customer.setId(rs.getInt("id"));
                customer.setName(rs.getString("name"));
                customer.setEmail(rs.getString("email"));
                customer.setPassword(rs.getString("password"));
                customer.setPhone(rs.getString("phone"));

            }

        } catch (Exception e) {
            e.printStackTrace();
        }

        return customer;

    }

    // Get Customer By Id

    public Customer getCustomerById(int id) {

        Customer customer = null;

        try {

            String sql = "select * from customer where id=?";

            PreparedStatement ps = con.prepareStatement(sql);

            ps.setInt(1, id);

            ResultSet rs = ps.executeQuery();

            if (rs.next()) {

                customer = new Customer();

                customer.setId(rs.getInt("id"));
                customer.setName(rs.getString("name"));
                customer.setEmail(rs.getString("email"));
                customer.setPassword(rs.getString("password"));
                customer.setPhone(rs.getString("phone"));

            }

        } catch (Exception e) {
            e.printStackTrace();
        }

        return customer;

    }

    // Email Exists

    public boolean emailExists(String email) {

        boolean status = false;

        try {

            String sql = "select * from customer where email=?";

            PreparedStatement ps = con.prepareStatement(sql);

            ps.setString(1, email);

            ResultSet rs = ps.executeQuery();

            if (rs.next()) {
                status = true;
            }

        } catch (Exception e) {
            e.printStackTrace();
        }

        return status;

    }
    public String getEmailById(int customerId){

        String email = "";

        try{
            Connection con = DBConnection.getConnection();

            PreparedStatement ps = con.prepareStatement(
                "SELECT email FROM customer WHERE id=?"
            );

            ps.setInt(1, customerId);

            ResultSet rs = ps.executeQuery();

            if(rs.next()){
                email = rs.getString("email");
            }

        }catch(Exception e){
            e.printStackTrace();
        }

        return email;
    }

}