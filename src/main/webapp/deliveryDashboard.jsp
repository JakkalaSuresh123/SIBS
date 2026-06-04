<%@ page import="java.util.*" %>
<%@ page import="com.sibs.dao.*" %>
<%@ page import="com.sibs.model.*" %>
<%@ page import="com.sibs.model.Bill" %>
<%@ page import="java.sql.*" %>
<%@ page import="com.sibs.util.DBConnection" %>
<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.ResultSet" %>
<%@ page import="com.sibs.dao.NotificationDAO" %>
<%
String success = (String)session.getAttribute("success");

if(success != null){
%>
<div class="success-box">
    <%=success%>
</div>
<%
    session.removeAttribute("success");
}
%>

<%
DeliveryBoy d = (DeliveryBoy)session.getAttribute("delivery");

if(d == null){
    response.sendRedirect("deliveryLogin.jsp");
    return;
}

DeliveryBoyDAO dao = new DeliveryBoyDAO();
BillDAO bdao = new BillDAO();
ProductDAO pdao = new ProductDAO();

List<Bill> list = dao.getAssignedOrders(d.getId());
List<Bill> reDeliveryList =
dao.getAssignedOrders(d.getId());
List<Bill> deliveredList = dao.getDeliveredOrders(d.getId());

if(deliveredList == null){
    deliveredList = new ArrayList<>();
}

int todayOrders = deliveredList.size();
int deliveredCount = deliveredList.size();
int weeklyOrders = deliveredList.size();

int incentive = 0;
if(weeklyOrders >= 20) incentive = 700;
else if(weeklyOrders >= 15) incentive = 400;
else if(weeklyOrders >= 10) incentive = 200;

int weeklyEarnings = (weeklyOrders * 50) + incentive;

// ✅ CASH COLLECTED
int totalCashCollected = 0;
for(Bill b : deliveredList){
    try{
        String mode = b.getPaymentMethod();
        if("CASH".equalsIgnoreCase(mode) || "COD".equalsIgnoreCase(mode)){
            double amount = (b.getPaidAmount() > 0 ? b.getPaidAmount() : b.getTotalAmount());
            totalCashCollected += amount;
        }
    }catch(Exception e){}
}

// 🔥 CASH SUBMIT TRACKING
double settledAmount = dao.getTotalSettledAmount(d.getId());
double pendingCash = totalCashCollected - settledAmount;

if(pendingCash < 0) pendingCash = 0;
boolean limitExceeded = pendingCash > 0;

/* 🔥 FETCH LATEST STATUS FROM DB */
DeliveryBoy latestBoy = dao.getDeliveryBoyById(d.getId());

long slotStartMillis = 0;

try{

Connection con =
DBConnection.getConnection();

PreparedStatement ps =
con.prepareStatement(

"SELECT slot_start_time " +
"FROM delivery_slots " +
"WHERE delivery_boy_id=? " +
"AND slot_date=CURDATE() " +
"AND status='ONGOING' " +
"AND slot_start_time IS NOT NULL " +
"LIMIT 1"

);

ps.setInt(1,d.getId());

ResultSet rs =
ps.executeQuery();

if(rs.next()){

Timestamp ts =
rs.getTimestamp(
"slot_start_time"
);

if(ts != null){

slotStartMillis =
ts.getTime();

}

}

rs.close();
ps.close();
con.close();

}catch(Exception e){

e.printStackTrace();

}

NotificationDAO ndao =
new NotificationDAO();

List<String> notifications =
ndao.getUserNotifications(
d.getId()
);

int unreadCount =
ndao.getUnreadCount(
d.getId()
);
double withdrawn = latestBoy.getWithdrawnAmount();
double earnings = (todayOrders * 50) - withdrawn;

if(earnings < 0){
    earnings = 0;
}

String currentStatus = latestBoy.getStatus();
String availability = latestBoy.getAvailabilityStatus();

if(availability == null){
    availability = "OFFLINE";
}

/* COD PENDING LIMIT TRIGGER */
if(limitExceeded){
    dao.updateAvailability(d.getId(), "OFFLINE");
    availability = "OFFLINE";
} else {
    availability = latestBoy.getAvailabilityStatus();
    if(availability == null){
        availability = "ONLINE";
    }
}
d.setStatus(currentStatus);

// ==================== 🔥 LATEST ORDER LOOKUP MATRIX ====================
Bill lastAssignedOrder = null;
if (list != null && !list.isEmpty()) {
    Bill potentialActive = list.get(list.size() - 1);
    if (potentialActive != null && potentialActive.getBillId() > 0) {
        lastAssignedOrder = potentialActive;
    }
}

Bill lastDeliveredOrder = null;
if (deliveredList != null && !deliveredList.isEmpty()) {
    Bill potentialDelivered = deliveredList.get(deliveredList.size() - 1);
    if (potentialDelivered != null && potentialDelivered.getBillId() > 0) {
        lastDeliveredOrder = potentialDelivered;
    }
}
%>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>Delivery Dashboard</title>

