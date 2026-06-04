package com.sibs.dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.util.ArrayList;
import java.util.List;

import com.sibs.model.Settlement;
import com.sibs.util.DBConnection;

public class SettlementDAO {

    // 🔥 GET ALL SETTLEMENTS
    public List<Settlement> getAllSettlements(){

        List<Settlement> list = new ArrayList<>();

        try{
            Connection con = DBConnection.getConnection();

            String sql = "SELECT * FROM settlements ORDER BY date ASC";
            PreparedStatement ps = con.prepareStatement(sql);

            ResultSet rs = ps.executeQuery();

            while(rs.next()){

                Settlement s = new Settlement();

                s.setId(rs.getInt("id"));
                s.setDeliveryBoyId(rs.getInt("delivery_boy_id"));
                s.setAmount(rs.getDouble("amount"));
                s.setDate(rs.getTimestamp("date"));
                s.setTxnId(
                		rs.getString("txn_id"));

                		s.setPaymentId(
                		rs.getString("payment_id"));

                list.add(s);
            }

        }catch(Exception e){
            e.printStackTrace();
        }

        return list;
    }
}