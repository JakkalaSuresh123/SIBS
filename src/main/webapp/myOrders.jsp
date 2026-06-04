<%@ page import="java.util.*" %>
<%@ page import="com.sibs.dao.BillDAO" %>
<%@ page import="com.sibs.dao.ProductDAO" %>
<%@ page import="com.sibs.dao.NotificationDAO" %>
<%@ page import="com.sibs.model.*" %>
<%@ page import="java.text.SimpleDateFormat" %>

<%
Customer customer=(Customer)session.getAttribute("customer");

if(customer==null){
response.sendRedirect("customerLogin.jsp");
return;
}

BillDAO dao=new BillDAO();
ProductDAO pdao=new ProductDAO();
NotificationDAO ndao=new NotificationDAO();

List<String> notifications = ndao.getUserNotifications(customer.getId());
List<Bill> list=dao.getBillsByCustomer(customer.getId());

int unreadCount = ndao.getUnreadCount(customer.getId());

SimpleDateFormat sdf=new SimpleDateFormat("dd-MM-yyyy HH:mm");
%>

<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>Premium Orders Dashboard</title>

<style>
* {
    margin: 0;
    padding: 0;
    box-sizing: border-box;
    font-family: "Segoe UI", Arial, sans-serif;
}

body {
    background-color: #f1f5f9;
    padding: 40px 20px;
    color: #1e293b;
}

.container {
    max-width: 800px;
    margin: auto;
}

/* TOP DASHBOARD HEADER */
.dashboard-header {
    background-color: #0f172a; /* Deep Luxury Slate */
    padding: 24px 30px;
    border-radius: 16px;
    display: flex;
    justify-content: space-between;
    align-items: center;
    margin-bottom: 25px;
    box-shadow: 0 4px 20px rgba(15, 23, 42, 0.15);
}

.dashboard-title {
    color: #ffffff;
    font-size: 22px;
    font-weight: 700;
    letter-spacing: -0.5px;
}

.btn-back {
    background-color: rgba(255, 255, 255, 0.15);
    color: #ffffff;
    padding: 10px 20px;
    border-radius: 8px;
    text-decoration: none;
    font-size: 13px;
    font-weight: 600;
    border: 1px solid rgba(255, 255, 255, 0.2);
    transition: all 0.2s;
}

.btn-back:hover {
    background-color: #ffffff;
    color: #0f172a;
}

/* PREMIUM NOTIFICATION WIDGET */
.notification-area {
    margin-bottom: 20px;
    background-color: #ffffff;
    border-radius: 12px;
    border: 1px solid #cbd5e1;
    overflow: hidden;
    box-shadow: 0 2px 8px rgba(0,0,0,0.05);
}

.notification-toggle {
    background-color: #f8fafc;
    padding: 12px 20px;
    font-size: 13px;
    font-weight: 600;
    cursor: pointer;
    display: flex;
    justify-content: space-between;
    align-items: center;
    border-bottom: 1px solid #e2e8f0;
}

.alert-count {
    background-color: #ef4444;
    color: white;
    font-size: 11px;
    padding: 2px 8px;
    border-radius: 10px;
    font-weight: 700;
}

.notification-box {
    display: none;
    padding: 10px 20px;
    max-height: 200px;
    overflow-y: auto;
}

.notification-item {
    padding: 8px 0;
    font-size: 13px;
    color: #475569;
    border-bottom: 1px dashed #e2e8f0;
}
.notification-item:last-child { border: none; }

/* LUXURY ORDER CARDS */
.order-card {
    background-color: #ffffff;
    border-radius: 16px;
    padding: 25px;
    margin-bottom: 20px;
    box-shadow: 0 4px 15px rgba(0, 0, 0, 0.05);
    border: 1px solid #e2e8f0;
}

.order-top {
    display: flex;
    justify-content: space-between;
    align-items: flex-start;
    border-bottom: 1px solid #f1f5f9;
    padding-bottom: 15px;
    margin-bottom: 15px;
}

.order-id {
    font-size: 15px;
    font-weight: 700;
    color: #0f172a;
}

.order-date {
    font-size: 12px;
    color: #64748b;
    margin-top: 2px;
}

