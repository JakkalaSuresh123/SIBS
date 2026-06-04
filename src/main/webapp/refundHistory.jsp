<%@ page import="com.sibs.dao.*,com.sibs.model.*,java.util.*" %>

<%
BillDAO dao = new BillDAO();
List<Bill> list = dao.getRefundedOrders();
%>

<h2>Refund History</h2>

<table border="1" cellpadding="10">

<tr>
<th>Order ID</th>
<th>Amount</th>
<th>Payment ID</th>
<th>Date</th>
</tr>

<% for(Bill b:list){ %>

<tr>
<td>#<%=b.getBillId()%></td>
<td>₹ <%=String.format("%.2f", b.getTotalAmount())%></td>
<td><%=b.getPaymentId()%></td>
<td><%=b.getBillDate()%></td>
</tr>

<% } %>

</table>