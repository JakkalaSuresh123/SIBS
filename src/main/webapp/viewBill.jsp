<%@ page import="java.util.*" %>
<%@ page import="com.sibs.dao.*" %>
<%@ page import="com.sibs.model.*" %>
<%@ page import="java.text.*" %>
<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>

<%
int billId = Integer.parseInt(request.getParameter("billId"));

BillDAO billDAO = new BillDAO();
ProductDAO productDAO = new ProductDAO();
CustomerDAO cdao = new CustomerDAO();

Bill bill = billDAO.getBillById(billId);
Customer cust = cdao.getCustomerById(bill.getCustomerId());

List<BillItem> items = billDAO.getBillItemsByBillId(billId);

DecimalFormat df = new DecimalFormat("0.00");
SimpleDateFormat sdf = new SimpleDateFormat("dd MMM yyyy, hh:mm a");

String status = bill.getStatus();
String payment = bill.getPaymentMethod();
%>

<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>Invoice</title>

<style>
*{margin:0;padding:0;box-sizing:border-box;font-family:Segoe UI;}
body{background:#f5f7fa;padding:25px;}
.container{background:white;padding:25px;border-radius:12px;box-shadow:0 8px 20px rgba(0,0,0,0.1);max-width:900px;margin:auto;}
.header{background:#111827;color:white;padding:15px;border-radius:8px;display:flex;justify-content:space-between;}
.section{display:flex;gap:15px;margin-top:20px;}
.box{flex:1;padding:15px;border-radius:10px;border:1px solid #e5e7eb;}
.box-title{font-weight:600;margin-bottom:10px;padding:6px;border-radius:6px;color:white;}
.seller .box-title{background:#16a34a;}
.customer .box-title{background:#9333ea;}
.shipping .box-title{background:#ea580c;}
.status{margin-top:15px;padding:10px;border-radius:6px;text-align:center;font-weight:600;background:#dbeafe;}
.progress-line{width:100%;height:4px;background:#e5e7eb;margin:20px 0;}
.progress-fill{height:4px;background:#22c55e;}
table{width:100%;margin-top:20px;border-collapse:collapse;}
th{background:#1f2937;color:white;padding:12px;}
td{padding:12px;text-align:center;border-bottom:1px solid #eee;}
.product-img{width:50px;height:50px;border-radius:6px;}
.total-box{margin-top:20px;margin-left:auto;width:300px;background:#f9fafb;padding:15px;border-radius:10px;}
.row{display:flex;justify-content:space-between;margin-bottom:8px;}
.final{display:flex;justify-content:space-between;background:#16a34a;color:white;padding:10px;border-radius:8px;}
.btn{margin-top:20px;background:#111827;color:white;padding:10px 20px;border:none;border-radius:6px;cursor:pointer;}
</style>

<script>
function printBill(){
    window.print();
}
</script>

</head>

<body>

<div class="container">

<div class="header">
<div>SIBS Grocery Shop</div>
<div>
Bill ID: <%=bill.getBillId()%><br>
Date: <%= sdf.format(bill.getBillDate()) %>
</div>
</div>

<div class="section">

<div class="box seller">
<div class="box-title">Seller</div>
SIBS Grocery Shop<br>Madanapalli
</div>

<div class="box customer">
<div class="box-title">Customer</div>
Name: <%= cust != null ? cust.getName() : "Unknown" %><br>
Payment: <%=payment%><br>
Status: <%=status%><br>
Expected Delivery:
<%= bill.getExpectedDelivery()!=null 
? new SimpleDateFormat("dd MMM yyyy").format(bill.getExpectedDelivery()) 
: "-" %>
</div>

<div class="box shipping">
<div class="box-title">Address</div>
<%=bill.getAddress()%>
</div>

</div>

<div class="status">
Order Status: <%=status%>
</div>

<!-- PRODUCTS -->
<table>

<tr>
<th>Product</th>
<th>Qty</th>
<th>Price</th>
<th>Total</th>
</tr>

<%
if(items == null || items.isEmpty()){
%>
<tr>
<td colspan="4">No Products Found ❌</td>
</tr>
<%
}else{

for(BillItem i:items){

Product p = null;

try{
    p = productDAO.getProductById(i.getProductId());
}catch(Exception e){}

// 🔥 SAFE FALLBACK
String name = "Product ID: " + i.getProductId();
String img = "no-image.png";

if(p != null){
    if(p.getProductName()!=null && !p.getProductName().isEmpty()){
        name = p.getProductName();
    }
    if(p.getImage()!=null && !p.getImage().isEmpty()){
        img = p.getImage();
    }
}
%>

<tr>

<td>
<img src="<%=request.getContextPath()%>/images/<%=img%>" 
     class="product-img"
     onerror="this.src='<%=request.getContextPath()%>/images/no-image.png'"><br>
<%=name%>
</td>

<td><%=i.getQuantity()%></td>
<td>&#8377; <%=df.format(i.getPrice())%></td>
<td>&#8377; <%=df.format(i.getTotalPrice())%></td>

</tr>

<%
}
}
%>

</table>

<div class="total-box">

<div class="row">
<span>Subtotal</span>
<span>&#8377; <%=df.format(bill.getSubtotal())%></span>
</div>

<div class="row">
<span>GST</span>
<span>&#8377; <%=df.format(bill.getTax())%></span>
</div>

<hr>

<div class="final">
<span>Total</span>
<span>&#8377; <%=df.format(bill.getTotalAmount())%></span>
</div>

</div>

<button class="btn" onclick="printBill()">Print</button>

</div>

</body>
</html>