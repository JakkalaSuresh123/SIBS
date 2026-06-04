<%@ page import="com.sibs.dao.BillDAO" %>
<%@ page import="com.sibs.model.Bill" %>

<%
int billId = Integer.parseInt(request.getParameter("billId"));

BillDAO dao = new BillDAO();
Bill bill = dao.getBillById(billId);

if(bill == null){
    out.println("Invalid Bill");
    return;
}

double amount = bill.getTotalAmount();
%>

<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>Retry Payment</title>

<script src="https://checkout.razorpay.com/v1/checkout.js"></script>

<style>
body{
    display:flex;
    justify-content:center;
    align-items:center;
    height:100vh;
    font-family:Segoe UI;
    background:#f1f5f9;
}

.box{
    background:white;
    padding:30px;
    border-radius:12px;
    text-align:center;
    box-shadow:0 5px 20px rgba(0,0,0,0.1);
}

button{
    background:#22c55e;
    color:white;
    border:none;
    padding:10px 20px;
    border-radius:6px;
    cursor:pointer;
}
</style>

</head>

<body>

<div class="box">
<h2>Retry Payment</h2>
<p>Amount: &#8377; <%=amount%></p>

<button onclick="payNow()">Pay Now</button>
</div>

<script>

function payNow(){

var options = {
    "key": "rzp_test_SfgJ4HJXuXDWqy",   // 🔥 replace with your key
    "amount": "<%= (int)(amount * 100) %>",
    "currency": "INR",
    "name": "SIBS Store",
    "description": "Retry Payment",

    "handler": function (response){

        alert("Payment Successful ✅");

        // redirect to servlet
        window.location.href =
        "paymentSuccess?billId=<%=billId%>&paymentId=" +
        response.razorpay_payment_id;
    }
};

var rzp = new Razorpay(options);
rzp.open();

}

</script>

</body>
</html>