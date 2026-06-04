package com.sibs.dao;

import java.sql.*;
import java.util.*;

import com.sibs.model.Bill;
import com.sibs.model.BillItem;
import com.sibs.model.Customer;
import com.sibs.model.DeliveryBoy;
import com.sibs.util.DBConnection;

public class BillDAO {

    /* ================= SAVE BILL ================= */
	public int saveBill(Bill bill){

	    int billId = 0;

	    try{
	        Connection con = DBConnection.getConnection();

	        // 🔥 UPDATED SQL (paid_amount added)
	        String sql = "INSERT INTO bills(" +
	                "customer_id, subtotal, discount, tax, total_amount, " +
	                "payment_method, payment_id, address, status, expected_delivery, paid_amount" +
	                ") VALUES(?,?,?,?,?,?,?,?,?,?,?)";

	        PreparedStatement ps = con.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS);

	        ps.setInt(1, bill.getCustomerId());
	        ps.setDouble(2, bill.getSubtotal());
	        ps.setDouble(3, bill.getDiscount());
	        ps.setDouble(4, bill.getTax());
	        ps.setDouble(5, bill.getTotalAmount());

	        ps.setString(6, bill.getPaymentMethod());
	        ps.setString(7, bill.getPaymentId());
	        ps.setString(8, bill.getAddress());
	        ps.setString(9, bill.getStatus());

	        // 🔥 expected delivery
	        if(bill.getExpectedDelivery() != null){
	            ps.setDate(10, new java.sql.Date(bill.getExpectedDelivery().getTime()));
	        }else{
	            ps.setDate(10, null);
	        }

	        // 🔥 MOST IMPORTANT (refund fix)
	        ps.setDouble(11, bill.getPaidAmount());

	        ps.executeUpdate();

	        ResultSet rs = ps.getGeneratedKeys();
	        if(rs.next()){
	            billId = rs.getInt(1);
	        }

	    }catch(Exception e){
	        e.printStackTrace();
	    }

