package com.sibs.dao;

import java.sql.*;
import java.util.*;
import com.sibs.model.*;
import com.sibs.util.DBConnection;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.time.LocalDate;
import java.time.LocalTime;

public class DeliveryBoyDAO {

    // 🔐 LOGIN
    public DeliveryBoy login(String name, String phone, String password){

        DeliveryBoy d = null;

        try(Connection con = DBConnection.getConnection()){

        	String sql =
        			"SELECT * FROM delivery_boys " +
        			"WHERE name=? " +
        			"AND phone=? " +
        			"AND password=? " +
        			"AND kyc_status='APPROVED'";
            PreparedStatement ps = con.prepareStatement(sql);

            ps.setString(1, name);
            ps.setString(2, phone);
            ps.setString(3, password);

            ResultSet rs = ps.executeQuery();

            if(rs.next()){
                d = new DeliveryBoy();
                d.setId(rs.getInt("id"));
                d.setName(rs.getString("name"));
                d.setPhone(rs.getString("phone"));

                // 🔥 ADD THIS
                d.setStatus(rs.getString("status"));
            }

        }catch(Exception e){
            e.printStackTrace();
        }

        return d;
    }

    // 📦 GET ONLY ASSIGNED ORDERS (FIXED)
    
 // 📦 GET ASSIGNED + REDELIVERY ORDERS

 public List<Bill> getAssignedOrders(
 int deliveryBoyId){

 List<Bill> list =
 new ArrayList<>();

 try(

 Connection con =
 DBConnection.getConnection()

 ){

	 
			 String sql =

			 "SELECT * FROM bills " +

			 "WHERE delivery_boy_id=? " +

			 "AND (" +

			 "status='ASSIGNED' " +

			 "OR status='Out For Delivery' " +

			 "OR status='OUT_FOR_DELIVERY' " +

			 "OR status='REPLACEMENT_OUT_FOR_DELIVERY'" +

			 ") " +

			 "ORDER BY bill_id DESC";
			 


 PreparedStatement ps =
 con.prepareStatement(sql);

 ps.setInt(1, deliveryBoyId);

 ResultSet rs =
 ps.executeQuery();

 BillDAO billDAO =
 new BillDAO();

 while(rs.next()){

 Bill b = new Bill();

 b.setBillId(
 rs.getInt("bill_id"));

 b.setCustomerId(
 rs.getInt("customer_id"));

 b.setTotalAmount(
 rs.getDouble("total_amount"));

 b.setStatus(
 rs.getString("status"));

 b.setAddress(
 rs.getString("address"));

 b.setPaymentMethod(
 rs.getString("payment_method"));

 /* ITEMS */

 List<BillItem> items =

 billDAO.getBillItemsByBillId(
 b.getBillId()
 );

 b.setItems(items);

 list.add(b);
 }

 }catch(Exception e){

 e.printStackTrace();
 }

 return list;
 }
 


