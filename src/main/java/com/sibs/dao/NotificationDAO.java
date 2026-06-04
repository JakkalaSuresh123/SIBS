package com.sibs.dao;

import java.sql.*;
import java.util.*;
import com.sibs.util.DBConnection;

public class NotificationDAO {

    // 🔔 Add Notification
    public void addNotification(int userId, String message){
        try{
            Connection con = DBConnection.getConnection();
            PreparedStatement ps = con.prepareStatement(
                "INSERT INTO notifications(user_id, message, is_read) VALUES(?,?,0)"
            );
            ps.setInt(1, userId);
            ps.setString(2, message);
            ps.executeUpdate();
        }catch(Exception e){ e.printStackTrace(); }
    }

    // 🔴 Unread Count
    public int getUnreadCount(int userId){
        int count = 0;
        try{
            Connection con = DBConnection.getConnection();
            PreparedStatement ps = con.prepareStatement(
                "SELECT COUNT(*) FROM notifications WHERE user_id=? AND is_read=0"
            );
            ps.setInt(1, userId);
            ResultSet rs = ps.executeQuery();
            if(rs.next()){
                count = rs.getInt(1);
            }
        }catch(Exception e){ e.printStackTrace(); }
        return count;
    }

    // 📜 Get All Notifications
    public List<String> getUserNotifications(int userId){
        List<String> list = new ArrayList<>();
        try{
            Connection con = DBConnection.getConnection();
            PreparedStatement ps = con.prepareStatement(
                "SELECT message FROM notifications WHERE user_id=? ORDER BY id DESC"
            );
            ps.setInt(1, userId);
            ResultSet rs = ps.executeQuery();
            while(rs.next()){
                list.add(rs.getString("message"));
            }
        }catch(Exception e){ e.printStackTrace(); }
        return list;
    }

    // ✅ Mark all as read
    public void markAllAsRead(int userId){
        try{
            Connection con = DBConnection.getConnection();
            PreparedStatement ps = con.prepareStatement(
                "UPDATE notifications SET is_read=1 WHERE user_id=?"
            );
            ps.setInt(1, userId);
            ps.executeUpdate();
        }catch(Exception e){ e.printStackTrace(); }
    }
}