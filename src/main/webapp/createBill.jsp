<%@ page import="java.util.*" %>
<%@ page import="com.sibs.model.Cart" %>
<%@ page import="com.sibs.dao.ProductDAO" %>
<%@ page import="com.sibs.model.Product" %>
<%@ page import="com.sibs.dao.CartDAO" %>
<%@ page import="com.sibs.model.Customer" %>
<%@ page import="com.sibs.dao.AddressDAO" %>
<%@ page import="com.sibs.model.Address" %>


<%
Customer customer = (Customer)session.getAttribute("customer");

if(customer == null){
    response.sendRedirect("login.jsp");
    return;
}



CartDAO cartDAO = new CartDAO();
List<Cart> cartList = cartDAO.getCart(customer.getCustomerId());

if(cartList != null){
    System.out.println("Cart Size: " + cartList.size());
} // 🔥 debug

if(cartList == null || cartList.isEmpty()){
%>

<h2 style="text-align:center;color:red;">🛒 Cart is empty</h2>
<div style="text-align:center;margin-top:20px;">
    <a href="customerDashboard.jsp">
        <button style="padding:10px 20px;">Go Shopping</button>
    </a>
</div>

<%
    return;
}



ProductDAO dao = new ProductDAO();
AddressDAO addressDAO = new AddressDAO();
List<Address> addresses = addressDAO.getAddressesByCustomer(customer.getCustomerId());

double subtotal=0,totalDiscount=0,totalTax=0,grandTotal=0;
%>

<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>Checkout</title>