    // 🔄 UPDATE STATUS + TRACK HISTORY
    public void updateStatus(
            int billId,
            String status){

        try(Connection con =
            DBConnection.getConnection()){

            /* UPDATE BILL STATUS */

            String sql =

            "UPDATE bills SET status=? " +

            "WHERE bill_id=?";

            PreparedStatement ps =
            con.prepareStatement(sql);

            ps.setString(1,status);

            ps.setInt(2,billId);

            ps.executeUpdate();

            /* INSERT HISTORY */

            String historySql =

            "INSERT INTO order_status_history" +

            "(order_id,status) " +

            "VALUES (?, ?)";

            PreparedStatement ps2 =
            con.prepareStatement(historySql);

            ps2.setInt(1,billId);

            ps2.setString(2,status);

            ps2.executeUpdate();

            /* 🔥 DELIVERY COMPLETED */

            if("DELIVERED".equalsIgnoreCase(status)){

                String checkSql =
                "SELECT payment_method " +
                "FROM bills WHERE bill_id=?";

                PreparedStatement checkPs =
                con.prepareStatement(checkSql);

                checkPs.setInt(1,billId);

                ResultSet rs =
                checkPs.executeQuery();

                String availability = "ONLINE";

                if(rs.next()){

                    String paymentMethod =
                    rs.getString("payment_method");

                    if("CASH".equalsIgnoreCase(paymentMethod)
                    || "COD".equalsIgnoreCase(paymentMethod)){

                        availability = "OFFLINE";
                    }
                }

                String sql2 =
                "UPDATE delivery_boys SET " +
                "availability_status=? " +
                "WHERE id=(" +
                "SELECT delivery_boy_id " +
                "FROM bills " +
                "WHERE bill_id=?)";

                PreparedStatement ps3 =
                con.prepareStatement(sql2);

                ps3.setString(1, availability);

                ps3.setInt(2, billId);

                ps3.executeUpdate();
            }

            /* 🔥 DELIVERY STARTED */

            if("OUT_FOR_DELIVERY"
            .equalsIgnoreCase(status)

            ||

            "ASSIGNED".equalsIgnoreCase(status)){

                String sql4 =

                "UPDATE delivery_boys SET " +

                "availability_status='ONGOING' " +

                "WHERE id=(" +

                "SELECT delivery_boy_id " +

                "FROM bills " +

                "WHERE bill_id=?)";

                PreparedStatement ps5 =
                con.prepareStatement(sql4);

                ps5.setInt(1,billId);

                ps5.executeUpdate();
            }

        }catch(Exception e){
            e.printStackTrace();
        }
    }
    // 📦 GET DELIVERED ORDERS
    public List<Bill> getDeliveredOrders(int deliveryBoyId){

        List<Bill> list = new ArrayList<>();

        try(Connection con = DBConnection.getConnection()){

            String sql = "SELECT * FROM bills WHERE delivery_boy_id=? AND status='DELIVERED' ORDER BY bill_id DESC";
            PreparedStatement ps = con.prepareStatement(sql);

            ps.setInt(1, deliveryBoyId);

            ResultSet rs = ps.executeQuery();

            while(rs.next()){

                Bill b = new Bill();

                b.setBillId(rs.getInt("bill_id"));
                b.setAddress(rs.getString("address"));
                b.setStatus(rs.getString("status"));
                b.setPaymentMethod(rs.getString("payment_method"));
                b.setTotalAmount(rs.getDouble("total_amount"));
                b.setPaidAmount(rs.getDouble("paid_amount"));

                list.add(b);
            }

        }catch(Exception e){
            e.printStackTrace();
        }

        return list;
    }
    public List<DeliveryBoy> getAllDeliveryBoys(){

        List<DeliveryBoy> list =
        new ArrayList<>();

        try(Connection con =
        DBConnection.getConnection()){

            String sql =

            "SELECT * FROM delivery_boys " +

            "WHERE kyc_status='APPROVED'";

            PreparedStatement ps =
            con.prepareStatement(sql);

            ResultSet rs =
            ps.executeQuery();

            while(rs.next()){

                DeliveryBoy d =
                new DeliveryBoy();

                d.setId(
                rs.getInt("id"));

                d.setName(
                rs.getString("name"));

                d.setPhone(
                rs.getString("phone"));

                d.setStatus(
                rs.getString("status"));

                d.setAvailabilityStatus(
                rs.getString(
                "availability_status"));

                d.setProfileImage(
                rs.getString(
                "profile_image"));

                d.setKycStatus(
                rs.getString(
                "kyc_status"));

                d.setLoginTime(
                rs.getTimestamp(
                "login_time"));

                list.add(d);
            }

        }catch(Exception e){
            e.printStackTrace();
        }

        return list;
    }
 // 🔥 REGISTER DELIVERY BOY
    public int register(DeliveryBoy d){

        int id = 0;

        try(Connection con = DBConnection.getConnection()){

            String sql =
            "INSERT INTO delivery_boys(name,phone,password,status,kyc_status) " +
            "VALUES(?,?,?,'OFFLINE','PENDING')";

            PreparedStatement ps =
            con.prepareStatement(
                sql,
                Statement.RETURN_GENERATED_KEYS
            );

            ps.setString(1, d.getName());
            ps.setString(2, d.getPhone());
            ps.setString(3, d.getPassword());

            ps.executeUpdate();

            ResultSet rs = ps.getGeneratedKeys();

            if(rs.next()){
                id = rs.getInt(1);
            }

        }catch(Exception e){
            e.printStackTrace();
        }

        return id;
    }
    public DeliveryBoy getDeliveryBoyById(int id){

        DeliveryBoy d = null;

        try{

            Connection con =
            DBConnection.getConnection();

            String sql =
            "SELECT * FROM delivery_boys WHERE id=?";

            PreparedStatement ps =
            con.prepareStatement(sql);

            ps.setInt(1,id);

            ResultSet rs =
            ps.executeQuery();

            if(rs.next()){

                d = new DeliveryBoy();

                d.setId(
                rs.getInt("id"));

                d.setName(
                rs.getString("name"));

                d.setPhone(
                rs.getString("phone"));

                d.setStatus(
                rs.getString("status"));

                d.setAvailabilityStatus(
                rs.getString(
                "availability_status"));

                d.setLoginTime(
                rs.getTimestamp(
                "login_time"));

                /* KYC */

                d.setAadhaar(
                rs.getString("aadhaar"));

                d.setPanNumber(
                rs.getString("pan_number"));

                d.setBankName(
                rs.getString("bank_name"));

                d.setAccountHolder(
                rs.getString("account_holder"));

                d.setAccountNumber(
                rs.getString("account_number"));

                d.setIfscCode(
                rs.getString("ifsc_code"));

                /* DOCUMENTS */

                d.setAadhaarFront(
                rs.getString("aadhaar_front"));

                d.setAadhaarBack(
                rs.getString("aadhaar_back"));

                d.setPanImage(
                rs.getString("pan_image"));

                d.setLicenseFront(
                rs.getString("license_front"));

                d.setLicenseBack(
                rs.getString("license_back"));

                d.setProfileImage(
                rs.getString("profile_image"));

                /* STATUS */

                d.setKycStatus(
                rs.getString("kyc_status"));

                /* REJECT REASON */

                d.setRejectReason(
                rs.getString("reject_reason"));

                /* WITHDRAWN AMOUNT */

                d.setWithdrawnAmount(

                rs.getDouble(
                "withdrawn_amount"));
            }

        }catch(Exception e){
            e.printStackTrace();
        }

        return d;
    }
    public void updateDeliveryBoyStatus(int id, String status){

        try(Connection con = DBConnection.getConnection()){

            String sql = "UPDATE delivery_boys SET status=? WHERE id=?";
            PreparedStatement ps = con.prepareStatement(sql);

            ps.setString(1, status);
            ps.setInt(2, id);

            ps.executeUpdate();

        }catch(Exception e){
            e.printStackTrace();
        }
    }
    public List<DeliveryBoy> getOnlineDeliveryBoys(){

        List<DeliveryBoy> list = new ArrayList<>();

        try(Connection con = DBConnection.getConnection()){

        	String sql =
        			"SELECT * FROM delivery_boys " +
        			"WHERE availability_status='ONLINE' " +
        			"AND kyc_status='APPROVED'";
            PreparedStatement ps = con.prepareStatement(sql);

            ResultSet rs = ps.executeQuery();

            while(rs.next()){

                DeliveryBoy d = new DeliveryBoy();

                d.setId(rs.getInt("id"));
                d.setName(rs.getString("name"));
                d.setPhone(rs.getString("phone"));
                d.setStatus(rs.getString("status"));

                list.add(d);
            }

        }catch(Exception e){
            e.printStackTrace();
        }

        return list;
    }
    public void submitCash(int deliveryBoyId, double amount){

        try(Connection con = DBConnection.getConnection()){

            String sql = "INSERT INTO cash_submissions(delivery_boy_id, amount) VALUES(?,?)";
            PreparedStatement ps = con.prepareStatement(sql);

            ps.setInt(1, deliveryBoyId);
            ps.setDouble(2, amount);

            ps.executeUpdate();

        }catch(Exception e){
            e.printStackTrace();
        }
    }
    public double getSubmittedCash(int deliveryBoyId){

        double total = 0;

        try(Connection con = DBConnection.getConnection()){

            String sql = "SELECT SUM(amount) FROM cash_submissions WHERE delivery_boy_id=?";
            PreparedStatement ps = con.prepareStatement(sql);

            ps.setInt(1, deliveryBoyId);

            ResultSet rs = ps.executeQuery();

            if(rs.next()){
                total = rs.getDouble(1);
            }

        }catch(Exception e){
            e.printStackTrace();
        }

        return total;
    }
    public double getTotalSettledAmount(int deliveryBoyId){

        double total = 0;

        try(Connection con = DBConnection.getConnection()){

            String sql = "SELECT SUM(amount) FROM settlements WHERE delivery_boy_id=?";
            PreparedStatement ps = con.prepareStatement(sql);

            ps.setInt(1, deliveryBoyId);

            ResultSet rs = ps.executeQuery();

            if(rs.next()){
                total = rs.getDouble(1);
            }

        }catch(Exception e){
            e.printStackTrace();
        }

        return total;
    }
    public double getTotalCashCollected(int deliveryBoyId){

        double total = 0;

        try{
            Connection con = DBConnection.getConnection();

            String sql =
            "SELECT SUM(total_amount) " +
            "FROM bills " +
            "WHERE delivery_boy_id=? " +
            "AND status='DELIVERED' " +
            "AND (payment_method='COD' OR payment_method='CASH')";

            PreparedStatement ps = con.prepareStatement(sql);

            ps.setInt(1, deliveryBoyId);

            ResultSet rs = ps.executeQuery();

            if(rs.next()){
                total = Math.floor(rs.getDouble(1));
            }

        }catch(Exception e){
            e.printStackTrace();
        }

        return total;
    }
    public void updateKyc(

    		int id,

    		String aadhaar,
    		String pan,

    		String bankName,
    		String accountHolder,
    		String accountNumber,
    		String ifsc,

    		String aadhaarFront,
    		String aadhaarBack,

    		String panImage,

    		String licenseFront,
    		String licenseBack,

    		String photo

    		){

    		    try{

    		        Connection con =
    		        DBConnection.getConnection();

    		        String sql =

    		        "UPDATE delivery_boys SET " +

    		        "aadhaar=?, " +
    		        "pan_number=?, " +

    		        "bank_name=?, " +
    		        "account_holder=?, " +
    		        "account_number=?, " +
    		        "ifsc_code=?, " +

    		        "aadhaar_front=?, " +
    		        "aadhaar_back=?, " +

    		        "pan_image=?, " +

    		        "license_front=?, " +
    		        "license_back=?, " +

    		        "profile_image=?, " +

    		        "kyc_status='PENDING' " +

    		        "WHERE id=?";

    		        PreparedStatement ps =
    		        con.prepareStatement(sql);

    		        ps.setString(1,aadhaar);
    		        ps.setString(2,pan);

    		        ps.setString(3,bankName);
    		        ps.setString(4,accountHolder);
    		        ps.setString(5,accountNumber);
    		        ps.setString(6,ifsc);

    		        ps.setString(7,aadhaarFront);
    		        ps.setString(8,aadhaarBack);

    		        ps.setString(9,panImage);

    		        ps.setString(10,licenseFront);
    		        ps.setString(11,licenseBack);

    		        ps.setString(12,photo);

    		        ps.setInt(13,id);

    		        ps.executeUpdate();

    		    }catch(Exception e){
    		        e.printStackTrace();
    		    }
    		}
    public List<DeliveryBoy> getPendingKyc(){

        List<DeliveryBoy> list =
        new ArrayList<>();

        try{

            Connection con =
            DBConnection.getConnection();

            String sql =

            "SELECT * FROM delivery_boys " +

            "WHERE kyc_status='PENDING'";

            PreparedStatement ps =
            con.prepareStatement(sql);

            ResultSet rs =
            ps.executeQuery();

            while(rs.next()){

                DeliveryBoy d =
                new DeliveryBoy();

                d.setId(
                rs.getInt("id"));

                d.setName(
                rs.getString("name"));

                d.setPhone(
                rs.getString("phone"));

                d.setAadhaar(
                rs.getString("aadhaar"));

                d.setPanNumber(
                rs.getString("pan_number"));

                d.setBankName(
                rs.getString("bank_name"));

                d.setAccountHolder(
                rs.getString("account_holder"));

                d.setAccountNumber(
                rs.getString("account_number"));

                d.setIfscCode(
                rs.getString("ifsc_code"));

                /* AADHAAR */

                d.setAadhaarFront(
                rs.getString("aadhaar_front"));

                d.setAadhaarBack(
                rs.getString("aadhaar_back"));

                /* PAN */

                d.setPanImage(
                rs.getString("pan_image"));

                /* LICENSE */

                d.setLicenseFront(
                rs.getString("license_front"));

                d.setLicenseBack(
                rs.getString("license_back"));

                /* PROFILE */

                d.setProfileImage(
                rs.getString("profile_image"));

                /* STATUS */

                d.setKycStatus(
                rs.getString("kyc_status"));

                list.add(d);
            }

        }catch(Exception e){
            e.printStackTrace();
        }

        return list;
    }
    public void approveKyc(int id){

        try{

            Connection con =
            DBConnection.getConnection();

            String sql =
            "UPDATE delivery_boys " +
            "SET kyc_status='APPROVED' " +
            "WHERE id=?";

            PreparedStatement ps =
            con.prepareStatement(sql);

            ps.setInt(1,id);

            ps.executeUpdate();

        }catch(Exception e){
            e.printStackTrace();
        }
    }
    public void rejectKyc(
    		int id,
    		String reason){

    		    try{

    		        Connection con =
    		        DBConnection.getConnection();

    		        String sql =

    		        "UPDATE delivery_boys SET " +

    		        "kyc_status='REJECTED', " +

    		        "reject_reason=? " +

    		        "WHERE id=?";

    		        PreparedStatement ps =
    		        con.prepareStatement(sql);

    		        ps.setString(1,reason);

    		        ps.setInt(2,id);

    		        ps.executeUpdate();

    		    }catch(Exception e){
    		        e.printStackTrace();
    		    }
    		}
    public void updateLoginTime(
    		int id){

    		    try(Connection con =
    		    DBConnection.getConnection()){

    		        String sql =

    		        "UPDATE delivery_boys SET " +

    		        "login_time=NOW() " +

    		        "WHERE id=?";

    		        PreparedStatement ps =
    		        con.prepareStatement(sql);

    		        ps.setInt(1,id);

    		        ps.executeUpdate();

    		    }catch(Exception e){
    		        e.printStackTrace();
    		    }
    		}
    public void updateAvailability(
            int id,
            String status){

        try(Connection con =
        DBConnection.getConnection()){

            System.out.println(
            "STATUS CHANGED TO = "
            + status);

            String sql =

            "UPDATE delivery_boys SET " +

            "availability_status=? " +

            "WHERE id=?";

            PreparedStatement ps =
            con.prepareStatement(sql);

            ps.setString(1,status);

            ps.setInt(2,id);

            ps.executeUpdate();

        }catch(Exception e){
            e.printStackTrace();
        }
    }
    public void insertSettlement(
    		int deliveryBoyId,
    		double amount,
    		String paymentId){

    		    try{

    		        Connection con =
    		        DBConnection.getConnection();

    		        String sql =
    		        "INSERT INTO cod_settlements(delivery_boy_id,amount,payment_id) VALUES(?,?,?)";

    		        PreparedStatement ps =
    		        con.prepareStatement(sql);

    		        ps.setInt(1, deliveryBoyId);

    		        ps.setDouble(2, amount);

    		        ps.setString(3, paymentId);

    		        ps.executeUpdate();

    		    }catch(Exception e){

    		        e.printStackTrace();
    		    }
    		}
    public void addSettlement(
    		int deliveryBoyId,
    		double amount,
    		String paymentId){

    		    try{

    		        Connection con =
    		        DBConnection.getConnection();

    		        String sql =
    		        "insert into settlements(delivery_boy_id,amount,payment_id,status) values(?,?,?,?)";

    		        PreparedStatement ps =
    		        con.prepareStatement(sql);

    		        ps.setInt(1, deliveryBoyId);
    		        ps.setDouble(2, amount);
    		        ps.setString(3, paymentId);
    		        ps.setString(4, "PAID");

    		        ps.executeUpdate();

    		    }catch(Exception e){
    		        e.printStackTrace();
    		    }
    		}
    public void rejectOrder(
    		int billId,
    		String reason)throws Exception{

    		Connection con =
    		DBConnection.getConnection();

    		PreparedStatement ps =
    		con.prepareStatement(

    		"update bills set status=?, reject_reason=? where bill_id=?");

    		ps.setString(1,"REJECTED");
    		ps.setString(2,reason);
    		ps.setInt(3,billId);

    		ps.executeUpdate();

    		}
    public boolean withdrawAmount(
    		int deliveryBoyId,
    		double amount)throws Exception{

    		Connection con =
    		DBConnection.getConnection();

    		/* TOTAL EARNINGS */

    		double balance =

    		getDeliveredOrders(
    		deliveryBoyId).size() * 50;

    		/* ALREADY WITHDRAWN */

    		PreparedStatement ps0 =
    		con.prepareStatement(

    		"SELECT withdrawn_amount " +

    		"FROM delivery_boys " +

    		"WHERE id=?");

    		ps0.setInt(1,deliveryBoyId);

    		ResultSet rs =
    		ps0.executeQuery();

    		double withdrawn = 0;

    		if(rs.next()){

    		withdrawn =

    		rs.getDouble(
    		"withdrawn_amount");

    		}

    		/* AVAILABLE BALANCE */

    		double available =

    		balance - withdrawn;

    		/* CHECK */

    		if(available >= amount){

    		/* UPDATE WITHDRAWN */

    		PreparedStatement ps =
    		con.prepareStatement(

    		"UPDATE delivery_boys SET " +

    		"withdrawn_amount=" +

    		"withdrawn_amount+? " +

    		"WHERE id=?");

    		ps.setDouble(1,amount);

    		ps.setInt(2,deliveryBoyId);

    		ps.executeUpdate();

    		/* SAVE HISTORY */

    		PreparedStatement ps2 =
    		con.prepareStatement(

    		"INSERT INTO " +

    		"delivery_withdrawals" +

    		"(delivery_boy_id," +

    		"amount,status) " +

    		"VALUES(?,?,?)");

    		ps2.setInt(1,deliveryBoyId);

    		ps2.setDouble(2,amount);

    		ps2.setString(3,"SUCCESS");

    		ps2.executeUpdate();

    		return true;

    		}

    		return false;

    		}
    public boolean hasActiveSlot(int deliveryBoyId){

        boolean active = false;

        try{

            Connection con =
            DBConnection.getConnection();

            LocalDate today =
            LocalDate.now();

            LocalTime now =
            LocalTime.now();

            int hour =
            now.getHour();

            System.out.println(
            "CURRENT HOUR = " + hour);

            /* CURRENT SLOT */

            String currentSlot = "";

            if(hour >= 0 && hour < 2)
                currentSlot = "12 AM";

            else if(hour >= 2 && hour < 4)
                currentSlot = "2 AM";

            else if(hour >= 4 && hour < 6)
                currentSlot = "4 AM";

            else if(hour >= 6 && hour < 8)
                currentSlot = "6 AM";

            else if(hour >= 8 && hour < 10)
                currentSlot = "8 AM";

            else if(hour >= 10 && hour < 12)
                currentSlot = "10 AM";

            else if(hour >= 12 && hour < 14)
                currentSlot = "12 PM";

            else if(hour >= 14 && hour < 16)
                currentSlot = "2 PM";

            else if(hour >= 16 && hour < 18)
                currentSlot = "4 PM";

            else if(hour >= 18 && hour < 20)
                currentSlot = "6 PM";

            else if(hour >= 20 && hour < 22)
                currentSlot = "8 PM";

            else
                currentSlot = "10 PM";

            System.out.println(
            "CURRENT SLOT = " + currentSlot);

            PreparedStatement ps =
            con.prepareStatement(

            "SELECT * FROM delivery_slots " +
            "WHERE delivery_boy_id=? " +
            "AND slot_date=? " +
            "AND slot_start=? " +
            "AND status='BOOKED'"

            );

            ps.setInt(1, deliveryBoyId);
            ps.setDate(2, java.sql.Date.valueOf(today));
            ps.setString(3, currentSlot);

            System.out.println(
            "ID=" + deliveryBoyId +
            " DATE=" + today +
            " SLOT=" + currentSlot
            );

            ResultSet rs =
            ps.executeQuery();

            active = rs.next();

            System.out.println(
            "HAS SLOT = " + active
            );

        }catch(Exception e){

            e.printStackTrace();
        }

        return active;
    }
    public void updateSlotAfterDelivery(
    		int deliveryBoyId){

    		try{
    			
    			System.out.println(
    					"UPDATE SLOT RUNNING : "
    					+ deliveryBoyId
    					);

    		Connection con =
    		DBConnection.getConnection();

    		LocalDate today =
    		LocalDate.now();

    		/* UPDATE DELIVERY COUNT */

    		PreparedStatement ps =

    		con.prepareStatement(

    		"UPDATE delivery_slots " +

    		"SET orders_completed = " +

    		"orders_completed + 1 " +

    		"WHERE delivery_boy_id=? " +

    		"AND slot_date=? " +

    		"ORDER BY id DESC LIMIT 1"

    		);

    		ps.setInt(1, deliveryBoyId);

    		ps.setString(2, today.toString());

    		ps.executeUpdate();
    		
    		System.out.println(
    				"ROWS UPDATED : "
    				+ ps.getUpdateCount()
    				);

    		/* FETCH UPDATED DATA */

    		PreparedStatement ps2 =

    		con.prepareStatement(

    		"SELECT orders_completed, " +

    		"break_minutes " +

    		"FROM delivery_slots " +

    		"WHERE delivery_boy_id=? " +

    		"AND slot_date=? " +

    		"ORDER BY id DESC LIMIT 1"

    		);

    		ps2.setInt(1, deliveryBoyId);

    		ps2.setString(2, today.toString());

    		ResultSet rs =
    		ps2.executeQuery();

    		if(rs.next()){

    		int completed =
    		rs.getInt(
    		"orders_completed"
    		);

    		int breakMinutes =
    		rs.getInt(
    		"break_minutes"
    		);

    		/* INCENTIVE */

    		if(breakMinutes < 10){

    		int incentive = 0;

    		if(completed >= 20)
    		incentive = 300;

    		else if(completed >= 15)
    		incentive = 150;

    		else if(completed >= 10)
    		incentive = 80;

    		else if(completed >= 5)
    		incentive = 30;

    		/* UPDATE INCENTIVE */

    		PreparedStatement ps3 =

    		con.prepareStatement(

    		"UPDATE delivery_slots " +

    		"SET incentive=? " +

    		"WHERE delivery_boy_id=? " +

    		"AND slot_date=? " +

    		"ORDER BY id DESC LIMIT 1"

    		);

    		ps3.setInt(1, incentive);

    		ps3.setInt(2, deliveryBoyId);

    		ps3.setString(3, today.toString());

    		ps3.executeUpdate();

    		}

    		}

    		}catch(Exception e){

    		e.printStackTrace();

    		}

    		}
    public void updateLogoutTime(
    		int id){

    		    try{

    		        Connection con =
    		        DBConnection.getConnection();

    		        PreparedStatement ps =
    		        con.prepareStatement(

    		        "UPDATE delivery_boys " +

    		        "SET availability_status='OFFLINE', " +

    		        "logout_time=NOW() " +

    		        "WHERE id=?"

    		        );

    		        ps.setInt(1,id);

    		        ps.executeUpdate();

    		    }
    		    catch(Exception e){

    		        e.printStackTrace();
    		    }
    		}
    public boolean reportIssue(

    		int staffId,
    		int billId,
    		String issueType,
    		String description

    		){

    		    boolean f = false;

    		    try{

    		        Connection con =
    		        DBConnection.getConnection();

    		        String customerName = "";
    		        String customerPhone = "";
    		        String address = "";

    		        /* FETCH CUSTOMER DETAILS */

    		        PreparedStatement orderPs =
    		        con.prepareStatement(

    		        "SELECT b.address, " +

    		        "c.name, " +

    		        "c.phone " +

    		        "FROM bills b " +

    		        "INNER JOIN customer c " +

    		        "ON b.customer_id = c.id " +

    		        "WHERE b.bill_id=?"

    		        );

    		        orderPs.setInt(1, billId);

    		        ResultSet rs =
    		        orderPs.executeQuery();

    		        if(rs.next()){

    		            customerName =
    		            rs.getString("name");

    		            customerPhone =
    		            rs.getString("phone");

    		            address =
    		            rs.getString("address");
    		        }

    		        /* INSERT TICKET */

    		        String sql =

    		        "INSERT INTO support_tickets(" +

    		        "staff_id," +
    		        "issue_type," +
    		        "description," +
    		        "status," +
    		        "bill_id," +
    		        "customer_name," +
    		        "customer_phone," +
    		        "address" +

    		        ") VALUES(?,?,?,?,?,?,?,?)";

    		        PreparedStatement ps =
    		        con.prepareStatement(sql);

    		        ps.setInt(1, staffId);

    		        ps.setString(2, issueType);

    		        ps.setString(3, description);

    		        ps.setString(4, "OPEN");

    		        ps.setInt(5, billId);

    		        ps.setString(6, customerName);

    		        ps.setString(7, customerPhone);

    		        ps.setString(8, address);

    		        int i =
    		        ps.executeUpdate();

    		        if(i > 0){

    		            f = true;
    		        }

    		        rs.close();
    		        orderPs.close();

    		        ps.close();
    		        con.close();

    		    }catch(Exception e){

    		        e.printStackTrace();
    		    }

    		    return f;
    		}
    
}