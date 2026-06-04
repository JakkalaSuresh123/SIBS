<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="com.sibs.model.Customer" %>
<%@ page import="java.util.*" %>
<%@ page import="com.sibs.dao.ProductDAO" %>
<%@ page import="com.sibs.dao.CartDAO" %>
<%@ page import="com.sibs.model.Product" %>
<%@ page import="java.sql.*" %>
<%@ page import="com.sibs.util.DBConnection" %>
<%@ page import="com.sibs.dao.NotificationDAO" %>
<%
Customer customer = (Customer) session.getAttribute("customer");

if (customer == null) {
    response.sendRedirect("customerLogin.jsp");
    return;
}

String view          = request.getParameter("view");
String categoryParam = request.getParameter("category");

CartDAO cartDAO  = new CartDAO();
int cartCount    = cartDAO.getCart(customer.getCustomerId()).size();
NotificationDAO ndao =
new NotificationDAO();

List<String> notifications =
ndao.getUserNotifications(
customer.getCustomerId()
);

int unreadCount =
ndao.getUnreadCount(
customer.getCustomerId()
);
%>

<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>Customer Dashboard</title>

<style>
/* ── Reset ── */
*, *::before, *::after { margin:0; padding:0; box-sizing:border-box;
    font-family:'Segoe UI', Tahoma, Geneva, Verdana, sans-serif; }