<style>
*{margin:0;padding:0;box-sizing:border-box;font-family:Segoe UI;}
body{background:#f5f7fa;padding:25px;}
.container{display:flex;gap:20px;max-width:1200px;margin:auto;}
.left{flex:2;}
.right{flex:2;}
.card{background:white;border-radius:10px;margin-bottom:20px;
box-shadow:0 4px 12px rgba(0,0,0,0.08);}
.card-header{padding:12px;color:white;font-weight:600;}
.address-head{background:#2563eb;}
.order-head{background:#059669;}
.price-head{background:#ea580c;}
.payment-head{background:#7c3aed;}
.card-body{padding:15px;}
.address-card{
padding:15px;
border:1px solid #e5e7eb;
border-radius:12px;
margin-bottom:12px;
background:#ffffff;
transition:0.3s;
cursor:pointer;
}

.address-card:hover{
border-color:#2563eb;
box-shadow:0 4px 12px rgba(37,99,235,0.15);
}

.product{display:flex;align-items:center;gap:10px;
border-top:1px solid #eee;padding-top:10px;margin-top:10px;}

.product img{
  width:60px;
  height:60px;
  border-radius:6px;
  object-fit:cover;
}

.summary-row{display:flex;justify-content:space-between;margin-bottom:10px;}
.total{font-weight:700;}

.btn{background:#2563eb;color:white;padding:10px;border:none;border-radius:6px;width:100%;cursor:pointer;}
.add-btn{background:#16a34a;margin-bottom:10px;}
</style>

<script>
function toggleAddress(){
    var x=document.getElementById("newAddress");
    x.style.display=(x.style.display==="none")?"block":"none";
}
</script>

</head>

<body>

<form id="orderForm" action="paymentSuccess" method="post">
<input type="hidden" name="type" value="<%=request.getParameter("type")%>">
<input type="hidden" name="customerId" value="<%=customer.getCustomerId()%>">
<input type="hidden" id="payment_id" name="razorpay_payment_id">
<input type="hidden" name="paymentMethod" id="paymentMethod">
<input type="hidden" name="paymentStatus" id="paymentStatus">
<input type="hidden"
       name="deliveryAddress"
       id="deliveryAddress">
<div class="container">

<!-- LEFT -->
<div class="left">

<div class="card">
<div class="card-header address-head">Delivery Address</div>
<div class="card-body">

<!-- ADD NEW ADDRESS BUTTON -->
<button type="button" class="btn add-btn" onclick="toggleAddress()">+ Add New Address</button>

<!-- NEW ADDRESS FORM -->
<div id="newAddress"
style="
display:none;
margin-top:15px;
padding:20px;
background:#f8fafc;
border:2px dashed #16a34a;
border-radius:12px;
">

<input type="radio"
name="selectedAddress"
id="newAddrRadio"
value=""
style="margin-bottom:15px;">

<div style="
display:grid;
grid-template-columns:1fr 1fr;
gap:12px;
">

<input type="text"
id="name"
placeholder="&#128100; Full Name"
oninput="setNewAddress()"
style="
padding:12px;
border:1px solid #d1d5db;
border-radius:8px;
width:100%;
">

<input type="text"
id="phone"
placeholder="&#128241; Phone Number"
oninput="setNewAddress()"
style="
padding:12px;
border:1px solid #d1d5db;
border-radius:8px;
width:100%;
">

<input type="text"
id="city"
placeholder="&#127961; City"
oninput="setNewAddress()"
style="
padding:12px;
border:1px solid #d1d5db;
border-radius:8px;
width:100%;
">

<input type="text"
id="address"
placeholder="&#128205; Full Address"
oninput="setNewAddress()"
style="
padding:12px;
border:1px solid #d1d5db;
border-radius:8px;
width:100%;
grid-column:1/3;
">

</div>

<p style="
margin-top:10px;
font-size:13px;
color:#64748b;
">
&#9989; This address will be used for your current order
</p>

</div>

<%
for(Address a:addresses){
%>

<div class="address-card">
<input type="radio" name="selectedAddress" required
value="<%=a.getAddress()+", "+a.getCity()+", "+a.getPincode()%>">

<b><%=a.getName()%></b><br>
<%=a.getAddress()%>, <%=a.getCity()%><br>
Phone: <%=a.getPhone()%>
</div>

<% } %>

</div>
</div>

<div class="card">
<div class="card-header payment-head">Payment</div>
<div class="card-body">

<button type="button" id="payBtn" class="btn">Pay Online</button><br><br>

<button type="button" id="codBtn" class="btn" style="background:#16a34a;">
Cash on Delivery
</button>

</div>
</div>

</div>

<!-- RIGHT -->
<div class="right">

<!-- ORDER SUMMARY -->
<div class="card">
<div class="card-header order-head">Order Summary</div>
<div class="card-body">

<%
for(Cart c:cartList){

Product p=dao.getProductById(c.getProductId());

double sub=c.getPrice()*c.getQuantity();
double dis=(sub*p.getDiscount())/100;
double tax=(sub-dis)*p.getGst()/100;
double total=sub-dis+tax;

subtotal+=sub;
totalDiscount+=dis;
totalTax+=tax;
grandTotal+=total;
%>

<div class="product">

<!-- IMAGE FIX -->
<img src="<%=request.getContextPath()%>/images/<%=p.getImage()%>">

<div>
<b><%=c.getProductName()%></b><br>
Qty: <%=c.getQuantity()%>
</div>

<div>
&#8377; <%=String.format("%.2f", total)%>
</div>

</div>

<% } %>

</div>
</div>

<!-- PRICE DETAILS -->
<div class="card">
<div class="card-header price-head">Price Details</div>
<div class="card-body">

<div class="summary-row">
<span>Subtotal</span>
<span>&#8377; <%=String.format("%.2f", subtotal)%></span>
</div>

<div class="summary-row">
<span>Discount</span>
<span style="color:red;">- &#8377; <%=String.format("%.2f", totalDiscount)%></span>
</div>

<div class="summary-row">
<span>GST</span>
<span>&#8377; <%=String.format("%.2f", totalTax)%></span>
</div>

<hr>

<div class="summary-row total">
<span>Grand Total</span>
<span>&#8377; <%=String.format("%.2f", grandTotal)%></span>
</div>

<input type="hidden" name="subtotal" value="<%=subtotal%>">
<input type="hidden" name="tax" value="<%=totalTax%>">
<input type="hidden" name="total" value="<%=grandTotal%>">
<input type="hidden" id="totalAmount" value="<%= (int)Math.round(grandTotal) %>">

</div>
</div>

</div>

</div>
</form>

<script src="https://checkout.razorpay.com/v1/checkout.js"></script>

<script>
// RAZORPAY START
function startPayment(){

    let amount = document.getElementById("totalAmount").value;

    fetch("<%=request.getContextPath()%>/createOrder", {
        method: "POST",
        headers: {"Content-Type": "application/x-www-form-urlencoded"},
        body: "amount=" + amount
    })
    .then(res => res.json())
    .then(order => {

        var paymentDone = false;

        var rzp = new Razorpay({
            key: "rzp_test_SfgJ4HJXuXDWqy",
            amount: order.amount,
            currency: "INR",
            name: "SIBS Store",
            order_id: order.id,

            handler: function (response) {

                paymentDone = true;

                document.getElementById("paymentMethod").value = "ONLINE";
                document.getElementById("paymentStatus").value = "SUCCESS";
                document.getElementById("payment_id").value = response.razorpay_payment_id;

                document.getElementById("orderForm").submit();
            },

            modal: {
                ondismiss: function () {
                    if(!paymentDone){
                        document.getElementById("paymentMethod").value = "ONLINE";
                        document.getElementById("paymentStatus").value = "FAILED";
                        document.getElementById("orderForm").submit();
                    }
                }
            }
        });

        // PAYMENT FAILED
        rzp.on('payment.failed', function () {

            if(!paymentDone){
                paymentDone = true;

                document.getElementById("paymentMethod").value = "ONLINE";
                document.getElementById("paymentStatus").value = "FAILED";

                if(validateAddress()){

                	document.getElementById("orderForm").submit();

                	}
            }
        });

        rzp.open();
    });
}

// PAY ONLINE BUTTON
document.getElementById("payBtn").onclick = startPayment;

// COD BUTTON
document.getElementById("codBtn").onclick = function () {
    document.getElementById("paymentMethod").value = "COD";
    document.getElementById("paymentStatus").value = "COD";
    document.getElementById("payment_id").value = "COD";
    if(validateAddress()){

    	document.getElementById("orderForm").submit();

    	}
};
</script>
<script>
function setNewAddress(){

    let name =
    document.getElementById("name").value.trim();

    let address =
    document.getElementById("address").value.trim();

    let city =
    document.getElementById("city").value.trim();

    let phone =
    document.getElementById("phone").value.trim();

    if(name && address && city && phone){

        let full =

        name + ", " +
        address + ", " +
        city + ", " +
        phone;

        let radio =
        document.getElementById(
        "newAddrRadio"
        );

        radio.value = full;
        radio.checked = true;

        document.getElementById(
        "deliveryAddress"
        ).value = full;
    }
}

function validateAddress(){

    let selected = document.querySelector(
    'input[name="selectedAddress"]:checked'
    );

    if(!selected){

        alert(
        "Please select delivery address"
        );

        return false;
    }

    return true;
}
</script>


</body>
</html>