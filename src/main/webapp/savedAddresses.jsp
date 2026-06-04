<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.util.*" %>
<%@ page import="com.sibs.dao.AddressDAO" %>
<%@ page import="com.sibs.model.*" %>

<%
Customer customer = (Customer) session.getAttribute("customer");

if(customer == null){
    response.sendRedirect("customerLogin.jsp");
    return;
}

AddressDAO dao = new AddressDAO();
List<Address> list = dao.getAddressesByCustomer(customer.getId());
%>

<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>Saved Addresses - Dashboard</title>

<style>
* {
    margin: 0;
    padding: 0;
    box-sizing: border-box;
    font-family: "Segoe UI", Arial, sans-serif;
}

body {
    background-color: #f1f5f9; /* Slate Light Background */
    padding: 40px 20px;
    color: #1e293b;
}

.container {
    max-width: 800px;
    margin: auto;
}

/* TOP HEADER PANEL */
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
    display: flex;
    align-items: center;
    gap: 8px;
}

/* CSS డ్రాయింగ్ టెక్నిక్‌తో హోమ్ గుర్రపు గుర్తు */
.dashboard-title::before {
    content: "";
    display: inline-block;
    width: 12px;
    height: 12px;
    border-left: 2px solid #4f46e5;
    border-bottom: 2px solid #4f46e5;
    transform: rotate(-45deg);
    margin-right: 4px;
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

/* LUXURY ADDRESS CARDS */
.address-card {
    background-color: #ffffff;
    border-radius: 16px;
    padding: 25px;
    margin-bottom: 20px;
    box-shadow: 0 4px 15px rgba(0, 0, 0, 0.05);
    border: 1px solid #e2e8f0;
    position: relative;
    transition: transform 0.2s, box-shadow 0.2s;
}

.address-card:hover {
    transform: translateY(-2px);
    box-shadow: 0 6px 20px rgba(0, 0, 0, 0.08);
}

/* BADGES */
.status-chip {
    position: absolute;
    top: 25px;
    right: 25px;
    background-color: #e0e7ff;
    color: #4338ca;
    padding: 5px 14px;
    border-radius: 6px;
    font-size: 11px;
    font-weight: 700;
    text-transform: uppercase;
    letter-spacing: 0.5px;
}

/* DETAILS AREA */
.customer-name {
    font-size: 16px;
    font-weight: 700;
    color: #0f172a;
    margin-bottom: 5px;
}

.contact-phone {
    font-size: 13px;
    color: #64748b;
    font-weight: 600;
    margin-bottom: 12px;
    display: flex;
    align-items: center;
}
.contact-phone span {
    color: #4f46e5;
    margin-right: 6px;
}

.address-text {
    font-size: 14px;
    color: #334155;
    line-height: 1.6;
    background-color: #f8fafc;
    padding: 14px;
    border-radius: 8px;
    border-left: 4px solid #cbd5e1;
    margin-bottom: 18px;
}

/* ACTION BUTTONS GRID */
.action-area {
    display: flex;
    flex-wrap: wrap;
    gap: 10px;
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

.btn-secondary { 
    background-color: #f1f5f9; 
    color: #334155; 
    border: 1px solid #cbd5e1;
}
.btn-secondary:hover { 
    background-color: #e2e8f0; 
}

.btn-danger { 
    background-color: #fee2e2; 
    color: #991b1b; 
    border: 1px solid #fca5a5;
}
.btn-danger:hover { 
    background-color: #fecaca; 
}

/* EMPTY VIEW STYLING */
.empty-view {
    text-align: center;
    padding: 50px;
    background-color: #ffffff;
    border-radius: 16px;
    color: #64748b;
    border: 1px solid #e2e8f0;
    box-shadow: 0 4px 15px rgba(0, 0, 0, 0.05);
}

.empty-title {
    font-size: 16px;
    font-weight: 700;
    color: #475569;
    margin-bottom: 6px;
}
</style>
</head>

<body>

<div class="container">

    <!-- DASHBOARD HEADER -->
    <div class="dashboard-header">
        <div class="dashboard-title">Saved Addresses</div>
        <a href="customerAccount.jsp" class="btn-back">Back to Account</a>
    </div>

    <!-- ADDRESSES RENDERING LOOP -->
    <%
    if(list != null && !list.isEmpty()){
        for(Address a : list){
    %>

    <div class="address-card">
        <!-- TOP CHIP ACCENT -->
        <span class="status-chip">Saved Shipping</span>

        <div class="customer-name"><%=a.getName()%></div>
        
        <div class="contact-phone"><span>Phone:</span> <%=a.getPhone()%></div>

        <div class="address-text">
            <%=a.getAddress()%>, <%=a.getCity()%> - <%=a.getPincode()%>
        </div>

        <!-- ACTION HUB CONTROL -->
        <div class="action-area">
            <a href="editAddress.jsp?id=<%=a.getAddressId()%>" class="action-btn btn-secondary">Edit Details</a>
            <a href="deleteAddress?id=<%=a.getAddressId()%>" class="action-btn btn-danger">Delete Address</a>
        </div>
    </div>

    <%
        }
    } else {
    %>

    <!-- EMPTY DATA STATE SCREEN -->
    <div class="empty-view">
        <div class="empty-title">No Address Records Found</div>
        <p style="font-size: 13px;">Your saved delivery locations list is currently empty.</p>
    </div>

    <%
    }
    %>

</div>

</body>
</html>