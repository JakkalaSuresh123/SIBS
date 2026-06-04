<%@ page import="java.util.*" %>
<%@ page import="com.sibs.dao.*" %>
<%@ page import="com.sibs.model.*" %>

<%
int billId = Integer.parseInt(request.getParameter("billId"));

BillDAO dao = new BillDAO();
List<BillItem> items = dao.getBillItemsByBillId(billId);
Bill bill = dao.getBillById(billId);

double total = 0;
%>

<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>Delivery Details</title>

<style>
body{
    background: linear-gradient(135deg,#0f172a,#1e293b);
    color:#e2e8f0;
    font-family:'Segoe UI',sans-serif;
    margin:0;
    padding:20px;
}

/* MAIN CARD */
.container{
    max-width:750px;
    margin:auto;
    background:#1e293b;
    padding:25px;
    border-radius:14px;
    box-shadow:0 10px 25px rgba(0,0,0,0.5);
}

/* HEADINGS */
h2{
    color:#facc15;
    text-align:center;
    margin-bottom:20px;
}

h3{
    color:#38bdf8;
    margin-bottom:10px;
}

/* SECTION CARD */
.section{
    margin-top:20px;
    padding:15px;
    background:#0f172a;
    border-radius:10px;
    box-shadow:0 4px 10px rgba(0,0,0,0.3);
}

/* PRODUCT ITEM */
.item{
    display:flex;
    justify-content:space-between;
    padding:10px;
    margin:6px 0;
    background:#1e293b;
    border-radius:6px;
}

/* TOTAL */
.total{
    text-align:right;
    font-size:18px;
    color:#facc15;
    margin-top:10px;
}

/* BUTTON COMMON */
button{
    width:100%;
    padding:12px;
    margin-top:10px;
    border:none;
    border-radius:8px;
    font-weight:bold;
    cursor:pointer;
    transition:0.3s;
}

/* HOVER EFFECT */
button:hover{
    transform:scale(1.03);
    opacity:0.9;
}

/* BUTTON COLORS */
.call{background:#facc15;color:black;}
.map{background:#3b82f6;color:white;}
.otp{background:#8b5cf6;color:white;}
.verify{background:#22c55e;color:white;}
.payment{background:#06b6d4;color:white;}
.deliver{background:#22c55e;color:white;}

/* INPUT */
input,select{
    width:100%;
    padding:10px;
    margin-top:10px;
    border-radius:8px;
    border:none;
    outline:none;
    background:#1e293b;
    color:white;
}

/* BACK BUTTON */
.back{
    display:inline-block;
    margin-top:15px;
    color:#facc15;
    text-decoration:none;
    font-weight:bold;
}

/* STATUS COLORS */
.success{
    color:#22c55e;
    text-align:center;
    font-size:18px;
}
</style>
<script>
window.onload = function(){

    var status = "<%=bill.getStatus()%>";

    if(status === "CANCELLED"){

        document.body.innerHTML += `
        <div id="cancelModal" style="
            position:fixed;
            top:0;left:0;
            width:100%;height:100%;
            background:rgba(0,0,0,0.7);
            display:flex;
            justify-content:center;
            align-items:center;
            z-index:9999;
        ">
            <div style="
                background:#ffffff;
                width:320px;
                border-radius:16px;
                padding:25px;
                text-align:center;
                box-shadow:0 15px 40px rgba(0,0,0,0.4);
                animation:popup 0.3s ease;
            ">

                <div style="font-size:40px;margin-bottom:10px;">
                    &#10060;
                </div>

                <h2 style="color:#dc2626;margin-bottom:10px;">
                    Order Cancelled
                </h2>

                <p style="color:#374151;font-size:14px;margin-bottom:15px;">
                    Customer cancelled this order.<br>
                    No delivery required.
                </p>

                <div style="
                    background:#fef3c7;
                    color:#92400e;
                    padding:8px;
                    border-radius:8px;
                    font-size:13px;
                    margin-bottom:15px;
                ">
                    SIBS Delivery Alert
                </div>

                <button onclick="closeCancelModal()" style="
                    background:linear-gradient(45deg,#ef4444,#b91c1c);
                    color:white;
                    border:none;
                    padding:10px 20px;
                    border-radius:8px;
                    font-weight:bold;
                    cursor:pointer;
                ">
                    OK
                </button>

            </div>
        </div>

        <style>
        @keyframes popup{
            from{transform:scale(0.7);opacity:0;}
            to{transform:scale(1);opacity:1;}
        }
        </style>
        `;
    }
};

function closeCancelModal(){
    document.getElementById("cancelModal").remove();
}
function showQR(){

    var amount = "<%=total%>";
    var upiId = "9390212572@ybl";
    var name = "SIBS Store";

    var upiURL = "upi://pay?pa=" + upiId + "&pn=" + name + "&am=" + amount + "&cu=INR";

    var qr = "https://api.qrserver.com/v1/create-qr-code/?size=200x200&data=" + encodeURIComponent(upiURL);

    document.getElementById("qrImg").src = qr;
    document.getElementById("qrBox").style.display = "block";
}
</script>

<script>
function openMap(){

    // Check browser support
    if (navigator.geolocation) {

        navigator.geolocation.getCurrentPosition(
        
        function(position){

            // 📍 Delivery boy current location
            let lat = position.coords.latitude;
            let lng = position.coords.longitude;

            // 🏠 Customer address (JSP value)
            let destination = "<%=java.net.URLEncoder.encode(bill.getAddress(), "UTF-8")%>";

            // 🗺️ Google Maps URL
            let url = "https://www.google.com/maps/dir/?api=1"
                    + "&origin=" + lat + "," + lng
                    + "&destination=" + destination
                    + "&travelmode=driving";

            // 🔥 Open map
            window.open(url, "_blank");
        },

        function(error){
            alert("⚠️ Please allow location access to get route!");
        }

        );

    } else {
        alert("❌ Geolocation not supported in this browser!");
    }
}
</script>

</head>

<body>

<div class="container">

<h2>&#128230; Order #<%=billId%></h2>

<!-- PRODUCTS -->
<div class="section">
<h3>Products</h3>

<%
for(BillItem item : items){
double sub = item.getPrice() * item.getQuantity();
total += sub;
%>

<div class="item">
<span>Product <%=item.getProductId()%></span>
<span><%=item.getQuantity()%> x &#8377;<%=item.getPrice()%></span>
</div>

<% } %>

<p class="total">Total: &#8377;<%=total%></p>
</div>

<!-- CUSTOMER -->
<div class="section">
<h3>Customer Details</h3>

<p>&#128205; <%= (bill.getAddress()!=null)?bill.getAddress():"No Address" %></p>
<p>Customer ID: <%=bill.getCustomerId()%></p>

<a href="tel:9999999999">
<button class="call">&#9742; Call Customer</button>
</a>

<button class="map" onclick="openMap()">
&#128205; Navigate to Customer
</button>
</div>

<!-- PAYMENT -->
<div class="section">
<h3>Payment</h3>
<p>Method: <%=bill.getPaymentMethod()%></p>
<p>Status: <%=bill.getStatus()%></p>
</div>

<!-- 🔥 OTP FLOW -->
<% if(
    !"OTP_VERIFIED".equalsIgnoreCase(bill.getStatus()) &&
    !"DELIVERED".equalsIgnoreCase(bill.getStatus())
){ %>

<div class="section">
<h3>OTP Verification</h3>

<form action="generateOtp" method="post">
<input type="hidden" name="billId" value="<%=billId%>">
<button class="otp">&#128274; Generate OTP</button>
</form>

<form action="verifyOtp" method="post">
<input type="hidden" name="billId" value="<%=billId%>">
<input type="text" name="otp" placeholder="Enter OTP" required>
<button class="verify">&#9989;Verify OTP</button>
</form>

</div>

<% } %>

<!-- 🔥 AFTER OTP VERIFIED -->
<% 
if("OTP_VERIFIED".equalsIgnoreCase(bill.getStatus())){

String method = bill.getPaymentMethod();

if(method != null && method.equalsIgnoreCase("COD")){
%>

<!-- COD → SHOW PAYMENT -->
<div class="section">
<h3>Collect Payment & Complete</h3>

<form action="completeDelivery" method="post">

<input type="hidden" name="billId" value="<%=billId%>">

<!-- UPI BUTTON -->
<button type="button" onclick="showQR()" class="payment">
&#128179; Pay via UPI (Scan QR)
</button>

<!-- QR DISPLAY -->
<div id="qrBox" style="display:none;text-align:center;margin-top:10px;">
    
    <img id="qrImg" style="width:200px;height:200px;border-radius:10px;">
    
    <p>Scan & Pay &#8377;<%=total%></p>

    <!-- ✅ JUST BUTTON (NO FORM INSIDE) -->
    <button type="submit" name="mode" value="UPI" class="deliver">
        &#10004; Payment Done & Deliver Order
    </button>

</div>

<!-- CASH OPTION -->
<button type="submit" name="mode" value="CASH" class="payment">
&#128181; Receive Cash & Complete
</button>

</form>
</div>



</form>

</div>

<% 
} else { 
%>

<!-- ONLINE → DIRECT DELIVERY -->
<div class="section">

<form action="completeDelivery" method="post">

<input type="hidden" name="billId" value="<%=billId%>">

<button class="deliver">
&#9989;Complete Delivery (Paid Online)
</button>

</form>

</div>

<% 
} 
} 
%>
<% if("CANCELLED".equalsIgnoreCase(bill.getStatus())){ %>

<div class="section">
    <h3 style="color:#ef4444;">
        &#10060; Customer Cancelled the Order
    </h3>

    <p style="text-align:center;">
        This order has been cancelled. No delivery required.
    </p>
</div>

<% } %>

<!-- FINAL STATUS -->
<% if("DELIVERED".equalsIgnoreCase(bill.getStatus())){ %>

<div class="section">
<h3 style="color:#22c55e;">&#9989; Order Delivered Successfully</h3>
</div>

<% } %>

<a href="deliveryDashboard.jsp" class="back">&#8592; Back</a>

</div>

</body>
</html>