body { background:#eef2f7; overflow:hidden; }

/* ── Navbar ── */
.navbar {
    background:#0f172a; color:white; padding:15px 25px;
    display:grid; grid-template-columns:1fr 1fr 1fr;
    align-items:center; height:60px;
}
.logo { font-size:20px; font-weight:bold; }
.welcome { text-align:center; font-size:18px; font-weight:600; }
.right-section { text-align:right; }

.cart-btn {
    background:#16a34a; padding:8px 15px; border-radius:6px;
    color:white; text-decoration:none; margin-right:8px;
}
#cartCount {
    background:red; padding:2px 7px; border-radius:50%;
    font-size:12px; margin-left:5px;
}
.logout { padding:8px 15px; border-radius:6px; color:white; text-decoration:none; background:#ef4444; }

/* ── Layout ── */
.container { display:flex; height:calc(100vh - 60px); position:relative; z-index:1; }
.sidebar { width:200px; background:#1e293b; color:white; padding-top:20px; }
.sidebar a { display:block; padding:12px 20px; color:white; text-decoration:none; }
.sidebar a:hover { background:#334155; }
.main { flex:1; padding:25px; overflow-y:auto; }

/* ── Category bar ── */
.category-bar { margin-bottom:20px; display:flex; flex-wrap:wrap; gap:10px; }
.category-bar a {
    padding:8px 14px; background:#e2e8f0; border-radius:20px;
    text-decoration:none; color:#0f172a; font-size:14px;
}
.category-bar .active { background:#4f46e5; color:white; }

/* ── Product grid ── */
.products { display:grid; grid-template-columns:repeat(auto-fill,minmax(220px,1fr)); gap:20px; }
.card { background:white; border-radius:12px; overflow:hidden;
    box-shadow:0 5px 15px rgba(0,0,0,0.05); transition:.3s; }
.card:hover { transform:translateY(-5px); }
.card img { width:100%; height:160px; object-fit:cover; }
.card-body { padding:15px; }

.category {
    font-size:12px; background:#e0f2fe; color:#000;
    padding:4px 8px; border-radius:10px; display:inline-block;
    margin-bottom:6px; font-weight:600;
}
.old-price { text-decoration:line-through; color:#ef4444; font-size:13px; }
.price { color:#16a34a; font-weight:bold; font-size:18px; }
.stock { margin-top:5px; font-size:14px; }
.out { color:red; font-weight:bold; margin-top:10px; }

.cart, .buy {
    margin-top:10px; padding:10px; border-radius:5px;
    display:block; text-align:center; text-decoration:none; color:white;
}
.cart { background:#16a34a; }
.buy  { background:#f59e0b; }
.disabled { background:gray !important; pointer-events:none; }

.discount-badge {
    display:inline-block; background:#ef4444; color:white;
    font-size:12px; padding:4px 8px; border-radius:6px;
    font-weight:bold; margin-bottom:6px;
}

/* ── Toast popup ── */
.popup {
    position:fixed; top:20px; right:20px; background:#16a34a;
    color:white; padding:12px 20px; border-radius:8px;
    display:none; z-index:99999;
}

/* ════════════════════════════════════════════
   CHAT UI  — single, clean definition only
   ════════════════════════════════════════════ */
/* ═══════════════════════════════
   MODERN SUPPORT CHAT UI
═══════════════════════════════ */

.chat-launcher{

    position:fixed;

    right:25px;
    bottom:25px;

    width:65px;
    height:65px;

    border-radius:50%;

    background:#0284c7;

    color:white;

    display:flex;
    align-items:center;
    justify-content:center;

    font-size:28px;

    cursor:pointer;

    box-shadow:
    0 10px 30px rgba(2,132,199,0.35);

    z-index:99999;

    transition:0.2s;
}

.chat-launcher:hover{
    transform:scale(1.08);
}

/* CHAT WINDOW */

.chat-box{

    position:fixed;

    right:20px;

    bottom:95px;

    width:380px;

    height:520px;

    background:white;

    border-radius:22px;

    overflow:hidden;

    display:none;

    flex-direction:column;

    box-shadow:
    0 15px 45px rgba(0,0,0,0.18);

    z-index:99999;

    border:1px solid #e2e8f0;
}

/* HEADER */

.chat-header{

    height:65px;

    background:#0f172a;

    display:flex;

    align-items:center;
    justify-content:space-between;

    padding:0 20px;

    flex-shrink:0;
}

.chat-header h4{

    color:white;

    font-size:16px;

    font-weight:700;
}

.chat-header span{

    color:#cbd5e1;

    cursor:pointer;

    font-size:22px;

    transition:0.2s;
}

.chat-header span:hover{
    color:white;
}

/* MESSAGES */

.chat-messages{

    flex:1;

    overflow-y:auto;

    padding:16px;

    background:#f1f5f9;

    display:flex;

    flex-direction:column;

    gap:12px;
}

/* MESSAGE COMMON */

.msg{

    max-width:80%;

    padding:12px 16px;

    font-size:14px;

    line-height:1.5;

    word-break:break-word;

    animation:fadeMsg 0.2s ease;
}

/* STAFF */

.msg.bot{

    align-self:flex-start;

    background:white;

    border-radius:
    18px 18px 18px 5px;

    border:1px solid #e2e8f0;

    color:#0f172a;

    box-shadow:
    0 2px 6px rgba(0,0,0,0.05);
}

/* CUSTOMER */

.msg.user{

    align-self:flex-end;

    background:#0284c7;

    color:white;

    border-radius:
    18px 18px 5px 18px;

    font-weight:600;
}

/* OPTIONS */

.sibs-pill-box{

    display:flex;

    flex-direction:column;

    gap:10px;

    align-items:flex-end;
}

.sibs-pill-option{

    border:none;

    background:#0284c7;

    color:white;

    padding:12px 16px;

    border-radius:14px;

    cursor:pointer;

    font-size:13px;

    font-weight:600;

    max-width:85%;

    transition:0.2s;
}

.sibs-pill-option:hover{

    background:#0369a1;

    transform:scale(1.02);
}

/* FOOTER */

.chat-footer{

    background:white;

    padding:12px;

    border-top:1px solid #e2e8f0;

    display:flex;

    gap:10px;

    align-items:center;
}

/* INPUT */

.chat-footer input{

    flex:1;

    height:46px;

    border:1px solid #cbd5e1;

    border-radius:12px;

    padding:0 14px;

    font-size:14px;

    outline:none;
}

.chat-footer input:focus{

    border-color:#0284c7;

    background:white;

    box-shadow:
    0 0 0 3px rgba(2,132,199,0.12);
}

/* BUTTON */

.chat-footer button{

    height:46px;

    width:72px;

    border:none;

    border-radius:12px;

    background:#0284c7;

    color:white;

    font-weight:700;

    cursor:pointer;
}

.chat-footer button:hover{

    background:#0369a1;
}

/* ANIMATIONS */

@keyframes chatOpen{

    from{

        transform:
        translateY(20px)
        scale(0.95);

        opacity:0;
    }

    to{

        transform:
        translateY(0)
        scale(1);

        opacity:1;
    }
}

@keyframes fadeMsg{

    from{

        opacity:0;

        transform:translateY(8px);
    }

    to{

        opacity:1;

        transform:translateY(0);
    }
}

/* MOBILE */

@media(max-width:500px){

    .chat-box{

        right:10px;
        left:10px;

        width:auto;

        height:75vh;

        bottom:90px;
    }
}
.msg.bot  {
    background:#fff; color:#1e293b; align-self:flex-start;
    box-shadow:0 2px 4px rgba(0,0,0,0.04); border:1px solid #e2e8f0;
}
.msg.user {
    background:#0284c7; color:white;
    align-self:flex-end; font-weight:600;
}

.sibs-pill-box {
    display:flex; flex-direction:column; gap:8px;
    width:100%; margin:4px 0; align-items:flex-end;
}
.sibs-pill-option {
    background:#0284c7; color:white; border:none;
    padding:11px 15px; border-radius:12px;
    text-align:right; cursor:pointer;
    font-size:13.5px; font-weight:600; max-width:88%;
    display:inline-block;
    box-shadow:0 2px 5px rgba(2,132,199,0.2);
    transition:transform 0.15s ease, background 0.15s ease;
}
.sibs-pill-option:hover { background:#0369a1; transform:scale(1.02); }

.chat-footer {
    padding:12px 14px; display:flex; gap:8px;
    background:#fff; border-top:1px solid #e2e8f0; flex-shrink:0;
}
.chat-footer input {
    flex:1; padding:10px 14px; background:#f8fafc;
    border:1px solid #cbd5e1; border-radius:8px;
    color:#0f172a; outline:none; font-size:13.5px;
}
.chat-footer button {
    background:#0284c7; border:none; padding:0 16px;
    border-radius:8px; color:white; font-weight:700;
    cursor:pointer; font-size:13.5px;
}

body{
    overflow:hidden;
}

.msg.system{

    align-self:center;

    background:#e2e8f0;

    color:#0f172a;

    border-radius:12px;

    padding:10px 16px;

    font-size:12px;

    font-weight:700;

    border:1px solid #cbd5e1;

    box-shadow:
    0 2px 5px rgba(0,0,0,0.04);
}

.support-status-card{

    background:#eff6ff;

    border:1px solid #93c5fd;

    padding:14px;

    border-radius:12px;

    max-width:80%;

    margin:10px auto;

    text-align:center;

    color:#1e3a8a;

    font-size:13px;
}

.status-title{

    font-weight:700;

    margin-bottom:6px;
}

.status-body{

    opacity:0.9;
}

.bell{

display:inline-block;

position:relative;

margin-right:15px;

font-size:24px;

cursor:pointer;

color:white;
}

.badge{

position:absolute;

top:-8px;
right:-10px;

background:#ef4444;

color:white;

font-size:10px;

padding:3px 6px;

border-radius:50%;
}

.notify-panel{

display:none;

position:fixed;

top:70px;
right:20px;

width:360px;

background:white;

border-radius:22px;

padding:16px;

max-height:480px;

overflow-y:auto;

box-shadow:
0 20px 45px rgba(0,0,0,0.18);

z-index:99999;

border:1px solid #e2e8f0;

animation:fadeNotify 0.2s ease;
}

.note{

position:relative;

background:#f8fafc;

padding:14px 16px;

margin-bottom:12px;

border-radius:14px;

font-size:14px;

color:#0f172a;

line-height:1.5;

border:1px solid #e2e8f0;

transition:0.2s;

box-shadow:
0 3px 8px rgba(0,0,0,0.04);
}

.note:hover{

transform:translateY(-2px);

background:white;

box-shadow:
0 8px 18px rgba(0,0,0,0.08);
}

.delete-note{

position:absolute;

top:10px;
right:12px;

width:24px;
height:24px;

display:flex;
align-items:center;
justify-content:center;

border-radius:50%;

background:#fee2e2;

color:#dc2626;

font-size:14px;

font-weight:bold;

cursor:pointer;

transition:0.2s;
}

.delete-note:hover{

background:#dc2626;

color:white;

transform:scale(1.1);
}


</style>
</head>

<body>

<div class="navbar">
    <div class="logo">🛒 Grocery Shop</div>
    <div class="welcome">Welcome <%=customer.getName()%></div>
    <div class="right-section">
        <a href="viewCart.jsp" class="cart-btn">🛒 Cart <span id="cartCount"><%=cartCount%></span></a>
        <a href="customerAccount.jsp" class="cart-btn">👤 My Account</a>
        
        <div class="bell"
onclick="toggleNotifications()">

&#128276;

<% if(unreadCount>0){ %>

<span class="badge">
<%=unreadCount%>
</span>

<% } %>

</div>
        
        <a href="groceryHome.jsp" class="logout">Logout</a>
    </div>
</div>

<div id="notifyPanel"
class="notify-panel">

<div style="
display:flex;
justify-content:space-between;
align-items:center;
margin-bottom:10px;
">

<h3 style="
font-size:16px;
color:#0f172a;
">

🔔 Notifications

</h3>

<button
onclick="clearAllNotifications()"

style="
background:#ef4444;
color:white;
border:none;
padding:6px 10px;
border-radius:8px;
cursor:pointer;
font-size:12px;
font-weight:bold;
">

Clear All

</button>

</div>

<%

Connection ncon = null;
PreparedStatement nps = null;
ResultSet nrs = null;

try{

ncon = DBConnection.getConnection();

nps =
ncon.prepareStatement(

"SELECT * FROM notifications " +

"WHERE user_id=? " +

"ORDER BY id DESC"

);

nps.setInt(
1,
customer.getCustomerId()
);

nrs = nps.executeQuery();

boolean found = false;

while(nrs.next()){

found = true;

int nid =
nrs.getInt("id");

String msg =
nrs.getString("message");

%>

<div class="note"

style="
position:relative;
padding-right:35px;
">

&#10004;
<%=msg%>

<span
class="delete-note"
onclick="deleteNotification(<%=nid%>)"

style="
position:absolute;
top:8px;
right:10px;
cursor:pointer;
color:red;
font-weight:bold;
font-size:16px;
">

✖

</span>

</div>

<%

}

if(!found){

%>

<div class="note">

No Notifications

</div>

<%

}

}catch(Exception e){

e.printStackTrace();

}

%>

</div>
<div class="container">
    <div class="sidebar">
        <a href="customerDashboard.jsp">🏠 Dashboard</a>
        <a href="customerDashboard.jsp?view=products">🛒 All Products</a>
    </div>

    <div class="main">
        <div id="popup" class="popup">Added to Cart</div>

        <%
        if ("products".equals(view)) {
            ProductDAO dao = new ProductDAO();
            List<Product> list;

            if (categoryParam != null && !categoryParam.isEmpty()) {
                list = dao.getProductsByCategory(categoryParam);
            } else {
                list = dao.getAllProducts();
            }
        %>
        <div class="category-bar">
            <a href="?view=products" class="<%= (categoryParam == null) ? "active" : "" %>">All</a>
            <a href="?view=products&category=root">Root</a>
            <a href="?view=products&category=daily">Daily</a>
            <a href="?view=products&category=spicy">Spicy</a>
            <a href="?view=products&category=leafy">Leafy</a>
            <a href="?view=products&category=milk">Milk</a>
            <a href="?view=products&category=curd">Curd</a>
            <a href="?view=products&category=rice">Rice</a>
            <a href="?view=products&category=dal">Dal</a>
            <a href="?view=products&category=fruit">Fruits</a>
        </div>

        <div class="products">
        <%
        for (Product p : list) {
            double price      = p.getPrice();
            double discount   = p.getDiscount();
            double finalPrice = price - (price * discount / 100);
            double saved      = price - finalPrice;
            String category   = (p.getCategory() != null) ? p.getCategory() : "General";
        %>
        <div class="card">
            <img src="images/<%=p.getImage()%>" alt="<%=p.getProductName()%>">
            <div class="card-body">
                <div class="category"><%=category%></div>
                <div class="discount-badge">🔥 <%=discount%>% OFF</div>
                <h3><%=p.getProductName()%></h3>
                <div class="old-price">₹ <%=price%></div>
                <div class="price">₹ <%=String.format("%.2f", finalPrice)%></div>
                <div style="font-size:13px;color:#16a34a;font-weight:600;">
                    You saved ₹ <%=String.format("%.2f", saved)%>
                </div>
                <div class="stock">Stock: <%=p.getQuantity()%></div>

                <% if (p.getQuantity() <= 0) { %>
                    <div class="out">Out of Stock</div>
                    <a class="cart disabled">Add to Cart</a>
                    <a class="buy  disabled">Buy Now</a>
                <% } else { %>
                    <a href="javascript:void(0)" onclick="addToCart('<%=p.getId()%>')" class="cart">Add to Cart</a>
                    <a href="buyNow?id=<%=p.getId()%>" class="buy">Buy Now</a>
                <% } %>
            </div>
        </div>
        <% } %>
        </div>

        <% } else { %>
        <h2>Welcome to Grocery Shop</h2>
        <% } %>
    </div><!-- /.main -->
</div><!-- /.container -->

<!-- ── Chat launcher button ── -->
<div class="chat-launcher" id="chatLauncher" onclick="toggleChatBox(event)">💬</div>

<!-- ── Chat box ── -->
<div class="chat-box" id="chatBox">
    <div class="chat-header">
        <h4>⚙️ SIBS Support Desk</h4>
        <span onclick="toggleChatBox(event)">✕</span>
    </div>

    <div class="chat-messages" id="chatMessages">
        <div class="msg bot">
            Hi <%=customer.getName()%>! Glad to assist you. 😊
        </div>
        <div class="msg bot">
            Please select the Order ID you are facing an issue with.
        </div>

        <div id="orderSelectionContainer"
             style="margin-bottom:6px;background:#fff;padding:12px;border-radius:12px;border:1px solid #e2e8f0;">
            <div style="color:#64748b;font-size:12px;font-weight:700;margin-bottom:6px;">
                Select Delivered Order:
            </div>
            <select id="supportOrder" onchange="initiateDynamicChatTree()"
                    style="width:100%;padding:10px;background:#f8fafc;border:1px solid #cbd5e1;
                           border-radius:8px;color:#0f172a;outline:none;font-size:13px;
                           font-weight:600;cursor:pointer;">
                <option value="">-- Choose Order ID --</option>
                <%
                Connection conDrop = null;
                PreparedStatement psDrop = null;
                ResultSet rsDrop = null;
                try {
                    conDrop = DBConnection.getConnection();
                    psDrop  = conDrop.prepareStatement(
                        "SELECT bill_id FROM bills WHERE customer_id=? AND status='Delivered' " +
                        "ORDER BY bill_id DESC LIMIT 5"
                    );
                    psDrop.setInt(1, customer.getCustomerId());
                    rsDrop = psDrop.executeQuery();
                    while (rsDrop.next()) {
                        int bid = rsDrop.getInt("bill_id");
                %>
                <option value="<%=bid%>">Order #<%=bid%></option>
                <%
                    }
                } catch (Exception e) {
                    System.out.println("Dropdown DB Error: " + e.getMessage());
                } finally {
                    if (rsDrop  != null) try { rsDrop.close();  } catch (Exception ignore) {}
                    if (psDrop  != null) try { psDrop.close();  } catch (Exception ignore) {}
                    if (conDrop != null) try { conDrop.close(); } catch (Exception ignore) {}
                }
                %>
            </select>
        </div>
    </div><!-- /.chat-messages -->
    
    
    <div style="padding:10px;background:white;border-top:1px solid #e2e8f0;">

<select id="priorityLevel"

style="
width:100%;
padding:10px;
border-radius:10px;
border:1px solid #cbd5e1;
outline:none;
font-size:13px;
font-weight:600;
">

<option value="LOW">🟢 LOW Priority</option>

<option value="MEDIUM">🟡 MEDIUM Priority</option>

<option value="HIGH">🔴 HIGH Priority</option>

</select>

</div>

    <div class="chat-footer">
        <input type="text" id="chatInput" placeholder="Type message…"
               onkeypress="if(event.key==='Enter') sendLiveMessage()">
        <button onclick="sendLiveMessage()">Send</button>
    </div>
</div><!-- /.chat-box -->

<script>
/* ── Cart ──────────────────────────────────────────────────────────────── */
function addToCart(id) {
    if (!id) { alert("Product ID missing"); return; }
    fetch("addToCart?id=" + encodeURIComponent(id))
        .then(res => res.text())
        .then(data => {
            const popup = document.getElementById("popup");
            if (data === "Added") {
                popup.textContent = "✅ Added to Cart";
            } else {
                popup.textContent = "❌ " + data;
            }
            popup.style.display = "block";
            setTimeout(() => { popup.style.display = "none"; }, 1500);
            if (data === "Added") location.reload();
        });
}

/* ── Chat toggle ───────────────────────────────────────────────────────── */
function toggleChatBox(event) {

    if(event){
        event.preventDefault();
        event.stopPropagation();
    }

    const box =
    document.getElementById("chatBox");

    box.style.display =
    (box.style.display === "flex")
    ? "none"
    : "flex";
}

/* ─────────────────────────────────────────────
   WEBSOCKET
───────────────────────────────────────────── */

const wsProtocol =
location.protocol === "https:"
? "wss:"
: "ws:";

let activeOrderId = "";
let socket = null;

function openSocketForOrder(orderId){

    if(socket &&
       socket.readyState === WebSocket.OPEN){

        socket.close();
    }

    const wsUrl =

    wsProtocol +

    "//" +

    location.host +

    "/billing_system/supportChat?order_id=" +

    encodeURIComponent(orderId);

    socket = new WebSocket(wsUrl);

    socket.onopen = () => {

        console.log(
        "CUSTOMER SOCKET CONNECTED"
        );
    };

    socket.onmessage = (event) => {

        try{

            const data =
            JSON.parse(event.data);

            if(
               String(data.order_id)
               !== String(activeOrderId)
            ){
                return;
            }

            if(data.sender === "STAFF"){

                printChatMessage(
                    "Bot",
                    "👨‍💼 Staff: "
                    + escHtml(data.message)
                );
            }

            else if(
                data.sender === "SYSTEM"
            ){

                showSupportStatusCard(
                    data.message
                );
            }

        }catch(err){

            console.error(err);
        }
    };

    socket.onerror = (err) => {

        console.error(
        "SOCKET ERROR",
        err
        );
    };

    socket.onclose = () => {

        console.log(
        "SOCKET CLOSED"
        );
    };
}

/*─────────────────────────────────────────────
   START CHAT FLOW
───────────────────────────────────────────── */

function initiateDynamicChatTree(){

    const dropdown =
    document.getElementById(
    "supportOrder"
    );

    activeOrderId =
    dropdown.value;

    if(!activeOrderId){

        alert(
        "Please select order"
        );

        return;
    }

    openSocketForOrder(
    activeOrderId
    );

    document.getElementById(
    "orderSelectionContainer"
    ).style.display = "none";

    printChatMessage(
    "User",
    "Selected Order #"
    + escHtml(activeOrderId)
    );

    setTimeout(() => {

        printChatMessage(
        "Bot",

        "✅ Order fetched successfully."
        );

        printChatMessage(
        "Bot",

        "Please choose your issue category."
        );

        appendCustomLayout(

        '<div class="sibs-pill-box" id="level1Box">' +

        '<button class="sibs-pill-option" onclick="processLevel1Choice(1)">📦 Product Issues</button>' +

        '<button class="sibs-pill-option" onclick="processLevel1Choice(2)">🚚 Delivery Issues</button>' +

        '<button class="sibs-pill-option" onclick="processLevel1Choice(3)">💳 Payment Issues</button>' +

        '</div>'
        );

    },400);
}

/* ─────────────────────────────────────────────
   LEVEL 1
───────────────────────────────────────────── */

function processLevel1Choice(choiceIndex){

    const oldBox =
    document.getElementById(
    "level1Box"
    );

    if(oldBox){
        oldBox.remove();
    }

    /* PRODUCT ISSUES */

    if(choiceIndex === 1){

        printChatMessage(
        "User",
        "📦 Product Issues"
        );

        setTimeout(() => {

            printChatMessage(
            "Bot",
            "Select product issue:"
            );

            appendCustomLayout(

            '<div class="sibs-pill-box" id="level2Box">' +

            '<button class="sibs-pill-option" onclick="submitTicket(\'Missing Items\')">📦 Missing Items</button>' +

            '<button class="sibs-pill-option" onclick="submitTicket(\'Damaged Product\')">🥑 Damaged Product</button>' +

            '<button class="sibs-pill-option" onclick="submitTicket(\'Wrong Product\')">🔁 Wrong Product</button>' +

            '<button class="sibs-pill-option" onclick="submitTicket(\'Expired Product\')">⚠️ Expired Product</button>' +

            '<button class="sibs-pill-option" onclick="submitTicket(\'Poor Packaging\')">📦 Poor Packaging</button>' +

            '</div>'
            );

        },400);
    }

    /* DELIVERY ISSUES */

    else if(choiceIndex === 2){

        printChatMessage(
        "User",
        "🚚 Delivery Issues"
        );

        setTimeout(() => {

            printChatMessage(
            "Bot",
            "Select delivery issue:"
            );

            appendCustomLayout(

            '<div class="sibs-pill-box" id="level2Box">' +

            '<button class="sibs-pill-option" onclick="submitTicket(\'Delivery Delay\')">⏳ Delivery Delay</button>' +

            '<button class="sibs-pill-option" onclick="submitTicket(\'Rider Behaviour\')">😡 Rider Behaviour</button>' +

            '<button class="sibs-pill-option" onclick="submitTicket(\'Wrong Address\')">📍 Wrong Address</button>' +

            '<button class="sibs-pill-option" onclick="submitTicket(\'Unable To Contact Rider\')">📞 Unable To Contact Rider</button>' +

            '<button class="sibs-pill-option" onclick="submitTicket(\'Order Not Delivered\')">🚫 Order Not Delivered</button>' +

            '</div>'
            );

        },400);
    }

    /* PAYMENT ISSUES */

    else{

        printChatMessage(
        "User",
        "💳 Payment Issues"
        );

        setTimeout(() => {

            printChatMessage(
            "Bot",
            "Select payment issue:"
            );

            appendCustomLayout(

            '<div class="sibs-pill-box" id="level2Box">' +

            '<button class="sibs-pill-option" onclick="submitTicket(\'Double Debit\')">💰 Double Debit</button>' +

            '<button class="sibs-pill-option" onclick="submitTicket(\'Refund Delay\')">💸 Refund Delay</button>' +

            '<button class="sibs-pill-option" onclick="submitTicket(\'Payment Failed\')">❌ Payment Failed</button>' +

            '<button class="sibs-pill-option" onclick="submitTicket(\'Need Invoice\')">🧾 Need Invoice</button>' +

            '<button class="sibs-pill-option" onclick="submitTicket(\'Wallet Issue\')">👛 Wallet Issue</button>' +

            '</div>'
            );

        },400);
    }
}

/* ─────────────────────────────────────────────
   SUBMIT TICKET
───────────────────────────────────────────── */

function submitTicket(issueType){

    const oldBox =
    document.getElementById(
    "level2Box"
    );

    if(oldBox){
        oldBox.remove();
    }

    const custId =
    "<%=customer.getCustomerId()%>";

    const priority =
    document.getElementById(
    "priorityLevel"
    ).value;

    printChatMessage(
    "User",
    "Reported: "
    + escHtml(issueType)
    );

    fetch(
    "TicketManagerServlet",

    {
        method:"POST",

        headers:{
        "Content-Type":
        "application/x-www-form-urlencoded"
        },

        body:

        "bill_id="
        + encodeURIComponent(activeOrderId)

        + "&issue="
        + encodeURIComponent(issueType)

        + "&priority="
        + encodeURIComponent(priority)

        + "&cust_id="
        + encodeURIComponent(custId)
    })

    .then(res => res.text())

    .then(data => {

        if(data === "SUCCESS"){

            printChatMessage(

            "Bot",

            "✅ Ticket created successfully.<br>" +

            "Our support staff will contact you shortly."
            );

            showSupportStatusCard(
            "Ticket Status : OPEN"
            );

        }else{

            printChatMessage(
            "Bot",
            "❌ Ticket creation failed"
            );
        }
    })

    .catch(err => {

        console.error(err);

        printChatMessage(
        "Bot",
        "❌ Server error"
        );
    });
}

/* ─────────────────────────────────────────────
   SEND LIVE MESSAGE
───────────────────────────────────────────── */

function sendLiveMessage(){

    const input =
    document.getElementById(
    "chatInput"
    );

    const text =
    input.value.trim();

    if(!text){
        return;
    }

    if(!activeOrderId){

        alert(
        "Please select order first"
        );

        return;
    }

    if(
       !socket ||
       socket.readyState !== WebSocket.OPEN
    ){

        alert(
        "Connection not ready"
        );

        return;
    }

    const payload = {

        order_id :
        String(activeOrderId),

        sender :
        "CUSTOMER",

        message :
        text
    };

    socket.send(
    JSON.stringify(payload)
    );

    printChatMessage(
    "User",
    escHtml(text)
    );

    input.value = "";
}

/* ─────────────────────────────────────────────
   STATUS CARD
───────────────────────────────────────────── */

function showSupportStatusCard(message){

    const area =
    document.getElementById(
    "chatMessages"
    );

    const div =
    document.createElement("div");

    div.className =
    "support-status-card";

    div.innerHTML =

    	"<div class='status-title'>Support Update</div>"

    	+

    	"<div class='status-body'>"

    	+ escHtml(message)

    	+

    	"</div>"

    	+

    	(
    	message.includes("RESOLVED")

    	?

    	"<div style='margin-top:15px;'>" +

    	"<button onclick='openFeedbackBox()' " +

    	"style=\"background:#7c3aed;color:white;" +

    	"border:none;padding:10px 16px;" +

    	"border-radius:10px;cursor:pointer;" +

    	"font-weight:bold;\">" +

    	"⭐ Give Feedback" +

    	"</button></div>"

    	:

    	""

    	);

    area.appendChild(div);

    area.scrollTop =
    area.scrollHeight;
}

function openFeedbackBox(){

	appendCustomLayout(

	'<div style="background:white;padding:18px;' +

	'border-radius:14px;border:1px solid #cbd5e1;">' +

	'<h3 style="margin-bottom:15px;color:#7c3aed;">' +

	'⭐ Rate Support Experience</h3>' +

	'<select id="feedbackRating" ' +

	'style="width:100%;padding:10px;' +

	'border-radius:10px;margin-bottom:12px;">' +

	'<option value="5">⭐⭐⭐⭐⭐ Excellent</option>' +

	'<option value="4">⭐⭐⭐⭐ Good</option>' +

	'<option value="3">⭐⭐⭐ Average</option>' +

	'<option value="2">⭐⭐ Poor</option>' +

	'<option value="1">⭐ Very Bad</option>' +

	'</select>' +

	'<textarea id="feedbackText" ' +

	'placeholder="Write feedback..." ' +

	'style="width:100%;height:90px;' +

	'padding:10px;border-radius:10px;' +

	'margin-bottom:12px;"></textarea>' +

	'<button onclick="submitFeedback()" ' +

	'style="background:#7c3aed;color:white;' +

	'border:none;padding:10px 16px;' +

	'border-radius:10px;cursor:pointer;">' +

	'✅ Submit Feedback</button>' +

	'</div>'

	);
	}
function submitFeedback(){

	const rating =

	document.getElementById(
	"feedbackRating"
	).value;

	const feedback =

	document.getElementById(
	"feedbackText"
	).value;

	fetch(

	"SubmitFeedbackServlet",

	{

	method:"POST",

	headers:{
	"Content-Type":
	"application/x-www-form-urlencoded"
	},

	body:

	"rating="

	+ encodeURIComponent(rating)

	+

	"&feedback="

	+ encodeURIComponent(feedback)

	}

	)

	.then(r=>r.text())

	.then(data=>{

	alert(
	"⭐ Feedback submitted successfully"
	);
	})

	.catch(()=>{

	alert(
	"❌ Feedback failed"
	);
	});
	}

/* ─────────────────────────────────────────────
   CHAT MESSAGE
───────────────────────────────────────────── */

function printChatMessage(
sender,
htmlText
){

    const area =
    document.getElementById(
    "chatMessages"
    );

    const div =
    document.createElement("div");

    div.className =
    "msg " +

    (
        sender === "User"
        ? "user"
        : "bot"
    );

    div.innerHTML =
    htmlText;

    area.appendChild(div);

    area.scrollTop =
    area.scrollHeight;
}

/* ─────────────────────────────────────────────
   APPEND CUSTOM HTML
───────────────────────────────────────────── */

function appendCustomLayout(
htmlContent
){

    const container =
    document.getElementById(
    "chatMessages"
    );

    if(!container){
        return;
    }

    const div =
    document.createElement("div");

    div.innerHTML =
    htmlContent;

    container.appendChild(div);

    container.scrollTop =
    container.scrollHeight;
}

/* ─────────────────────────────────────────────
   ESCAPE HTML
───────────────────────────────────────────── */

function escHtml(str){

    return String(str)

    .replace(/&/g,"&amp;")

    .replace(/</g,"&lt;")

    .replace(/>/g,"&gt;")

    .replace(/"/g,"&quot;")

    .replace(/'/g,"&#x27;");
}

function toggleNotifications(){

	let panel =

	document.getElementById(
	"notifyPanel"
	);

	panel.style.display =

	(panel.style.display === "block")

	? "none"

	: "block";
	}

	document.addEventListener(
	"click",

	function(e){

	let bell =
	document.querySelector(".bell");

	let panel =
	document.getElementById(
	"notifyPanel"
	);

	if(
	bell &&
	panel &&
	!bell.contains(e.target) &&
	!panel.contains(e.target)
	){

	panel.style.display = "none";

	}
	});
	
	document.querySelector(".bell")
	.addEventListener(
	"click",

	function(){

	fetch("markNotificationsRead");

	let badge =

	document.querySelector(
	".badge"
	);

	if(badge){

	badge.remove();

	}

	});
	
	function deleteNotification(id){

		fetch(
				"DeleteCustomerNotificationServlet?id=" + id
				)

		.then(res => res.text())

		.then(data => {

		location.reload();

		});

		}

		function clearAllNotifications(){

		fetch(
		"clearCustomerNotifications"
		)

		.then(res => res.text())

		.then(data => {

		location.reload();

		});

		}
</script>

</body>
</html>