<style>
*{margin:0;padding:0;box-sizing:border-box;font-family:'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;}
body{
background: linear-gradient(135deg,#020617,#0f172a);
color:white;
padding:20px;
padding-left:260px;
padding-bottom:90px;
}

.header{ margin-bottom:20px; }
.header h2{color:#facc15;}

.welcome{background:linear-gradient(135deg,#facc15,#eab308);color:black;padding:20px;border-radius:12px;margin-bottom:20px;}

.stats{display:flex; flex-wrap: wrap; gap:15px; margin-bottom:20px;}
.stat{flex:1; background:rgba(255,255,255,0.08); padding:15px; border-radius:10px; text-align:center; min-width: 150px;}

.tabs{display:flex;gap:10px;margin-bottom:20px;}
.tab-btn{
    flex:1; padding:10px; border:none; border-radius:8px; cursor:pointer; background:#1e293b; color:white;
}
.tab-active{background:#22c55e;}

.grid{display:grid;grid-template-columns:repeat(auto-fit,minmax(280px,1fr));gap:15px;}
.card{background:rgba(255,255,255,0.05);padding:15px;border-radius:10px; border:1px solid rgba(255,255,255,0.1); margin-bottom:10px;}
.assigned-card{background:rgba(255,255,255,0.08);border:1px solid rgba(255,255,255,0.2);}

.status{padding:5px 10px;border-radius:15px;font-size:12px;margin-top:5px; display:inline-block;}
.placed{background:#2563eb;}
.out{background:#f59e0b;}
.delivered{background:#16a34a;}

.hidden{display:none;}

input[type=number]::-webkit-inner-spin-button,
input[type=number]::-webkit-outer-spin-button { -webkit-appearance: none; margin: 0; }
input[type=number] { -moz-appearance: textfield; }

#payAmount{ transition:0.3s; }

.success-box{
position:fixed; top:20px; left:50%; transform:translateX(-50%);
background: linear-gradient(135deg,#16a34a,#15803d); color:white;
padding:15px 30px; border-radius:14px; font-weight:bold; z-index:9999;
box-shadow: 0 10px 25px rgba(0,0,0,0.35); animation:slideDown 0.4s ease;
}

@keyframes slideDown{
from{ opacity:0; transform: translateX(-50%) translateY(-20px); }
to{ opacity:1; transform: translateX(-50%) translateY(0); }
}

.sidebar{
position:fixed; top:0; left:0; width:230px; height:100vh; background:white; padding:22px;
display:flex; flex-direction:column; gap:16px; box-shadow: 4px 0 20px rgba(0,0,0,0.08); z-index:999;
}

.sidebar-logo{
background: linear-gradient(135deg, #facc15, #f59e0b); padding:18px; border-radius:18px;
font-size:34px; font-weight:800; text-align:center; color:#111827; margin-bottom:10px;
box-shadow: 0 10px 20px rgba(250,204,21,0.3);
}

.menu{ text-decoration:none; padding:15px 18px; border-radius:14px; font-weight:600; display:flex; align-items:center; gap:12px; transition:0.3s; color:#334155; }
.dashboardMenu{ background: linear-gradient(135deg, #3b82f6, #2563eb); color:white; box-shadow: 0 8px 18px rgba(59,130,246,0.25); }
.slotsMenu{ background: linear-gradient(135deg, #8b5cf6, #7c3aed); color:white; box-shadow: 0 8px 18px rgba(139,92,246,0.25); }
.ordersMenu{ background: linear-gradient(135deg, #f97316, #ea580c); color:white; box-shadow: 0 8px 18px rgba(249,115,22,0.25); }
.earningsMenu{ background: linear-gradient(135deg, #22c55e, #16a34a); color:white; box-shadow: 0 8px 18px rgba(34,197,94,0.25); }
.logoutMenu{ background: linear-gradient(135deg, #ef4444, #dc2626); color:white; box-shadow: 0 8px 18px rgba(239,68,68,0.25); }

.menu:hover{ transform: translateX(5px) scale(1.02); opacity:0.92; filter:brightness(1.05); }
.activeMenu{ background: linear-gradient(135deg, #3b82f6, #2563eb) !important; color:white !important; box-shadow: 0 8px 18px rgba(59,130,246,0.25); }

.slotBox{
background: linear-gradient(135deg, #ffffff, #f8fafc); padding:16px; border-radius:16px;
display:flex; justify-content:space-between; align-items:center; flex-wrap:wrap; gap:10px;
margin-bottom:15px; border:1px solid #e2e8f0; box-shadow: 0 8px 20px rgba(0,0,0,0.08); transition:0.3s;
}
.slotBox:hover{ transform: translateY(-3px); box-shadow: 0 12px 25px rgba(0,0,0,0.12); }
.slotBox h3{ color:#0f172a; }
.slotBox p{ color:#475569; }

.bookBtn{ background:#22c55e; padding:9px 14px; border:none; border-radius:8px; color:white; font-weight:bold; cursor:pointer; }
.cancelBtn{ background:#ef4444; padding:9px 14px; border:none; border-radius:8px; color:white; font-weight:bold; cursor:pointer; }
.completedBtn{ background:#475569; padding:9px 14px; border:none; border-radius:8px; color:white; font-weight:bold; }
.completedSlot{ opacity:0.6; }

h3{ white-space:nowrap; }
@keyframes slideIn{ from{ opacity:0; transform:translateX(100px); } to{ opacity:1; transform:translateX(0); } }

.modal-overlay { display: none; position: fixed; top: 0; left: 0; width: 100%; height: 100%; background: rgba(2, 6, 23, 0.85); z-index: 10000; justify-content: center; align-items: center; backdrop-filter: blur(5px); }
.modal-content { background: #0f172a; border: 1px solid rgba(255, 255, 255, 0.1); padding: 25px; border-radius: 16px; width: 90%; max-width: 450px; box-shadow: 0 20px 40px rgba(0,0,0,0.5); }

#successToast, #toastMsg {
    display: none; position: fixed; bottom: 20px; right: 20px; 
    background: #22c55e; color: white; padding: 15px 25px; 
    border-radius: 8px; z-index: 10001; font-weight: bold;
    box-shadow: 0 5px 15px rgba(0,0,0,0.3); animation: slideIn 0.3s ease;
}
#toastMsg { background: #ef4444; }

.bell{

position:fixed;

top:20px;
right:110px;

font-size:26px;

cursor:pointer;

z-index:99999;

color:#facc15;
}

.badge{

position:absolute;

top:-8px;
right:-10px;

background:#ef4444;

color:white;

font-size:11px;

padding:3px 7px;

border-radius:50%;

font-weight:bold;
}

.notify-panel{

display:none;

position:fixed;

top:65px;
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
}
</style>

<script>
function showSuccessToast(message){
    let toast = document.getElementById("successToast");
    toast.innerHTML = message;
    toast.style.display = "block";
    setTimeout(() => { toast.style.display = "none"; },3000);
}

function showToast(message){
    let toast = document.getElementById("toastMsg");
    toast.innerHTML = message;
    toast.style.display = "block";
    setTimeout(() => { toast.style.display = "none"; },3000);
}

function showTab(tab){
    document.getElementById("assigned").classList.add("hidden");
    document.getElementById("delivered").classList.add("hidden");
    document.getElementById("bookedSlots").classList.add("hidden");
    document.getElementById("earningsTab").classList.add("hidden");

    if(tab == "assigned"){
        document.getElementById("assigned").classList.remove("hidden");
    } else if(tab == "delivered"){
        document.getElementById("delivered").classList.remove("hidden");
    } else if(tab == "bookedSlots"){
        document.getElementById("bookedSlots").classList.remove("hidden");
        updateBookedSlotsUI();
    } else if(tab == "earnings"){
        document.getElementById("earningsTab").classList.remove("hidden");
    }
}

function openSupportPopup() { document.getElementById("supportPopup").style.display = "flex"; }
function closeSupportPopup() { document.getElementById("supportPopup").style.display = "none"; }
function openUpiPopup(){ document.getElementById("upiPopup").style.display="flex"; }
function closeUpiPopup(){ document.getElementById("upiPopup").style.display="none"; }
function openWithdrawPopup(){ document.getElementById("withdrawPopup").style.display="flex"; }
function closeWithdrawPopup(){ document.getElementById("withdrawPopup").style.display="none"; }

function setAmount(){
    let amt = document.getElementById("payAmount").value;
    let max = <%=pendingCash%>;
    if(amt <= 0 || amt > max){ alert("Enter valid amount"); return false; }
    document.getElementById("hiddenAmount").value = amt;
    return true;
}

function updateQR(){
    let amt = document.getElementById("payAmount").value;
    if(amt <= 0) return;
    let url = "https://api.qrserver.com/v1/create-qr-code/?size=150x150&data=upi://pay?pa=sibs@upi&pn=SIBS&am=" + amt + "&cu=INR";
    document.getElementById("qrImage").src = url;
}

function openSlots(){
    document.getElementById("slotsPopup").style.display="flex";
    document.getElementById("slotDate").valueAsDate = new Date();
    loadSlots();
}
function closeSlots(){ document.getElementById("slotsPopup").style.display="none"; }
</script>
<script src="https://checkout.razorpay.com/v1/checkout.js"></script>

<script>
function payCOD(amount){

    var options = {

        key: "rzp_test_SfgJ4HJXuXDWqy",

        amount: amount * 100,

        currency: "INR",

        name: "SIBS",

        description: "COD Settlement",

        handler: function (response) {

            window.location.href =
            "payNow?amount=" + amount +
            "&paymentId=" +
            response.razorpay_payment_id;

        }
    };

    var rzp = new Razorpay(options);

    rzp.open();
}
</script>
</head>

<script>
let deliveryId = "<%=d.getId()%>";
let bookedSlots = JSON.parse(localStorage.getItem("bookedSlots_" + deliveryId)) || [];
let cancelledSlots = JSON.parse(localStorage.getItem("cancelledSlots_" + deliveryId)) || [];
let breakSeconds = parseInt(localStorage.getItem("breakSeconds_" + deliveryId)) || 0;
let breakInterval = null;
let breakRunning = localStorage.getItem("breakRunning_" + deliveryId) === "true";

function updateDutyTimer(){

    let currentAvailability = "<%=availability%>";

    console.log("Availability =", currentAvailability);
    console.log(
        "SlotStart =",
        document.getElementById("slotStartTime").value
    );

    if(currentAvailability !== "ONLINE"){
        document.getElementById("liveTimer").innerHTML = "0h 0m 0s";
        return;
    }

    let slotStart = parseInt(
        document.getElementById("slotStartTime").value
    );

    if(!slotStart || slotStart <= 0){
        document.getElementById("liveTimer").innerHTML = "0h 0m 0s";
        return;
    }

    let now = new Date().getTime();

    let totalBreak =
        parseInt(localStorage.getItem("totalBreak_" + deliveryId)) || 0;

    let seconds =
        Math.floor(((now - slotStart) / 1000) - totalBreak);

    if(seconds < 0) seconds = 0;

    let hrs = Math.floor(seconds / 3600);
    let mins = Math.floor((seconds % 3600) / 60);
    let secs = seconds % 60;

    document.getElementById("liveTimer").innerHTML =
        hrs + "h " + mins + "m " + secs + "s";
}

setInterval(updateDutyTimer, 1000);
updateDutyTimer();
</script>

<script>
function loadSlots(){
    let container = document.getElementById("slotsContainer");
    container.innerHTML = "";
    let slots = [
        ["12 AM","2 AM"], ["2 AM","4 AM"], ["4 AM","6 AM"], ["6 AM","8 AM"],
        ["8 AM","10 AM"], ["10 AM","12 PM"], ["12 PM","2 PM"], ["2 PM","4 PM"],
        ["4 PM","6 PM"], ["6 PM","8 PM"], ["8 PM","10 PM"], ["10 PM","12 AM"]
    ];

    let currentHour = new Date().getHours();
    let todayDate = new Date().toISOString().split("T")[0];
    let selectedDate = document.getElementById("slotDate").value;

    for(let i=0; i<slots.length; i++){
        let slot = slots[i];
        let startHour = i * 2;
        let completed = false;

        if(selectedDate < todayDate){ completed = true; }
        else if(selectedDate === todayDate && currentHour >= startHour + 2){ completed = true; }

        let running = false;

        if(selectedDate === todayDate &&
           currentHour >= startHour &&
           currentHour < startHour + 2)
        {
            running = true;

            fetch(
                "startSlotTimer?deliveryBoyId=<%=d.getId()%>" +
                "&slotDate=" + selectedDate +
                "&slotStart=" + encodeURIComponent(slot[0])
            );
        }

        let slotKey = selectedDate + "-" + slot[0];
        let booked = bookedSlots.includes(slotKey);
        let cancelled = cancelledSlots.includes(slotKey);
        let html = "";

        if(completed && !running && !booked && !cancelled){
            html += '<div class="slotBox completedSlot"><div><h3>' + slot[0] + ' - ' + slot[1] + '</h3><p>Slot Completed</p></div><button class="completedBtn">Completed</button></div>';
        } else if(running && !booked && !cancelled){
            html += '<div class="slotBox" style="background:#f59e0b;"><div><h3>' + slot[0] + ' - ' + slot[1] + '</h3><p style="color:white;">Slot Running</p></div><button class="completedBtn">Running</button></div>';
        } else if(cancelled){
            html += '<div class="slotBox" style="background:#dc2626;"><div><h3>' + slot[0] + ' - ' + slot[1] + '</h3><p style="color:#fecaca;">Slot Cancelled</p></div><button class="cancelBtn">Cancelled</button></div>';
        } else if(booked){
            html += '<div class="slotBox" style="background:#2563eb;"><div><h3>' + slot[0] + ' - ' + slot[1] + '</h3><p style="color:#bfdbfe;">Slot Booked</p></div><div style="display:flex;gap:8px;"><button class="completedBtn">Booked</button><button class="cancelBtn" onclick="cancelSlot(\'' + slot[0] + '\')">Cancel</button></div></div>';
        } else {
            html += '<div class="slotBox"><div><h3>' + slot[0] + ' - ' + slot[1] + '</h3><p>2 Hours Slot</p></div><div style="display:flex;gap:10px;"><button class="bookBtn" onclick="bookSlot(\'' + slot[0] + '\',\'' + slot[1] + '\')">Book</button></div></div>';
        }
        container.innerHTML += html;
    }
}

// REST OF SLOT HANDLING LOGIC RE-BIND STATEMENTS
function bookSlot(start,end){
    let selectedDate = document.getElementById("slotDate").value;
    if(selectedDate == "") { alert("Please select date"); return; }
    let slotKey = selectedDate + "-" + start;
    if(bookedSlots.includes(slotKey)){ alert("Slot already booked"); return; }

    bookedSlots.push(slotKey);
    localStorage.setItem("bookedSlots_" + deliveryId, JSON.stringify(bookedSlots));
    loadSlots();
    updateBookedSlotsUI();

    fetch("<%=request.getContextPath()%>/bookSlot?deliveryBoyId=<%=d.getId()%>&date=" + encodeURIComponent(selectedDate) + "&start=" + encodeURIComponent(start) + "&end=" + encodeURIComponent(end))
    .then(res => res.text())
    .then(data => {
        showSuccessToast("&#9989; Slot " + start + " booked successfully");
        loadSlots();
    });
    
    fetch(

    		"addDeliveryNotification?deliveryBoyId=<%=d.getId()%>&msg=" +

    		encodeURIComponent(

    		"📅 Slot booked successfully: " +

    		start + " - " + end

    		)

    		)

    		.then(res => res.text())

    		.then(data => {

    		location.reload();

    		});
}

function cancelSlot(start,isBreakCancel=false){
    let selectedDate = document.getElementById("slotDate").value;
    let slotKey = selectedDate + "-" + start;

    bookedSlots = bookedSlots.filter(slot => slot != slotKey);
    localStorage.setItem("bookedSlots_" + deliveryId, JSON.stringify(bookedSlots));

    if(isBreakCancel && !cancelledSlots.includes(slotKey)){ cancelledSlots.push(slotKey); }
    localStorage.setItem("cancelledSlots_" + deliveryId, JSON.stringify(cancelledSlots));

    fetch("<%=request.getContextPath()%>/cancelSlot?deliveryBoyId=<%=d.getId()%>&date=" + encodeURIComponent(selectedDate) + "&start=" + encodeURIComponent(start))
    .then(res => res.text())
    .then(data => {
        alert(data);
        loadSlots();
        updateBookedSlotsUI();
    });
    
    /* 🔔 SLOT CANCEL NOTIFICATION */

    fetch(

    "<%=request.getContextPath()%>/addDeliveryNotification?deliveryBoyId=<%=d.getId()%>&msg=" +

    encodeURIComponent(

    (isBreakCancel

    ?

    "☕ Slot auto-cancelled due to break timeout: "

    :

    "❌ Slot cancelled manually: ")

    + start

    )

    )

    .then(res => res.text())

    .then(data => {

    location.reload();

    });
}

function updateBookedSlotsUI(){
    let container = document.getElementById("bookedSlotsContainer");
    container.innerHTML = "";
    let todayDate = new Date().toISOString().split("T")[0];

    for(let i=0; i<bookedSlots.length; i++){
        let slot = bookedSlots[i];
        if(!slot.startsWith(todayDate)){ continue; }
        container.innerHTML += '<div class="card"><h3>&#128197; ' + slot + '</h3><p style="margin-top:10px;color:#22c55e;font-weight:bold;">Booked</p></div>';
    }
    if(container.innerHTML == ""){
        container.innerHTML = '<div class="card"><h3>No booked slots today</h3></div>';
    }
}

function updateBreakTimer(){
    breakSeconds--;
    localStorage.setItem("breakSeconds_" + deliveryId, breakSeconds);
    let timerDiv = document.getElementById("breakTimer");
    timerDiv.style.display = "block";
    timerDiv.innerHTML = "&#9749; Break Left: " + Math.floor(breakSeconds/60) + "m " + (breakSeconds%60) + "s";

    if(breakSeconds <= 0){
        clearInterval(breakInterval);
        breakRunning = false; breakSeconds = 0;
        localStorage.removeItem("breakRunning_" + deliveryId);
        localStorage.removeItem("breakSeconds_" + deliveryId);

        let currentHour = new Date().getHours();
        let currentSlot = "";
        if(currentHour >= 0 && currentHour < 2) currentSlot = "12 AM";
        else if(currentHour >= 2 && currentHour < 4) currentSlot = "2 AM";
        else if(currentHour >= 4 && currentHour < 6) currentSlot = "4 AM";
        else if(currentHour >= 6 && currentHour < 8) currentSlot = "6 AM";
        else if(currentHour >= 8 && currentHour < 10) currentSlot = "8 AM";
        else if(currentHour >= 10 && currentHour < 12) currentSlot = "10 AM";
        else if(currentHour >= 12 && currentHour < 14) currentSlot = "12 PM";
        else if(currentHour >= 14 && currentHour < 16) currentSlot = "2 PM";
        else if(currentHour >= 16 && currentHour < 18) currentSlot = "4 PM";
        else if(currentHour >= 18 && currentHour < 20) currentSlot = "6 PM";
        else if(currentHour >= 20 && currentHour < 22) currentSlot = "8 PM";
        else currentSlot = "10 PM";

        cancelSlot(currentSlot,true);
        fetch("changeAvailability?status=OFFLINE");
        alert("Break limit exceeded!\nCurrent slot cancelled.");
        
        document.getElementById("breakBtn").innerHTML = "☕ Break";
        document.getElementById("breakTimer").style.display = "none";
        window.location.reload();
    }
}

function toggleBreak(){
    let currentHour = new Date().getHours();
    let currentSlot = "";
    if(currentHour >= 0 && currentHour < 2) currentSlot = "12 AM";
    else if(currentHour >= 2 && currentHour < 4) currentSlot = "2 AM";
    else if(currentHour >= 4 && currentHour < 6) currentSlot = "4 AM";
    else if(currentHour >= 6 && currentHour < 8) currentSlot = "6 AM";
    else if(currentHour >= 8 && currentHour < 10) currentSlot = "8 AM";
    else if(currentHour >= 10 && currentHour < 12) currentSlot = "10 AM";
    else if(currentHour >= 12 && currentHour < 14) currentSlot = "12 PM";
    else if(currentHour >= 14 && currentHour < 16) currentSlot = "2 PM";
    else if(currentHour >= 16 && currentHour < 18) currentSlot = "4 PM";
    else if(currentHour >= 18 && currentHour < 20) currentSlot = "6 PM";
    else if(currentHour >= 20 && currentHour < 22) currentSlot = "8 PM";
    else currentSlot = "10 PM";

    let todayDate = new Date().toISOString().split("T")[0];
    let currentSlotKey = todayDate + "-" + currentSlot;

    if(!bookedSlots.includes(currentSlotKey)){
        showToast("&#9749; Break works only during active booked slot");
        return;
    }

    if(!breakRunning){
        breakRunning = true; breakSeconds = 600;
        localStorage.setItem("breakStart_" + deliveryId, new Date().getTime());
        localStorage.setItem("breakRunning_" + deliveryId, "true");
        localStorage.setItem("breakSeconds_" + deliveryId, breakSeconds);
        document.getElementById("breakBtn").innerHTML = "&#9654; Resume";
        fetch("changeAvailability?status=BREAK");
        clearInterval(breakInterval);
        breakInterval = setInterval(updateBreakTimer, 1000);
    } else {
        clearInterval(breakInterval);
        breakRunning = false;
        let breakStart = parseInt(localStorage.getItem("breakStart_" + deliveryId));
        if(breakStart){
            let breakDuration = Math.floor((new Date().getTime() - breakStart) / 1000);
            let oldBreak = parseInt(localStorage.getItem("totalBreak_" + deliveryId)) || 0;
            localStorage.setItem("totalBreak_" + deliveryId, oldBreak + breakDuration);
            localStorage.removeItem("breakStart_" + deliveryId);
        }
        breakSeconds = 0;
        localStorage.removeItem("breakRunning_" + deliveryId);
        localStorage.removeItem("breakSeconds_" + deliveryId);
        document.getElementById("breakBtn").innerHTML = "☕ Break";
        document.getElementById("breakTimer").style.display = "none";
        fetch("changeAvailability?status=ONLINE");
    }
}
</script>

<body>
<div id="successToast"></div>
<div id="toastMsg"></div>

<div style="position:fixed; top:20px; right:20px; z-index:9999; display:flex; flex-direction:column; align-items:flex-end; gap:10px;">
    <button id="breakBtn" onclick="toggleBreak()" style="padding:10px 15px; border:none; border-radius:8px; cursor:pointer; background:#f59e0b; color:black; font-weight:bold;">&#9749; Break</button>
    <div id="breakTimer" style="display:none; background:rgba(0,0,0,0.8); padding:5px 10px; border-radius:6px; font-size:12px;"></div>
</div>


<div class="bell"
onclick="toggleNotifications()">

🔔

<% if(unreadCount > 0){ %>

<span class="badge">
<%=unreadCount%>
</span>

<% } %>

</div>

<div class="sidebar">
    <div class="sidebar-logo">SIBS</div>
    <a href="deliveryDashboard.jsp" class="menu dashboardMenu activeMenu">&#127968; Dashboard</a>
    <a href="#" onclick="openSlots()" class="menu slotsMenu">&#128197; Slots</a>
    <a href="#" onclick="showTab('bookedSlots')" class="menu" style="background: linear-gradient(135deg, #0ea5e9, #0284c7); box-shadow: 0 8px 18px rgba(14,165,233,0.25); color: white;">&#128203; Booked Slots</a>
    <a href="#" onclick="showTab('delivered')" class="menu ordersMenu">&#128230; Orders</a>
    <a href="#" onclick="showTab('earnings')" class="menu earningsMenu">&#128176; Earnings</a>
    <a href="#" onclick="openSupportPopup()" class="menu" style="background: linear-gradient(135deg, #ef4444, #b91c1c); box-shadow: 0 8px 18px rgba(239,68,68,0.25); color:white;">⚠️ Help Center</a>
    


    
    <a href="deliveryLogout" class="menu logoutMenu">&#128682; Logout</a>
</div>

<div class="header"><h2>&#128666; SIBS Delivery Console</h2></div>

<div class="welcome">
    <h3>Welcome <%=d.getName()%> &#128075;</h3>
    <p>Deliver fast. Earn more.</p>
    <div style="margin-top:16px; display:flex; justify-content:space-between; align-items:center; flex-wrap:wrap; gap:12px;">
        <div style="display:flex; align-items:center; gap:10px;">
            <a href="changeAvailability?status=<%= "ONLINE".equalsIgnoreCase(availability) ? "OFFLINE" : "ONLINE" %>" style="text-decoration:none;">
                <div style="width:95px; height:42px; border-radius:50px; padding:4px; display:flex; align-items:center; transition:0.3s; background: <%= "ONLINE".equalsIgnoreCase(availability) ? "#22c55e" : "#ef4444" %>;">
                    <div style="width:34px; height:34px; border-radius:50%; background:white; display:flex; justify-content:center; align-items:center; font-size:16px; font-weight:bold; color:black; transform: <%= "ONLINE".equalsIgnoreCase(availability) ? "translateX(52px)" : "translateX(0px)" %>; transition:0.3s;">&#9679;</div>
                </div>
            </a>
            <div>
                <div style="font-size:14px; font-weight:bold; color:black;"><%=availability%></div>
                <div style="font-size:12px; opacity:0.7;">Tap to change status</div>
            </div>
        </div>
        <div style="background:rgba(0,0,0,0.12); padding:12px 18px; border-radius:14px; font-size:13px; font-weight:600; color:black; min-width:180px; text-align:center;">
            &#128339; Duty Time
            <div style="margin-top:4px; font-size:18px; font-weight:bold;"><span id="liveTimer">0h 0m 0s</span></div>
        </div>
        <input type="hidden"
id="slotStartTime"
value="<%=slotStartMillis%>">
    </div>
</div>

<div class="stats">
    <div class="stat"><h3><%=todayOrders%></h3><p>Today's Orders</p></div>
    <div class="stat">
        <h3>&#8377;<%=earnings%></h3><p>Today's Earnings</p>
        <button onclick="openWithdrawPopup()" style="background:linear-gradient(135deg,#22c55e,#15803d); color:white; padding:6px 12px; border:none; border-radius:6px; font-size:11px; font-weight:bold; cursor:pointer; margin-top:5px;">Withdraw</button>
    </div>
    <div class="stat"><h3>&#8377;<%=totalCashCollected%></h3><p>Cash Collected</p></div>
    <div class="stat">
        <h3 style="color:#facc15;">&#8377;<%=pendingCash%></h3><p>To Deposit</p>
        <% if(pendingCash > 0){ %>
           <button onclick="payCOD(<%=pendingCash%>)"
style="background:#dc2626;padding:6px 12px;border:none;border-radius:6px;font-weight:bold;color:white;font-size:11px;margin-top:5px;cursor:pointer;">
    Pay Now
</button>
        <% } %>
    </div>
    <div class="stat"><h3>&#8377;<%=weeklyEarnings%></h3><p>Weekly Earnings</p></div>
    <div class="stat"><h3><%=deliveredCount%></h3><p>Delivered Orders</p></div>
</div>

<div class="grid" style="margin-bottom: 20px;">
    <div class="card" style="grid-column: 1/-1; border-left: 4px solid #facc15; background: rgba(250, 204, 21, 0.05);">
        <h3 style="color: #facc15;">📌 Last Order Processing Activity Log</h3>
        <div style="margin-top: 10px; display: flex; flex-wrap: wrap; gap: 20px; font-size: 14px;">
            
            <% if (lastAssignedOrder != null && lastAssignedOrder.getBillId() > 0) { %>
                <div style="flex: 1; min-width: 250px; background: rgba(255,255,255,0.03); padding: 12px; border-radius: 8px;">
                    <p style="color: #67e8f9; font-weight: bold; margin-bottom: 4px;">🔄 Last Assigned Running Order:</p>
                    <p>Order ID: <b>#<%= lastAssignedOrder.getBillId() %></b></p>
                    <p>Value: <b>&#8377;<%= lastAssignedOrder.getTotalAmount() %></b> | Method: <b><%= lastAssignedOrder.getPaymentMethod() %></b></p>
                </div>
            <% } else { %>
                <div style="flex: 1; min-width: 250px; background: rgba(239, 68, 68, 0.1); padding: 12px; border-radius: 8px; border: 1px dashed rgba(239, 68, 68, 0.3);">
                    <p style="color: #f87171; font-weight: bold; margin-bottom: 4px;">⚠️ Ongoing Status Update:</p>
                    <p style="font-size: 13px; color: #cbd5e1;">No active assignments at the moment. Awaiting the next route allocation.</p>
                </div>
            <% } %>

            <% if (lastDeliveredOrder != null && lastDeliveredOrder.getBillId() > 0) { %>
                <div style="flex: 1; min-width: 250px; background: rgba(255,255,255,0.03); padding: 12px; border-radius: 8px;">
                    <p style="color: #4ade80; font-weight: bold; margin-bottom: 4px;">✅ Last Completed Shipment Record:</p>
                    <p>Order ID: <b>#<%= lastDeliveredOrder.getBillId() %></b></p>
                    <p>Settled Collected Value: <b>&#8377;<%= lastDeliveredOrder.getTotalAmount() %></b> | Method: <b><%= lastDeliveredOrder.getPaymentMethod() %></b></p>
                </div>
            <% } else { %>
                <div style="flex: 1; min-width: 250px; opacity: 0.5; background: rgba(255,255,255,0.03); padding: 12px; border-radius: 8px;">
                    <p>✅ Historical shipment data baseline logs are currently empty.</p>
                </div>
            <% } %>

        </div>
    </div>
</div>

<% if(limitExceeded){ %>
<div style="margin-bottom:20px; padding:12px; background:#dc2626; color:white; border-radius:8px; text-align:center; font-weight:bold;">
   &#9888; Pending COD amount found! Please settle immediately to continue deliveries.
</div>
<% } %>


<!-- STAFF RESPONSES -->



<div class="tabs">
    <button id="btnAssigned" class="tab-btn tab-active" onclick="showTab('assigned')">Assigned Orders</button>
    <button id="btnDelivered" class="tab-btn" onclick="showTab('delivered')">Delivered Logs</button>
</div>

<div id="assigned" class="grid">


<!-- 🔥 RE-DELIVERY ORDERS -->

<%

if(reDeliveryList != null &&
!reDeliveryList.isEmpty()){

for(Bill b : reDeliveryList){

if("Out For Delivery".equalsIgnoreCase(
b.getStatus()
)){

%>

<div class="card"

style="
border-left:4px solid #f59e0b;
background:
rgba(245,158,11,0.08);
">

<h3>

🚚 Re-Delivery Order

#<%=b.getBillId()%>

</h3>

<p style="
margin-top:8px;
font-size:13px;
color:#cbd5e1;
">

📍

<%=b.getAddress()%>

</p>

<p style="
margin-top:8px;
font-size:13px;
color:#22c55e;
">

💰 ₹<%=b.getTotalAmount()%>

</p>

<div style="
margin-top:12px;
display:flex;
gap:8px;
">

<a

href="deliveryDetails.jsp?billId=<%=b.getBillId()%>"

style="
padding:8px 14px;
background:#16a34a;
border-radius:8px;
color:white;
font-size:12px;
text-decoration:none;
font-weight:bold;
">

🚚 Start Re-Delivery

</a>

</div>

</div>

<%
}
}
}
%>


    <% if(list != null && !list.isEmpty()){ 
        for(Bill b : list){ %>
            <div class="card" style="border-left: 4px solid #2563eb;">
                <h3>📦 Order #<%=b.getBillId()%></h3>
                <p style="margin-top:5px; font-size:13px; color:#cbd5e1;">Payment Mode: <b><%=b.getPaymentMethod()%></b></p>
                <p style="font-size:13px; color:#cbd5e1;">Total Value: <b>&#8377;<%=b.getTotalAmount()%></b></p>
               <div style="
margin-top:12px;
display:flex;
gap:8px;
flex-wrap:wrap;
">

<!-- START DELIVERY -->

<a

href="deliveryDetails.jsp?billId=<%=b.getBillId()%>"

style="
padding:6px 12px;
background:#16a34a;
border-radius:6px;
color:white;
font-size:12px;
text-decoration:none;
font-weight:bold;
">

🚚 Start Delivery

</a>

<!-- REJECT ORDER -->

<form
action="rejectOrder"
method="post"
style="margin:0;">

<input
type="hidden"
name="billId"
value="<%=b.getBillId()%>">

<input
type="hidden"
name="reason"
value="Rejected by delivery partner">

<button

onclick="openRejectPopup(<%=b.getBillId()%>)"

style="
padding:6px 12px;
background:#dc2626;
border:none;
border-radius:6px;
color:white;
font-size:12px;
font-weight:bold;
cursor:pointer;
">

❌ Reject

</button>
</form>

<!-- ISSUE ALERT -->

<button
onclick="openSupportPopup()"

style="
padding:6px 12px;
background:#f59e0b;
border:none;
border-radius:6px;
color:white;
font-size:12px;
cursor:pointer;
font-weight:bold;
">

⚠️ Issue Alert

</button>

</div>
            </div>
    <%  } 
       } else { %>
        <div class="card" style="grid-column: 1/-1; text-align:center; padding:20px; opacity:0.6;">
            <h3>No running live active trip assignments matching right now.</h3>
        </div>
    <% } %>
</div>

<div id="delivered" class="grid hidden">
    <% if(!deliveredList.isEmpty()){ 
        for(Bill b : deliveredList){ %>
            <div class="card" style="border-left: 4px solid #16a34a;">
                <h3>✅ Order #<%=b.getBillId()%></h3>
                <p style="margin-top:4px; font-size:13px;">Method: <%=b.getPaymentMethod()%></p>
                <p style="font-size:13px; color:#22c55e;">Collected amount: &#8377;<%=b.getTotalAmount()%></p>
            </div>
    <%  } 
       } else { %>
        <div class="card" style="grid-column: 1/-1; text-align:center; padding:20px; opacity:0.6;">
            <h3>No historical archiving found.</h3>
        </div>
    <% } %>
</div>

<div id="bookedSlots" class="grid hidden"><div id="bookedSlotsContainer" style="grid-column: 1/-1;" class="grid"></div></div>
<div id="earningsTab" class="grid hidden">
    <div class="card" style="grid-column: 1/-1;">
        <h3>&#128181; Statement Records Log</h3>
        <p style="margin-top:10px; color:#cbd5e1;">Base trip matrix updates and performance variables display here.</p>
    </div>
</div>

<!-- SUPPORT POPUP -->

<div id="supportPopup"

style="
display:none;
position:fixed;
top:0;
left:0;
width:100%;
height:100%;
background:rgba(0,0,0,0.75);
justify-content:center;
align-items:center;
z-index:10000;
backdrop-filter:blur(8px);
">

<div style="
width:95%;
max-width:520px;

background:
linear-gradient(
135deg,
#0f172a,
#1e293b
);

padding:28px;
border-radius:26px;

border:
1px solid rgba(255,255,255,0.08);

box-shadow:
0 20px 50px rgba(0,0,0,0.45);
">

<!-- TITLE -->

<h2 style="
color:#facc15;
font-size:30px;
font-weight:800;
margin-bottom:10px;
">

🚨 Live Delivery Support Desk

</h2>

<p style="
color:#cbd5e1;
line-height:1.7;
margin-bottom:25px;
">

Raise live delivery support tickets instantly.

</p>

<form action="ReportIssueServlet"
method="post">

<input
type="hidden"
name="staff_id"
value="<%=d.getId()%>">

<!-- ORDER ID -->

<label style="
font-weight:bold;
display:block;
margin-bottom:8px;
">

📦 Enter Order ID

</label>

<input

type="number"

name="bill_id"

placeholder="Enter Order ID"

required

style="
width:100%;
padding:14px;

border:none;
border-radius:14px;

background:#1e293b;
color:white;

font-size:15px;
outline:none;

margin-bottom:20px;
">

<!-- ISSUE -->

<label style="
font-weight:bold;
display:block;
margin-bottom:8px;
">

⚠ Select Reason

</label>

<select

name="issue_type"

id="issueType"

required

onchange="toggleReasonBox()"

style="
width:100%;
padding:14px;

border:none;
border-radius:14px;

background:#1e293b;
color:white;

font-size:15px;
outline:none;

margin-bottom:20px;
">

<option value="">
Choose Reason
</option>

<option value="Customer not responding">
Customer not responding
</option>

<option value="Wrong address">
Wrong address
</option>

<option value="Customer asked cancel">
Customer asked cancel
</option>

<option value="Phone switched off">
Phone switched off
</option>

<option value="Unable to locate address">
Unable to locate address
</option>

<option value="Bike puncture">
Bike puncture
</option>

<option value="Vehicle issue">
Vehicle issue
</option>

<option value="Heavy traffic">
Heavy traffic
</option>

<option value="Payment issue">
Payment issue
</option>

<option value="Order damaged">
Order damaged
</option>

<option value="Order items missing">
Order items missing
</option>

<option value="OTHER">
Other
</option>

</select>

<!-- MANUAL REASON -->

<div id="reasonBox"

style="display:none;">

<label style="
font-weight:bold;
display:block;
margin-bottom:8px;
">

📝 Type Reason

</label>

<textarea

name="description"

placeholder="Type your reason..."

style="
width:100%;
height:100px;

padding:14px;

border:none;
border-radius:14px;

background:#1e293b;
color:white;

font-size:15px;
outline:none;

resize:none;

margin-bottom:20px;
"></textarea>

</div>

<button
type="submit"

style="
width:100%;

padding:15px;

border:none;
border-radius:16px;

background:
linear-gradient(
135deg,
#ef4444,
#dc2626
);

color:white;

font-size:16px;
font-weight:bold;

cursor:pointer;
">

🚨 Raise Ticket

</button>

</form>

</div>

</div>


<!-- REJECT POPUP -->

<div id="rejectPopup"

style="
display:none;
position:fixed;
top:0;
left:0;
width:100%;
height:100%;
background:rgba(0,0,0,0.75);
justify-content:center;
align-items:center;
z-index:10000;
backdrop-filter:blur(8px);
">

<div style="
width:95%;
max-width:420px;

background:
linear-gradient(
135deg,
#0f172a,
#1e293b
);

padding:24px;
border-radius:22px;
">

<h2 style="
color:#ef4444;
margin-bottom:18px;
">

❌ Reject Delivery

</h2>

<form
action="rejectOrder"
method="post">

<input
type="hidden"
name="billId"
id="rejectBillId">

<label style="
display:block;
margin-bottom:8px;
font-weight:bold;
">

Select Reason

</label>

<select

name="reason"

required

style="
width:100%;
padding:12px;
border:none;
border-radius:12px;
background:#1e293b;
color:white;
margin-bottom:18px;
">

<option value="">
Choose Reason
</option>

<option value="Vehicle Issue">
Vehicle Issue
</option>

<option value="Heavy Traffic">
Heavy Traffic
</option>

<option value="Customer Not Responding">
Customer Not Responding
</option>

<option value="Wrong Address">
Wrong Address
</option>

<option value="Order Damaged">
Order Damaged
</option>

<option value="Health Emergency">
Health Emergency
</option>

<option value="Unable To Deliver">
Unable To Deliver
</option>

</select>

<div style="
display:flex;
gap:10px;
">

<button
type="submit"

style="
flex:1;
padding:12px;
background:#dc2626;
border:none;
border-radius:12px;
color:white;
font-weight:bold;
cursor:pointer;
">

Reject Order

</button>

<button
type="button"
onclick="closeRejectPopup()"

style="
flex:1;
padding:12px;
background:#475569;
border:none;
border-radius:12px;
color:white;
font-weight:bold;
cursor:pointer;
">

Cancel

</button>

</div>

</form>

</div>

</div>


<script>
function submitDeliveryIssue(event) {
    event.preventDefault();
    let orderId = document.getElementById("issueOrderId").value;
    let remarks = document.getElementById("issueRemarks").value;
    
    if(!orderId || orderId.trim() === "") { 
        showToast("Please provide a valid Order ID sequence!"); 
        return false; 
    }
    
    fetch("<%=request.getContextPath()%>/submitTripIssue?orderId=" + encodeURIComponent(orderId) + "&remarks=" + encodeURIComponent(remarks))
    .then(res => res.text())
    .then(data => {
        showSuccessToast("🚨 Ticket successfully registered with staff dashboard logs.");
        closeSupportPopup();
    }).catch(err => { 
        showToast("Failed to transmit support alert pipeline."); 
    });
    return false;
}
</script>
<script>

function toggleReasonBox(){

let val =

document.getElementById(
"issueType"
).value;

let box =

document.getElementById(
"reasonBox"
);

if(val === "OTHER"){

box.style.display = "block";

}else{

box.style.display = "none";

}

}

function openRejectPopup(billId){

	document.getElementById(
	"rejectPopup"
	).style.display = "flex";

	document.getElementById(
	"rejectBillId"
	).value = billId;
	}

	function closeRejectPopup(){

	document.getElementById(
	"rejectPopup"
	).style.display = "none";
	}

</script>
<%

try{

Connection con =
DBConnection.getConnection();

PreparedStatement ps =
con.prepareStatement(

"SELECT * FROM support_tickets " +

"WHERE staff_id=? " +

"AND staff_response IS NOT NULL " +

"AND response_seen='NO' " +

"ORDER BY id DESC LIMIT 1"

);

ps.setInt(1, d.getId());

ResultSet rs =
ps.executeQuery();

if(rs.next()){
	
	
String responseMsg =
rs.getString("staff_response");

String status =
rs.getString("status");

int billId =
rs.getInt("bill_id");

%>

<div id="staffToast"

style="
position:fixed;
top:20px;
right:20px;

width:340px;

background:
linear-gradient(
135deg,
#0f172a,
#1e293b
);

border:
1px solid rgba(34,197,94,0.25);

padding:20px;
border-radius:20px;

box-shadow:
0 20px 40px rgba(0,0,0,0.35);

z-index:99999;

animation:slideIn 0.5s ease;
">

<h3 style="
color:#4ade80;
margin-bottom:12px;
font-size:20px;
">

&#128276; Staff Response

</h3>

<p style="
color:white;
line-height:1.7;
font-size:14px;
">

<%=responseMsg%>

</p>

<div style="
margin-top:15px;
display:flex;
justify-content:space-between;
align-items:center;
">

<span style="
color:#facc15;
font-size:13px;
font-weight:bold;
">

Order #<%=billId%>

</span>

<span style="
background:
rgba(59,130,246,0.15);

padding:6px 12px;
border-radius:20px;

font-size:12px;
color:#60a5fa;
font-weight:bold;
">

<%=status%>

</span>

</div>

</div>

<script>

setTimeout(function(){

let toast =
document.getElementById(
"staffToast"
);

if(toast){

toast.style.display = "none";

}

}, 6000);

</script>

<%

PreparedStatement updatePs =
con.prepareStatement(

"UPDATE support_tickets " +

"SET response_seen='YES' " +

"WHERE id=?"

);

updatePs.setInt(
1,
rs.getInt("id")
);

updatePs.executeUpdate();

updatePs.close();

%>

<%

}

rs.close();
ps.close();
con.close();

}catch(Exception e){

e.printStackTrace();
}

%>

<!-- 🔥 SLOTS POPUP MODAL (Add this inside your <body> tag) -->
<div id="slotsPopup" class="modal-overlay">
    <div class="modal-content" style="max-width: 600px; max-height: 80vh; overflow-y: auto;">
        <div style="display: flex; justify-content: space-between; align-items: center; margin-bottom: 20px;">
            <h2 style="color: #facc15;">📅 Book Delivery Slots</h2>
            <button onclick="closeSlots()" style="background: #ef4444; border: none; color: white; padding: 5px 10px; border-radius: 5px; cursor: pointer; font-weight: bold;">X</button>
        </div>
        
        <!-- Date Selector -->
        <div style="margin-bottom: 15px;">
            <label style="font-weight: bold; margin-right: 10px;">Select Date:</label>
            <input type="date" id="slotDate" onchange="loadSlots()" style="padding: 8px; border-radius: 6px; border: 1px solid #475569; background: #1e293b; color: white;">
        </div>

        <!-- ⚠️ This is where JavaScript dynamically injects slots -->
        <div id="slotsContainer" style="display: flex; flex-direction: column; gap: 10px;">
            <!-- Slots will appear here via JavaScript -->
        </div>
    </div>
</div>

<%

try{

Connection notifyCon =
DBConnection.getConnection();

PreparedStatement notifyPs =
notifyCon.prepareStatement(

"SELECT * FROM notifications " +

"WHERE user_id=? " +

"AND message LIKE '%New Order Assigned%' " +

"AND is_read=0 " +

"ORDER BY id DESC LIMIT 1"

);

notifyPs.setInt(
1,
d.getId()
);

ResultSet notifyRs =
notifyPs.executeQuery();

if(notifyRs.next()){

String orderMsg =
notifyRs.getString("message");

%>

<div id="assignToast"

style="
position:fixed;
top:20px;
right:20px;

width:340px;

background:
linear-gradient(
135deg,
#2563eb,
#1d4ed8
);

padding:20px;
border-radius:20px;

box-shadow:
0 20px 40px rgba(0,0,0,0.35);

z-index:99999;

animation:slideIn 0.5s ease;
">

<h3 style="
color:white;
margin-bottom:12px;
font-size:20px;
">

📦 New Order Assigned

</h3>

<p style="
color:#dbeafe;
line-height:1.7;
font-size:14px;
">

<%=orderMsg%>

</p>

</div>

<script>

setTimeout(function(){

let toast =

document.getElementById(
"assignToast"
);

if(toast){

toast.style.display = "none";

}

},6000);



</script>



<%

PreparedStatement updateNotify =
notifyCon.prepareStatement(

"UPDATE notifications " +

"SET is_read=1 " +

"WHERE id=?"

);

updateNotify.setInt(
1,
notifyRs.getInt("id")
);

updateNotify.executeUpdate();

updateNotify.close();

}

}catch(Exception e){

e.printStackTrace();

}

%>

<div id="notifyPanel"
class="notify-panel">

<div style="
display:flex;
justify-content:space-between;
align-items:center;
margin-bottom:15px;
">

<h3 style="
font-size:20px;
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
padding:8px 14px;
border-radius:10px;
cursor:pointer;
font-weight:bold;
">

Clear All

</button>

</div>

<%

try{

Connection con =
DBConnection.getConnection();

PreparedStatement ps =
con.prepareStatement(

"SELECT * FROM notifications " +

"WHERE user_id=? " +

"ORDER BY id DESC"

);

ps.setInt(1,d.getId());

ResultSet rs =
ps.executeQuery();

boolean found = false;

while(rs.next()){

found = true;

int nid =
rs.getInt("id");

String msg =
rs.getString("message");

%>

<div class="note">

<%=msg%>

<span

class="delete-note"

onclick="deleteNotification(<%=nid%>)">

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
<script>

function toggleNotifications(){

let panel =
document.getElementById(
"notifyPanel"
);

if(panel.style.display === "block"){

panel.style.display = "none";

}else{

panel.style.display = "block";

fetch(
"<%=request.getContextPath()%>/markDeliveryNotificationsRead"
)

.then(res => res.text())

.then(data => {

let badge =

document.querySelector(
".badge"
);

if(badge){

badge.style.display = "none";

}

});

}

}

/* DELETE SINGLE */

function deleteNotification(id){

fetch(

"<%=request.getContextPath()%>/DeleteDeliveryNotificationServlet?id=" + id

)

.then(res => res.text())

.then(data => {

console.log(data);

location.reload();

});

}

/* CLEAR ALL */

function clearAllNotifications(){

fetch(

"<%=request.getContextPath()%>/ClearDeliveryNotificationsServlet"

)

.then(res => res.text())

.then(data => {

console.log(data);

location.reload();

});

}

</script>
<div id="withdrawPopup"

style="
display:none;
position:fixed;
top:0;
left:0;
width:100%;
height:100%;
background:rgba(0,0,0,0.75);
justify-content:center;
align-items:center;
z-index:10000;
backdrop-filter:blur(8px);
">

<div style="
width:95%;
max-width:420px;

background:
linear-gradient(
135deg,
#0f172a,
#1e293b
);

padding:24px;
border-radius:22px;

border:
1px solid rgba(255,255,255,0.08);

box-shadow:
0 20px 50px rgba(0,0,0,0.45);
">

<h2 style="
color:#22c55e;
margin-bottom:18px;
font-size:26px;
">

💸 Withdraw Earnings

</h2>

<form
action="withdrawEarnings"
method="post">

<label style="
display:block;
margin-bottom:8px;
font-weight:bold;
color:white;
">

Enter Amount

</label>

<input

type="number"

name="amount"

required

placeholder="Enter withdrawal amount"

style="
width:100%;
padding:14px;

border:none;
border-radius:14px;

background:#1e293b;
color:white;

font-size:15px;
outline:none;

margin-bottom:20px;
">

<div style="
display:flex;
gap:10px;
">

<button
type="submit"

style="
flex:1;
padding:12px;

background:#22c55e;

border:none;
border-radius:12px;

color:white;
font-weight:bold;

cursor:pointer;
">

Withdraw

</button>

<button
type="button"
onclick="closeWithdrawPopup()"

style="
flex:1;
padding:12px;

background:#475569;

border:none;
border-radius:12px;

color:white;
font-weight:bold;

cursor:pointer;
">

Cancel

</button>

</div>

</form>

</div>

</div>
</body>
</html>