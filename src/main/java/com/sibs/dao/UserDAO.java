package com.sibs.dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.util.ArrayList;
import java.util.List;

import com.sibs.model.User;
import com.sibs.util.DBConnection;
import com.sibs.util.PasswordUtil;

public class UserDAO {

    // ✅ LOGIN
    public User login(String username, String password) {
        User user = null;

        try {
            Connection con = DBConnection.getConnection();
            String hashedPassword = PasswordUtil.hashPassword(password);

            String sql = "SELECT * FROM users WHERE username=? AND password=? AND status='active'";
            PreparedStatement ps = con.prepareStatement(sql);
            ps.setString(1, username);
            ps.setString(2, hashedPassword);

            ResultSet rs = ps.executeQuery();

            if (rs.next()) {
                user = new User();
                user.setId(rs.getInt("id"));
                user.setUsername(rs.getString("username"));
                user.setEmail(rs.getString("email"));
                user.setPassword(rs.getString("password"));
                user.setRole(rs.getString("role"));
                user.setStatus(rs.getString("status"));
                user.setGender(rs.getString("gender")); // ✅ NEW
            }

            con.close();
        } catch (Exception e) {
            e.printStackTrace();
        }

        return user;
    }

    // ✅ GET ALL USERS
    public List<User> getAllUsers() {
        List<User> users = new ArrayList<>();

        try {
            Connection con = DBConnection.getConnection();
            String sql = "SELECT * FROM users";
            PreparedStatement ps = con.prepareStatement(sql);
            ResultSet rs = ps.executeQuery();

            while (rs.next()) {
                User u = new User();
                u.setId(rs.getInt("id"));
                u.setUsername(rs.getString("username"));
                u.setEmail(rs.getString("email"));
                u.setPassword(rs.getString("password"));
                u.setRole(rs.getString("role"));
                u.setStatus(rs.getString("status"));
                u.setGender(rs.getString("gender")); // ✅ NEW
                users.add(u);
            }

            con.close();
        } catch (Exception e) {
            e.printStackTrace();
        }

        return users;
    }

    // ✅ ADD USER
    public boolean addUser(User user) {
        boolean isAdded = false;

        try {
            Connection con = DBConnection.getConnection();

            String sql = "INSERT INTO users(username, email, password, role, status, gender) VALUES(?,?,?,?,?,?)";
            PreparedStatement ps = con.prepareStatement(sql);

            ps.setString(1, user.getUsername());
            ps.setString(2, user.getEmail());
            ps.setString(3, user.getPassword());
            ps.setString(4, user.getRole());
            ps.setString(5, user.getStatus());
            ps.setString(6, user.getGender()); // ✅ NEW

            int rows = ps.executeUpdate();

            if (rows > 0) {
                isAdded = true;
            }

            con.close();
        } catch (Exception e) {
            e.printStackTrace();
        }

        return isAdded;
    }

    // ✅ UPDATE USER
    public boolean updateUser(User user) {
        boolean isUpdated = false;

        try {
            Connection con = DBConnection.getConnection();

            String sql = "UPDATE users SET username=?, email=?, role=?, status=?, gender=? WHERE id=?";
            PreparedStatement ps = con.prepareStatement(sql);

            ps.setString(1, user.getUsername());
            ps.setString(2, user.getEmail());
            ps.setString(3, user.getRole());
            ps.setString(4, user.getStatus());
            ps.setString(5, user.getGender()); // ✅ NEW
            ps.setInt(6, user.getId());

            int rows = ps.executeUpdate();

            if (rows > 0) {
                isUpdated = true;
            }

            con.close();

        } catch (Exception e) {
            e.printStackTrace();
        }

        return isUpdated;
    }

    // ✅ DELETE USER
    public boolean deleteUser(int id) {
        boolean isDeleted = false;

        try {
            Connection con = DBConnection.getConnection();

            String sql = "DELETE FROM users WHERE id=?";
            PreparedStatement ps = con.prepareStatement(sql);
            ps.setInt(1, id);

            int rows = ps.executeUpdate();

            if (rows > 0) {
                isDeleted = true;
            }

            con.close();
        } catch (Exception e) {
            e.printStackTrace();
        }

        return isDeleted;
    }

    // ✅ COUNT USERS
    public int getTotalUsers() {
        int count = 0;

        try {
            Connection con = DBConnection.getConnection();
            String sql = "SELECT COUNT(*) FROM users";
            PreparedStatement ps = con.prepareStatement(sql);
            ResultSet rs = ps.executeQuery();

            if (rs.next()) {
                count = rs.getInt(1);
            }

            con.close();
        } catch (Exception e) {
            e.printStackTrace();
        }

        return count;
    }

    // ✅ GET USER BY ID
    public User getUserById(int id) {
        User user = null;

        try {
            Connection con = DBConnection.getConnection();

            String sql = "SELECT * FROM users WHERE id=?";
            PreparedStatement ps = con.prepareStatement(sql);
            ps.setInt(1, id);

            ResultSet rs = ps.executeQuery();

            if (rs.next()) {
                user = new User();
                user.setId(rs.getInt("id"));
                user.setUsername(rs.getString("username"));
                user.setEmail(rs.getString("email"));
                user.setPassword(rs.getString("password"));
                user.setRole(rs.getString("role"));
                user.setStatus(rs.getString("status"));
                user.setGender(rs.getString("gender")); // ✅ NEW
            }

            con.close();

        } catch (Exception e) {
            e.printStackTrace();
        }

        return user;
    }
}