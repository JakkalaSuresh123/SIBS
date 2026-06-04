<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.util.*" %>
<%@ page import="java.text.SimpleDateFormat" %>
<%@ page import="com.sibs.dao.BillDAO" %>
<%@ page import="com.sibs.dao.DeliveryBoyDAO" %>
<%@ page import="com.sibs.model.*" %>

<%
BillDAO dao = new BillDAO();
DeliveryBoyDAO dbdao = new DeliveryBoyDAO();

String dateParam = request.getParameter("billDate");

List<Bill> list = null;

if(dateParam != null && !dateParam.isEmpty()){
    java.sql.Date selectedDate = java.sql.Date.valueOf(dateParam);
    list = dao.getBillsByDate(selectedDate);
}else{
    list = dao.getAllBills();
}

List<DeliveryBoy> boys = dbdao.getAllDeliveryBoys(); 

SimpleDateFormat sdf = new SimpleDateFormat("dd-MM-yyyy HH:mm");
%>

<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>Billing Dashboard</title>

<style>
*{margin:0;padding:0;box-sizing:border-box;font-family:'Segoe UI';}
body{background:#f1f5f9;padding:30px;}
.header{display:flex;justify-content:space-between;margin-bottom:20px;}
.title{font-size:26px;font-weight:600;}
.back a{background:#4f46e5;color:white;padding:10px 18px;border-radius:8px;text-decoration:none;}
.card{background:white;padding:20px;border-radius:12px;box-shadow:0 8px 25px rgba(0,0,0,0.1);}
table{width:100%;border-collapse:collapse;}
th{background:#4f46e5;color:white;padding:12px;}
td{padding:12px;text-align:center;}
tr:nth-child(even){background:#f8fafc;}
tr:hover{background:#e0f2fe;}
.amount{color:#16a34a;font-weight:bold;}
.view-btn{background:#22c55e;color:white;padding:6px 12px;border-radius:6px;text-decoration:none;}
.assign-btn{background:#3b82f6;color:white;padding:5px 10px;border:none;border-radius:6px;cursor:pointer;margin-top:5px;}
select{padding:5px;border-radius:6px;}
.status{padding:5px 10px;border-radius:20px;color:white;font-size:12px;}
.status.placed{ background:#22c55e; }
.status.confirmed{ background:#6366f1; }
.status.assigned{ background:#3b82f6; }
.status.delivered{ background:#06b6d4; }
.status.pending{ background:#f59e0b; }
.status.failed{ background:#dc2626; }
.status.cancelled{ background:#ef4444; }
.status.refunded{ background:#16a34a; }
.empty{text-align:center;padding:20px;color:#64748b;}
.status.rejected{

background:#b91c1c;

color:white;

font-weight:bold;

box-shadow:
0 0 10px rgba(185,28,28,0.4);

}
.status.rejected{

background:
linear-gradient(135deg,#ef4444,#991b1b);

color:white;

font-weight:bold;

padding:6px 12px;

border-radius:20px;

box-shadow:
0 4px 12px rgba(239,68,68,0.35);

}
</style>

<script>
function validateSelection(btn){
    var form = btn.closest("form");
    var select = form.querySelector("select[name='deliveryBoyId']");
    if(select.value === ""){
        alert("❌ Please select ONLINE delivery boy");
        return false;
    }
    return true;
}

let socket = null;

function connectSupportSocket(){

    const proto =

    location.protocol === "https:"

    ? "wss:"

    : "ws:";

    socket = new WebSocket(

    proto +

    "//" +

    location.host +

    "/billing_system/supportChat?role=STAFF"

    );

    socket.onopen = ()=>{

        console.log(
        "STAFF BILL WS CONNECTED"
        );
    };

    socket.onerror = (e)=>{

        console.error(e);
    };
}

connectSupportSocket();

function sendCustomerUpdate(

orderId,
message

){

    if(

    !socket

    ||

    socket.readyState
    !== WebSocket.OPEN

    ){

        return;
    }

    socket.send(

    JSON.stringify({

        order_id : String(orderId),

        sender   : "SYSTEM",

        message  : message

    })

    );
}


</script>

<body>

<div class="header">
<div class="title">&#128230; Billing Dashboard</div>
<div class="back">
<a href="staffDashboard.jsp">&#8592; Back</a>
</div>
</div>

<div class="card">

<table>

<tr>
<th>ID</th>
<th>Customer</th>
<th>Amount</th>
<th>Date</th>
<th>Status</th>
<th>Action</th>
<th>Assign Delivery</th>
</tr>

<%
if(list!=null && !list.isEmpty()){

for(Bill b:list){

String status = (b.getStatus()!=null)?b.getStatus().toLowerCase():"placed";
boolean isAssigned = b.getDeliveryBoyId() > 0;

DeliveryBoy assignedBoy = null;
if(isAssigned){
    for(DeliveryBoy d : boys){
        if(d.getId() == b.getDeliveryBoyId()){
            assignedBoy = d;
            break;
        }
    }
}

/* 🔥 NEW LOGIC (ONLY ADDITION) */
boolean hasOnline = false;

for(DeliveryBoy d:boys){

    DeliveryBoy latest =
    dbdao.getDeliveryBoyById(
    d.getId());

    double settled =
    dbdao.getTotalSettledAmount(
    d.getId());

    double collected =
    dbdao.getTotalCashCollected(
    d.getId());
    double pending =
    		Math.round((collected - settled) * 100.0) / 100.0;

    		boolean hasSlot =
    		dbdao.hasActiveSlot(
    		latest.getId()
    		);

    		if("ONLINE".equalsIgnoreCase(
    		latest.getAvailabilityStatus())
    		&& hasSlot
    		&& pending < 5){
    		    hasOnline = true;
    		    break;
    		}
}
%>

<tr>

<td>#<%=b.getBillId()%></td>
<td><%=b.getCustomerId()%></td>

<td class="amount">
&#8377; <%=String.format("%.2f",b.getTotalAmount())%>
</td>

<td>
<%= b.getBillDate()!=null ? sdf.format(b.getBillDate()) : "-" %>
</td>

<td>
<span class="status <%=status%>">
<%=status.toUpperCase()%>
</span>
</td>

<td>
<a href="viewBill.jsp?billId=<%=b.getBillId()%>" class="view-btn">View</a>
</td>

<td>

<%

boolean showRefund =

status.equals("cancelled")

&& !"FAILED".equalsIgnoreCase(
       b.getCancelType()
   )

&& b.getPaymentMethod()!=null

&& (
b.getPaymentMethod().equalsIgnoreCase("ONLINE")
||
b.getPaymentMethod().equalsIgnoreCase("RAZORPAY")
||
b.getPaymentMethod().equalsIgnoreCase("UPI")
||
b.getPaymentMethod().equalsIgnoreCase("CARD")
)

&& !"REFUNDED".equalsIgnoreCase(
       b.getStatus()
   );

if(showRefund){

%>

<a href="refundPage.jsp?billId=<%=b.getBillId()%>"
style="
background:#16a34a;
color:white;
padding:8px 14px;
border-radius:8px;
text-decoration:none;
font-weight:bold;
">
💸 Refund
</a>



<%

}else if(status.equals("failed")){

%>

<form action="cancelFailedOrder"
      method="post"
      onsubmit="return confirm('Cancel this failed order?');">

<input type="hidden"
       name="billId"
       value="<%=b.getBillId()%>">

<button type="submit"
style="
background:#ef4444;
color:white;
border:none;
padding:8px 14px;
border-radius:8px;
cursor:pointer;
font-weight:bold;
">

❌ Cancel

</button>

</form>

<%

}else if(!isAssigned
&& !status.equals("cancelled")
&& !status.equals("refunded")
&& !status.equals("delivered")){

%>

<form action="assignDelivery" method="post">

<input type="hidden"
name="billId"
value="<%=b.getBillId()%>">

<select name="deliveryBoyId"
<%= hasOnline ? "required" : "disabled" %>>

<option value="">
Select Delivery Boy
</option>

<%
for(DeliveryBoy d:boys){

DeliveryBoy latest =
dbdao.getDeliveryBoyById(
d.getId());

String availability =
latest.getAvailabilityStatus();

boolean hasSlot =
dbdao.hasActiveSlot(
latest.getId()
);

double settled =
dbdao.getTotalSettledAmount(
latest.getId());

double collected =
dbdao.getTotalCashCollected(
latest.getId());

double pending =
Math.round((collected - settled) * 100.0) / 100.0;

boolean isOnline =

"ONLINE".equalsIgnoreCase(
availability)

&& hasSlot

&& pending < 5;
%>

<%
System.out.println(
latest.getName()
+ " | Availability="
+ availability
+ " | Slot="
+ hasSlot
+ " | Collected="
+ collected
+ " | Settled="
+ settled
+ " | Pending="
+ pending
+ " | isOnline="
+ isOnline
);
%>

<option
value="<%=latest.getId()%>"

<%= !isOnline ? "disabled" : "" %>>

<%= isOnline ? "🟢"

: "BREAK".equalsIgnoreCase(
availability)

? "☕"

: "🔴"
%>

<%=latest.getName()%>

(<%=availability%>)

</option>

<% } %>

</select>

<br>

<button
type="submit"
class="assign-btn"

<%= !hasOnline

? "disabled style='background:gray;cursor:not-allowed;'"

: ""

%>

onclick="return validateSelection(this)">

Assign

</button>

</form>

<%

}else{

if(assignedBoy != null){

DeliveryBoy latestAssigned =
dbdao.getDeliveryBoyById(
assignedBoy.getId());

String assignStatus =
latestAssigned
.getAvailabilityStatus();

%>

<span style="
font-weight:bold;
color:#16a34a;
">

🚚

<%=latestAssigned.getName()%>

(

<%=assignStatus%>

)

</span>

<%

}else{

%>

<span style="color:gray;">
Assigned
</span>

<%
}
}
%>

</td>
</tr>

<%
}
}else{
%>

<tr>
<td colspan="7" class="empty">No Bills Found</td>
</tr>

<%
}
%>

</table>

</div>

</body>
</html>