.order-amount {
    font-size: 18px;
    font-weight: 700;
    color: #4f46e5; /* Premium Indigo */
    margin-top: 5px;
}

/* DYNAMIC OTP PANEL */
.otp-badge {
    background-color: #f0fdf4;
    border: 1px dashed #16a34a;
    padding: 8px 14px;
    border-radius: 8px;
    text-align: center;
}
.otp-label {
    font-size: 10px;
    color: #16a34a;
    font-weight: 700;
    letter-spacing: 0.5px;
}
.otp-number {
    font-size: 14px;
    font-weight: 700;
    color: #14532d;
}

/* STATUS CHIPS */
.status-chip {
    padding: 6px 14px;
    border-radius: 6px;
    font-size: 11px;
    font-weight: 700;
    text-transform: uppercase;
    letter-spacing: 0.5px;
}
.status-active { background-color: #e0e7ff; color: #4338ca; }
.status-shipping { background-color: #e0f2fe; color: #0369a1; }
.status-success { background-color: #d1fae5; color: #065f46; }
.status-danger { background-color: #fee2e2; color: #991b1b; }

/* ACTION BUTTONS GRID */
.action-area {
    display: flex;
    flex-wrap: wrap;
    gap: 10px;
    margin-top: 15px;
}

.action-btn {
    padding: 10px 18px;
    border-radius: 8px;
    font-size: 13px;
    font-weight: 600;
    text-decoration: none;
    border: none;
    cursor: pointer;
    transition: background 0.2s;
    text-align: center;
}

.btn-secondary { background-color: #f1f5f9; color: #334155; }
.btn-secondary:hover { background-color: #e2e8f0; }

.btn-primary { background-color: #4f46e5; color: #ffffff; }
.btn-primary:hover { background-color: #3730a3; }

.btn-danger { background-color: #ef4444; color: #ffffff; }
.btn-danger:hover { background-color: #b91c1c; }

.btn-warning { background-color: #f59e0b; color: #ffffff; }
.btn-warning:hover { background-color: #b45309; }

/* CLEAN LINEAR LIVE TRACKER */
.tracker-box {
    margin-top: 20px;
    background-color: #f8fafc;
    padding: 20px;
    border-radius: 12px;
    border: 1px solid #e2e8f0;
    display: none;
}

.tracker-title {
    font-size: 13px;
    font-weight: 700;
    color: #334155;
    margin-bottom: 15px;
}

.bar-container {
    width: 100%;
    height: 6px;
    background-color: #e2e8f0;
    border-radius: 3px;
    margin-bottom: 12px;
}

.bar-fill {
    height: 100%;
    background-color: #4f46e5;
    border-radius: 3px;
    transition: width 0.3s ease;
}

.step-row {
    display: flex;
    justify-content: space-between;
}

.step-node {
    font-size: 11px;
    color: #94a3b8;
    font-weight: 600;
}

.step-node.done {
    color: #4f46e5;
}

/* POPUP MODAL SCREEN */
.modal-overlay {
    display: none;
    position: fixed;
    top: 0; left: 0; width: 100%; height: 100%;
    background-color: rgba(15, 23, 42, 0.6);
    justify-content: center;
    align-items: center;
    z-index: 1000;
}

.modal-window {
    background-color: #ffffff;
    padding: 30px;
    border-radius: 16px;
    width: 350px;
    box-shadow: 0 10px 25px rgba(0,0,0,0.2);
}

.modal-window h3 {
    font-size: 16px;
    font-weight: 700;
    margin-bottom: 15px;
}

.modal-select {
    width: 100%;
    padding: 10px;
    border: 1px solid #cbd5e1;
    border-radius: 8px;
    font-size: 13px;
    margin-bottom: 20px;
}

.empty-view {
    text-align: center;
    padding: 50px;
    background-color: #ffffff;
    border-radius: 16px;
    color: #64748b;
    border: 1px solid #e2e8f0;
}
</style>

<script>
function openCancelPopup(billId){
    document.getElementById("cancelPopup").style.display="flex";
    document.getElementById("cancelBillId").value=billId;
}

function closePopup(){
    document.getElementById("cancelPopup").style.display="none";
}

function toggleNotifications(){
    let box = document.getElementById("notifyBox");
    box.style.display = (box.style.display === "block") ? "none" : "block";
}

/* LIVE TRACKING LOGIC (NO SYMBOLS) */
function trackOrder(status, billId){
    status = (status || "").toString().trim().toUpperCase();
    let section = document.getElementById("track_" + billId);
    section.style.display = "block";

    if(status === "FAILED"){
        section.innerHTML = "<div class='tracker-title' style='color:#ef4444;'>Payment Failed</div><p style='font-size:12px; color:#64748b;'>Transaction could not be completed. Please try again.</p>";
        return;
    }
    if(status === "REFUNDED"){
        section.innerHTML = "<div class='tracker-title' style='color:#16a34a;'>Refund Issued</div><p style='font-size:12px; color:#64748b;'>The balance amount has been reversed to your source account.</p>";
        return;
    }
    if(status === "CANCELLED"){
        section.innerHTML = "<div class='tracker-title' style='color:#ef4444;'>Order Cancelled</div><p style='font-size:12px; color:#64748b;'>This order was successfully cancelled.</p>";
        return;
    }
    if(status === "CANCEL_REQUESTED"){ section.innerHTML = "<div class='tracker-title' style='color:#f59e0b;'>Cancellation Pending</div><p style='font-size:12px; color:#64748b;'>Your cancellation request is awaiting store approval.</p>"; return; }

    let percentage = 25;
    let c1="", c2="", c3="", c4="none";

    if(status === "PLACED"){ percentage = 25; c1="done"; }
    else if(status === "CONFIRMED"){ percentage = 50; c1="done"; c2="done"; }
    else if(["ASSIGNED", "SHIPPED", "OUT_FOR_DELIVERY"].includes(status)){ percentage = 75; c1="done"; c2="done"; c3="done"; }
    else if(status === "DELIVERED"){ percentage = 100; c1="done"; c2="done"; c3="done"; c4="done"; }

    section.innerHTML = `
        <div class="tracker-title">Order Dispatch Journey Status: <span style="color:#4f46e5;">` + status + `</span></div>
        <div class="bar-container"><div class="bar-fill" style="width:` + percentage + `%"></div></div>
        <div class="step-row">
            <div class="step-node ` + c1 + `">1. Placed</div>
            <div class="step-node ` + c2 + `">2. Confirmed</div>
            <div class="step-node ` + c3 + `">3. Shipped</div>
            <div class="step-node ` + c4 + `">4. Delivered</div>
        </div>
    `;
}
</script>
</head>

<body>

<div class="container">

    <!-- DASHBOARD HEADER -->
    <div class="dashboard-header">
        <div class="dashboard-title">My Orders Dashboard</div>
        <a href="customerAccount.jsp" class="btn-back">Back to Account</a>
    </div>

    <!-- NOTIFICATION HEADER WIDGET -->
    <div class="notification-area">
        <div class="notification-toggle" onclick="toggleNotifications()">
            <span>System Notifications</span>
            <% if(unreadCount > 0){ %>
                <span class="alert-count"><%=unreadCount%> New</span>
            <% } else { %>
                <span style="color:#94a3b8; font-size:11px;">Clear</span>
            <% } %>
        </div>
        <div id="notifyBox" class="notification-box">
            <% if(notifications != null && !notifications.isEmpty()){
                for(String n:notifications){ %>
                    <div class="notification-item">Info: <%=n%></div>
            <% } } else { %>
                <div class="notification-item">No updates found.</div>
            <% } %>
        </div>
    </div>

    <!-- ORDERS RENDERING LOOP -->
    <%
    if(list != null && !list.isEmpty()){
    for(Bill b:list){
    String status = b.getStatus() != null ? b.getStatus() : "PLACED";
    
    // Assigning standard CSS status class based on order status string
    String chipStyle = "status-active";
    if(status.equalsIgnoreCase("DELIVERED")) chipStyle = "status-success";
    else if(status.equalsIgnoreCase("CANCELLED") || status.equalsIgnoreCase("FAILED") || status.equalsIgnoreCase("REFUNDED")) chipStyle = "status-danger";
    else if(status.equalsIgnoreCase("SHIPPED") || status.equalsIgnoreCase("ASSIGNED") || status.equalsIgnoreCase("OUT_FOR_DELIVERY")) chipStyle = "status-shipping";
    %>

    <div class="order-card">
        <div class="order-top">
            <div>
                <div class="order-id">Order Ref: #<%=b.getBillId()%></div>
                <div class="order-date">Date: <%=sdf.format(b.getBillDate())%></div>
                <div class="order-amount">Gross Total: &#8377; <%=b.getTotalAmount()%></div>
            </div>

            <!-- OTP SECURITY BLOCK -->
            <% if(b.getOtp() != null && !b.getOtp().isEmpty()){ %>
                <div class="otp-badge">
                    <div class="otp-label">SECURE OTP</div>
                    <div class="otp-number"><%=b.getOtp()%></div>
                </div>
            <% } %>

            <div>
                <span class="status-chip <%=chipStyle%>"><%=status%></span>
            </div>
        </div>

        <!-- ACTION HUB CONTROL -->
        <div class="action-area">
            <a href="viewBill.jsp?billId=<%=b.getBillId()%>" class="action-btn btn-secondary">View Invoice</a>

            <% if(!status.equalsIgnoreCase("CANCELLED") && !status.equalsIgnoreCase("FAILED")){ %>
                <button class="action-btn btn-primary" onclick="trackOrder('<%=status.trim()%>', '<%=b.getBillId()%>')">Track Package</button>
            <% } %>

            <% if(status.equalsIgnoreCase("PLACED") || status.equalsIgnoreCase("CONFIRMED")){ %>
                <a href="cancelOrder?billId=<%=b.getBillId()%>" class="action-btn btn-danger">Cancel Order</a>
            <% } %>

            <% if(status.equalsIgnoreCase("ASSIGNED") || status.equalsIgnoreCase("OUT_FOR_DELIVERY")){ %>
                <button class="action-btn btn-danger" onclick="openCancelPopup(<%=b.getBillId()%>)">Request Cancel</button>
            <% } %>

            <% if(status.equalsIgnoreCase("FAILED")){ %>
                <a href="retryPayment.jsp?billId=<%=b.getBillId()%>" class="action-btn btn-warning">Retry Payment</a>
            <% } %>
        </div>

        <!-- LIVE DYNAMIC TARGET EXTENSION -->
        <div id="track_<%=b.getBillId()%>" class="tracker-box"></div>
    </div>

    <% } } else { %>
        <div class="empty-view">
            <h3>No Orders Available</h3>
            <p style="font-size: 13px; margin-top: 5px;">Your purchase history record stack is currently empty.</p>
        </div>
    <% } %>

</div>

<script>
let toggleButton = document.querySelector(".notification-toggle");
if(toggleButton){
    toggleButton.addEventListener("click", function(){
        fetch("markNotificationsRead");
        let activeBadge = document.querySelector(".alert-count");
        if(activeBadge){ activeBadge.innerText = "0"; activeBadge.style.backgroundColor = "#94a3b8"; }
    });
}
</script>

<!-- BACKEND CANCEL POPUP SYSTEM -->
<div id="cancelPopup" class="modal-overlay">
    <div class="modal-window">
        <h3>Reason for Cancellation</h3>
        <form action="requestCancel" method="post">
            <input type="hidden" name="billId" id="cancelBillId">
            <select name="reason" class="modal-select" required>
                <option value="">-- Choose reason below --</option>
                <option>Wrong items ordered</option>
                <option>Delivery delay issue</option>
                <option>Address entered incorrectly</option>
                <option>Order placed by mistake</option>
                <option>Price too high</option>
                <option value="OTHER">Other Reason</option>
            </select>
            <button type="submit" class="action-btn btn-primary" style="width:100%; padding:12px; margin-bottom:8px;">Submit Request</button>
            <button type="button" class="action-btn btn-secondary" onclick="closePopup()" style="width:100%; padding:12px;">Close Windows</button>
        </form>
    </div>
</div>

</body>
</html>