	    return billId;
	}

    /* ================= SAVE BILL ITEMS ================= */
    public void saveBillItems(int billId, List<BillItem> items){

        try{
            Connection con = DBConnection.getConnection();

            String sql = "INSERT INTO bill_items(bill_id,product_id,quantity,price,total_price) VALUES(?,?,?,?,?)";

            PreparedStatement ps = con.prepareStatement(sql);

            for(BillItem item : items){

                ps.setInt(1, billId);
                ps.setInt(2, item.getProductId());
                ps.setInt(3, item.getQuantity());
                ps.setDouble(4, item.getPrice());
                ps.setDouble(5, item.getTotalPrice());

                ps.addBatch();
            }

            ps.executeBatch();

        }catch(Exception e){
            e.printStackTrace();
        }
    }

    /* ================= GET BILL BY ID ================= */
    public Bill getBillById(int billId){

    	Bill bill = null;

    	try{

    	Connection con =
    	DBConnection.getConnection();

    	String sql =

    	"SELECT * FROM bills " +

    	"WHERE bill_id=?";

    	PreparedStatement ps =
    	con.prepareStatement(sql);

    	ps.setInt(1, billId);

    	ResultSet rs =
    	ps.executeQuery();

    	if(rs.next()){

    	bill = new Bill();

    	bill.setBillId(
    	rs.getInt("bill_id")
    	);

    	bill.setCustomerId(
    	rs.getInt("customer_id")
    	);

    	bill.setSubtotal(
    	rs.getDouble("subtotal")
    	);

    	bill.setDiscount(
    	rs.getDouble("discount")
    	);

    	bill.setTax(
    	rs.getDouble("tax")
    	);

    	bill.setTotalAmount(
    	rs.getDouble("total_amount")
    	);

    	bill.setPaymentMethod(
    	rs.getString("payment_method")
    	);

    	bill.setPaymentId(
    	rs.getString("payment_id")
    	);

    	bill.setBillDate(
    	rs.getTimestamp("bill_date")
    	);

    	bill.setAddress(
    	rs.getString("address")
    	);

    	bill.setStatus(
    	rs.getString("status")
    	);

    	/* 🔥 IMPORTANT */

    	bill.setDeliveryBoyId(
    	rs.getInt("delivery_boy_id")
    	);

    	bill.setExpectedDelivery(
    	rs.getDate("expected_delivery")
    	);

    	bill.setRefundAmount(
    	rs.getDouble("refund_amount")
    	);

    	bill.setPaidAmount(
    	rs.getDouble("paid_amount")
    	);

    	bill.setOtp(
    	rs.getString("otp")
    	);
    	bill.setCancelType(
    			rs.getString("cancel_type")
    			);

//    	bill.setPaymentStatus(
//    	rs.getString("payment_status")
//    	);
//
//    	bill.setPaymentMode(
//    	rs.getString("payment_mode")
//    	);

    	}

    	}catch(Exception e){

    	e.printStackTrace();

    	}

    	return bill;

    	}

    /* ================= GET BILL ITEMS ================= */
    public List<BillItem> getBillItems(int billId){

        List<BillItem> list = new ArrayList<>();

        try{
            Connection con = DBConnection.getConnection();

            String sql = "SELECT * FROM bill_items WHERE bill_id=?";
            PreparedStatement ps = con.prepareStatement(sql);
            ps.setInt(1, billId);

            ResultSet rs = ps.executeQuery();

            while(rs.next()){

                BillItem item = new BillItem();

                item.setProductId(rs.getInt("product_id"));
                item.setQuantity(rs.getInt("quantity"));
                item.setPrice(rs.getDouble("price"));
                item.setTotalPrice(rs.getDouble("total_price"));

                list.add(item);
            }

        }catch(Exception e){
            e.printStackTrace();
        }

        return list;
    }

    /* ================= GET ALL BILLS ================= */
    public List<Bill> getAllBills(){

        List<Bill> list = new ArrayList<>();

        try{
            Connection con = DBConnection.getConnection();

            String sql = "SELECT * FROM bills ORDER BY bill_id ASC";
            PreparedStatement ps = con.prepareStatement(sql);

            ResultSet rs = ps.executeQuery();

            while(rs.next()){

                Bill bill = new Bill();

                bill.setBillId(rs.getInt("bill_id"));
                bill.setCustomerId(rs.getInt("customer_id"));
                bill.setSubtotal(rs.getDouble("subtotal"));
                bill.setDiscount(rs.getDouble("discount"));
                bill.setTax(rs.getDouble("tax"));
                bill.setTotalAmount(rs.getDouble("total_amount"));

                bill.setPaymentMethod(rs.getString("payment_method"));
                bill.setPaymentId(rs.getString("payment_id"));

                bill.setBillDate(rs.getTimestamp("bill_date"));
                bill.setAddress(rs.getString("address"));
                bill.setStatus(rs.getString("status"));

                // ✅ NEW LINE
                bill.setExpectedDelivery(rs.getDate("expected_delivery"));
                bill.setCancelType(
                	    rs.getString("cancel_type")
                	);

                list.add(bill);
            }

        }catch(Exception e){
            e.printStackTrace();
        }

        return list;
    }
    public Customer getCustomerById(int id){

        Customer c = null;

        try{
            Connection con = DBConnection.getConnection();

            String sql = "SELECT * FROM customers WHERE customer_id=?";
            PreparedStatement ps = con.prepareStatement(sql);
            ps.setInt(1, id);

            ResultSet rs = ps.executeQuery();

            if(rs.next()){
                c = new Customer();
                c.setCustomerId(rs.getInt("customer_id"));
                c.setName(rs.getString("name"));
            }

        }catch(Exception e){
            e.printStackTrace();
        }

        return c;
    }
    public double getTotalRevenue(){

        double total = 0;

        try{
            Connection con = DBConnection.getConnection();

            // 🔥 ONLY SUCCESSFUL DELIVERED ORDERS
            String sql = "SELECT SUM(total_amount) FROM bills WHERE status='DELIVERED'";

            PreparedStatement ps = con.prepareStatement(sql);

            ResultSet rs = ps.executeQuery();

            if(rs.next()){
                total = rs.getDouble(1);
            }

        }catch(Exception e){
            e.printStackTrace();
        }

        return total;
    }
    public void cancelOrder(int billId){

        try{
            Connection con = DBConnection.getConnection();

            String sql = "UPDATE bills SET status=? WHERE bill_id=?";
            PreparedStatement ps = con.prepareStatement(sql);

            ps.setString(1, "CANCELLED");
            ps.setInt(2, billId);

            ps.executeUpdate();

        }catch(Exception e){
            e.printStackTrace();
        }
    }
    public int getTotalProductsSold(){

        int total = 0;

        try{
            Connection con = DBConnection.getConnection();

            // 🔥 only successful orders count cheyyali
            String sql = "SELECT SUM(quantity) FROM bill_items " +
                         "WHERE bill_id IN (SELECT bill_id FROM bills WHERE status='PLACED' OR status='DELIVERED')";

            PreparedStatement ps = con.prepareStatement(sql);

            ResultSet rs = ps.executeQuery();

            if(rs.next()){
                total = rs.getInt(1);
            }

        }catch(Exception e){
            e.printStackTrace();
        }

        return total;
    }
    public int getTotalBills(){

        int count = 0;

        try{
            Connection con = DBConnection.getConnection();

            // 🔥 count only valid orders
            String sql = "SELECT COUNT(*) FROM bills WHERE status!='FAILED'";
            PreparedStatement ps = con.prepareStatement(sql);

            ResultSet rs = ps.executeQuery();

            if(rs.next()){
                count = rs.getInt(1);
            }

        }catch(Exception e){
            e.printStackTrace();
        }

        return count;
    }
    public List<Bill> getBillsByDate(java.sql.Date date){

        List<Bill> list = new ArrayList<>();

        try{
            Connection con = DBConnection.getConnection();

            // 🔥 match only date (ignore time)
            String sql = "SELECT * FROM bills WHERE DATE(bill_date)=?";
            PreparedStatement ps = con.prepareStatement(sql);

            ps.setDate(1, date);

            ResultSet rs = ps.executeQuery();

            while(rs.next()){

                Bill b = new Bill();

                b.setBillId(rs.getInt("bill_id"));
                b.setCustomerId(rs.getInt("customer_id"));
                b.setTotalAmount(rs.getDouble("total_amount"));
                b.setStatus(rs.getString("status"));
                b.setBillDate(rs.getTimestamp("bill_date"));

                list.add(b);
            }

        }catch(Exception e){
            e.printStackTrace();
        }

        return list;
    }
    public void updatePaymentStatus(int billId, String paymentId, String status){
        try{
            Connection con = DBConnection.getConnection();

            String sql = "UPDATE bills SET payment_id=?, status=? WHERE bill_id=?";
            PreparedStatement ps = con.prepareStatement(sql);

            ps.setString(1, paymentId);
            ps.setString(2, status);
            ps.setInt(3, billId);

            ps.executeUpdate();

        }catch(Exception e){
            e.printStackTrace();
        }
    }
    public String getBillStatus(int billId) {

        String status = null;

        try (Connection con = DBConnection.getConnection()) {

            String sql = "SELECT status FROM bills WHERE bill_id=?";
            PreparedStatement ps = con.prepareStatement(sql);

            ps.setInt(1, billId);

            ResultSet rs = ps.executeQuery();

            if (rs.next()) {
                status = rs.getString("status");
            }

        } catch (Exception e) {
            e.printStackTrace();
        }

        return status;
    }
    public void updateStatus(int billId, String status) {

        try (Connection con = DBConnection.getConnection()) {

            String sql = "UPDATE bills SET status=? WHERE bill_id=?";
            PreparedStatement ps = con.prepareStatement(sql);

            ps.setString(1, status);
            ps.setInt(2, billId);

            ps.executeUpdate();

        } catch (Exception e) {
            e.printStackTrace();
        }
    }
    public List<Bill> getBillsByCustomer(int customerId){

        List<Bill> list = new ArrayList<>();

        try(Connection con = DBConnection.getConnection()){

            String sql = "SELECT * FROM bills WHERE customer_id=? ORDER BY bill_date DESC";
            PreparedStatement ps = con.prepareStatement(sql);

            ps.setInt(1, customerId);

            ResultSet rs = ps.executeQuery();

            while(rs.next()){

                Bill b = new Bill();

                b.setBillId(rs.getInt("bill_id"));
                b.setCustomerId(rs.getInt("customer_id"));
                b.setTotalAmount(rs.getDouble("total_amount"));
                b.setStatus(rs.getString("status"));
                b.setBillDate(rs.getTimestamp("bill_date"));

                // 🔥 FIX (VERY IMPORTANT)
                b.setPaymentId(rs.getString("payment_id"));

                b.setOtp(rs.getString("otp"));
                b.setPaymentMethod(rs.getString("payment_method"));

                list.add(b);
            }

        }catch(Exception e){
            e.printStackTrace();
        }

        return list;
    }
    public void updatePaymentId(int billId, String paymentId){

        try(Connection con = DBConnection.getConnection()){

            String sql = "UPDATE bills SET payment_id=? WHERE bill_id=?";
            PreparedStatement ps = con.prepareStatement(sql);

            ps.setString(1, paymentId);
            ps.setInt(2, billId);

            ps.executeUpdate();

        }catch(Exception e){
            e.printStackTrace();
        }
    }
    public List<BillItem> getBillItemsByBillId(int billId){

        List<BillItem> list = new ArrayList<>();

        String sql = "SELECT * FROM bill_items WHERE bill_id = ?";

        try(Connection con = DBConnection.getConnection();
            PreparedStatement ps = con.prepareStatement(sql)){

            ps.setInt(1, billId);

            ResultSet rs = ps.executeQuery();

            while(rs.next()){

                BillItem item = new BillItem();

                item.setBillId(rs.getInt("bill_id"));
                item.setProductId(rs.getInt("product_id"));
                item.setQuantity(rs.getInt("quantity"));
                item.setPrice(rs.getDouble("price"));
                item.setTotalPrice(rs.getDouble("total_price"));

                list.add(item);
            }

        }catch(Exception e){
            e.printStackTrace();
        }

        return list;
    }
    public void assignDeliveryBoy(int billId, int deliveryBoyId) {

        try {
        	Connection con = DBConnection.getConnection();

            String sql = "UPDATE bills SET delivery_boy_id=?, status='ASSIGNED' WHERE bill_id=?";
            PreparedStatement ps = con.prepareStatement(sql);

            ps.setInt(1, deliveryBoyId);
            ps.setInt(2, billId);

            ps.executeUpdate();

        } catch (Exception e) {
            e.printStackTrace();
        }
    }
    public List<BillItem> getAllSoldProducts() {

        List<BillItem> list = new ArrayList<>();

        try {
            Connection con = DBConnection.getConnection();

            String sql = "SELECT * FROM bill_items";
            PreparedStatement ps = con.prepareStatement(sql);

            ResultSet rs = ps.executeQuery();

            while (rs.next()) {

                BillItem item = new BillItem();

                item.setBillId(rs.getInt("bill_id"));
                item.setProductId(rs.getInt("product_id"));
                item.setQuantity(rs.getInt("quantity"));
                item.setPrice(rs.getDouble("price"));

                list.add(item);
            }

        } catch (Exception e) {
            e.printStackTrace();
        }

        return list;
    }
 // 🔥 SAVE OTP
    public void updateOtp(int billId, String otp){
        try(Connection con = DBConnection.getConnection()){
            String sql = "UPDATE bills SET otp=? WHERE bill_id=?";
            PreparedStatement ps = con.prepareStatement(sql);
            ps.setString(1, otp);
            ps.setInt(2, billId);
            ps.executeUpdate();
        }catch(Exception e){
            e.printStackTrace();
        }
    }

    // 🔥 GET OTP
    public String getOtp(int billId){
        String otp = null;
        try(Connection con = DBConnection.getConnection()){
            String sql = "SELECT otp FROM bills WHERE bill_id=?";
            PreparedStatement ps = con.prepareStatement(sql);
            ps.setInt(1, billId);
            ResultSet rs = ps.executeQuery();
            if(rs.next()){
                otp = rs.getString("otp");
            }
        }catch(Exception e){
            e.printStackTrace();
        }
        return otp;
    }

    // 🔥 UPDATE PAYMENT MODE
    public void updatePaymentMode(int billId, String mode){
        try(Connection con = DBConnection.getConnection()){
            String sql = "UPDATE bills SET payment_method=? WHERE bill_id=?";
            PreparedStatement ps = con.prepareStatement(sql);
            ps.setString(1, mode);
            ps.setInt(2, billId);
            ps.executeUpdate();
        }catch(Exception e){
            e.printStackTrace();
        }
    }
 // ================= ORDER STATUS + HISTORY =================
    public void updateOrderStatus(int billId, String status){

        try{
            Connection con = DBConnection.getConnection();

            // ✅ Update bill status
            String sql = "UPDATE bills SET status=? WHERE bill_id=?";
            PreparedStatement ps = con.prepareStatement(sql);

            ps.setString(1, status);
            ps.setInt(2, billId);

            ps.executeUpdate();

            // ✅ Insert into order_status_history
            String historySql = "INSERT INTO order_status_history(order_id, status) VALUES (?, ?)";
            PreparedStatement ps2 = con.prepareStatement(historySql);

            ps2.setInt(1, billId);   // 🔥 billId = order_id
            ps2.setString(2, status);

            ps2.executeUpdate();

        }catch(Exception e){
            e.printStackTrace();
        }
    }
    public List<Bill> getDeliveredOrders(){

        List<Bill> list = new ArrayList<>();

        try{
            Connection con = DBConnection.getConnection();

            String sql = "SELECT * FROM bills WHERE status='DELIVERED' ORDER BY bill_id DESC";
            PreparedStatement ps = con.prepareStatement(sql);

            ResultSet rs = ps.executeQuery();

            while(rs.next()){

                Bill b = new Bill();

                b.setBillId(rs.getInt("bill_id"));
                b.setCustomerId(rs.getInt("customer_id"));
                b.setTotalAmount(rs.getDouble("total_amount"));
                b.setStatus(rs.getString("status"));
                b.setBillDate(rs.getTimestamp("bill_date"));
                b.setAddress(rs.getString("address"));
                b.setPaymentMethod(rs.getString("payment_method"));

                list.add(b);
            }

        }catch(Exception e){
            e.printStackTrace();
        }

        return list;
    }
    public List<Bill> getAllOrders() {

        List<Bill> list = new ArrayList<>();

        try {
            Connection con = DBConnection.getConnection();

            String query = "SELECT * FROM bills ORDER BY bill_id ASC";
            PreparedStatement ps = con.prepareStatement(query);
            ResultSet rs = ps.executeQuery();

            while (rs.next()) {
                Bill b = new Bill();

                b.setBillId(rs.getInt("bill_id"));
                b.setAddress(rs.getString("address"));
                b.setStatus(rs.getString("status"));

                list.add(b);
            }

        } catch (Exception e) {
            e.printStackTrace();
        }

        return list;
    }
    public void updateRefundAmount(int billId, double amount){
        try{
            Connection con = DBConnection.getConnection();
            PreparedStatement ps = con.prepareStatement(
                "UPDATE bills SET refund_amount=? WHERE bill_id=?"
            );
            ps.setDouble(1, amount);
            ps.setInt(2, billId);
            ps.executeUpdate();
        }catch(Exception e){
            e.printStackTrace();
        }
    }
    public List<Bill> getRefundedOrders(){

        List<Bill> list = new ArrayList<>();

        try{
            Connection con = DBConnection.getConnection();

            PreparedStatement ps = con.prepareStatement(
                "SELECT * FROM bills WHERE status='REFUNDED' ORDER BY bill_id DESC"
            );

            ResultSet rs = ps.executeQuery();

            while(rs.next()){
                Bill b = new Bill();

                b.setBillId(rs.getInt("bill_id"));
                b.setCustomerId(rs.getInt("customer_id"));
                b.setTotalAmount(rs.getDouble("total_amount"));
                b.setPaymentId(rs.getString("payment_id"));
                b.setBillDate(rs.getTimestamp("bill_date"));

                list.add(b);
            }

        }catch(Exception e){
            e.printStackTrace();
        }

        return list;
    }
    public List<Bill> getCancelRequests() {

        List<Bill> list = new ArrayList<>();

        try {
            Connection con = DBConnection.getConnection();

            String sql = "SELECT * FROM bills WHERE status='CANCEL_REQUESTED'";
            PreparedStatement ps = con.prepareStatement(sql);

            ResultSet rs = ps.executeQuery();

            while (rs.next()) {

                Bill b = new Bill();

                b.setBillId(rs.getInt("bill_id"));
                b.setTotalAmount(rs.getDouble("total_amount"));
                b.setStatus(rs.getString("status"));
                b.setBillDate(rs.getTimestamp("bill_date"));
                b.setCancelReason(rs.getString("cancel_reason"));

                list.add(b);
            }

            rs.close();
            ps.close();
            con.close();

        } catch (Exception e) {
            e.printStackTrace();
        }

        return list;
    }
    public int getTotalOrders() {

        int count = 0;

        try(Connection con = DBConnection.getConnection()){

            String sql = "SELECT COUNT(*) FROM bills";
            PreparedStatement ps = con.prepareStatement(sql);

            ResultSet rs = ps.executeQuery();

            if(rs.next()){
                count = rs.getInt(1);
            }

        }catch(Exception e){
            e.printStackTrace();
        }

        return count;
    }
    public int getFailedOrders() {

        int count = 0;

        try(Connection con = DBConnection.getConnection()){

            String sql = "SELECT COUNT(*) FROM bills WHERE status='FAILED'";
            PreparedStatement ps = con.prepareStatement(sql);

            ResultSet rs = ps.executeQuery();

            if(rs.next()){
                count = rs.getInt(1);
            }

        }catch(Exception e){
            e.printStackTrace();
        }

        return count;
    }
    public int getCancelledOrders() {

        int count = 0;

        try(Connection con = DBConnection.getConnection()){

            String sql = "SELECT COUNT(*) FROM bills WHERE status LIKE '%CANCELLED%'";
            PreparedStatement ps = con.prepareStatement(sql);

            ResultSet rs = ps.executeQuery();

            if(rs.next()){
                count = rs.getInt(1);
            }

        }catch(Exception e){
            e.printStackTrace();
        }

        return count;
    }
    public Map<String, Double> getDailyRevenue() {

        Map<String, Double> map = new LinkedHashMap<>();

        try(Connection con = DBConnection.getConnection()){

            String sql = "SELECT DATE(bill_date) as day, SUM(total_amount) as total " +
                         "FROM bills WHERE status='DELIVERED' " +
                         "GROUP BY DATE(bill_date) ORDER BY day";

            PreparedStatement ps = con.prepareStatement(sql);
            ResultSet rs = ps.executeQuery();

            while(rs.next()){
                map.put(rs.getString("day"), rs.getDouble("total"));
            }

        }catch(Exception e){
            e.printStackTrace();
        }

        return map;
    }
    public List<Bill> getBillsByStatus(String status){

        List<Bill> list = new ArrayList<>();

        try{
            Connection con = DBConnection.getConnection();

            String sql = "SELECT * FROM bills WHERE status=? ORDER BY bill_id DESC";
            PreparedStatement ps = con.prepareStatement(sql);

            ps.setString(1, status);

            ResultSet rs = ps.executeQuery();

            while(rs.next()){

                Bill b = new Bill();

                b.setBillId(rs.getInt("bill_id"));
                b.setCustomerId(rs.getInt("customer_id"));
                b.setTotalAmount(rs.getDouble("total_amount"));
                b.setStatus(rs.getString("status"));
                b.setBillDate(rs.getTimestamp("bill_date"));
                b.setAddress(rs.getString("address"));

                list.add(b);
            }

            rs.close();
            ps.close();
            con.close();

        }catch(Exception e){
            e.printStackTrace();
        }

        return list;
    }
    public Map<String, Integer> getOrderSummary(){

        Map<String, Integer> map = new LinkedHashMap<>();

        try{
            Connection con = DBConnection.getConnection();

            String sql = 
            "SELECT " +
            "CASE " +
            " WHEN status='DELIVERED' THEN 'Delivered' " +
            " WHEN status LIKE '%CANCELLED%' THEN 'Cancelled' " +
            " WHEN status='FAILED' THEN 'Failed' " +
            " WHEN status='REFUNDED' THEN 'Refunded' " +   // 🔥 ADDED
            " END as type, COUNT(*) as total " +
            "FROM bills " +
            "WHERE status IN ('DELIVERED','FAILED','REFUNDED') " +  // 🔥 ADDED
            " OR status LIKE '%CANCELLED%' " +
            "GROUP BY type";

            PreparedStatement ps = con.prepareStatement(sql);
            ResultSet rs = ps.executeQuery();

            while(rs.next()){
                map.put(rs.getString("type"), rs.getInt("total"));
            }

        }catch(Exception e){
            e.printStackTrace();
        }

        return map;
    }
    
    public void updateCancelType(
            int billId,
            String cancelType) {

        try {

            Connection con =
                    DBConnection.getConnection();

            PreparedStatement ps =
                    con.prepareStatement(

                    "UPDATE bills " +
                    "SET cancel_type=? " +
                    "WHERE bill_id=?"

                    );

            ps.setString(1, cancelType);
            ps.setInt(2, billId);

            ps.executeUpdate();

        } catch(Exception e) {

            e.printStackTrace();
        }
    }

}