<%@ page import="java.sql.*" %>
<%@ page import="com.sibs.util.DBConnection" %>

<!DOCTYPE html>
<html>

<head>

<meta charset="UTF-8">

<title>
Update Ticket Action
</title>

<link href="
https://fonts.googleapis.com/css2?family=Poppins:wght@300;400;500;600;700;800&display=swap
"

rel="stylesheet">

<style>

*{
margin:0;
padding:0;
box-sizing:border-box;
font-family:'Poppins',sans-serif;
}

body{

height:100vh;

display:flex;
justify-content:center;
align-items:center;

background:

linear-gradient(
135deg,
#0f172a,
#111827,
#1e293b
);

overflow:hidden;
}

/* BACKGROUND GLOW */

body::before{

content:"";

position:absolute;

width:420px;
height:420px;

background:
rgba(59,130,246,0.18);

border-radius:50%;

top:-120px;
right:-120px;

filter:blur(120px);
}

body::after{

content:"";

position:absolute;

width:350px;
height:350px;

background:
rgba(239,68,68,0.18);

border-radius:50%;

bottom:-100px;
left:-100px;

filter:blur(120px);
}

/* CARD */

.card{

position:relative;
z-index:10;

width:90%;
max-width:520px;

padding:40px;

border-radius:32px;

background:
rgba(255,255,255,0.08);

backdrop-filter:blur(20px);

border:
1px solid rgba(255,255,255,0.08);

box-shadow:
0 20px 50px rgba(0,0,0,0.4);

text-align:center;

animation:fadeIn 0.6s ease;
}

@keyframes fadeIn{

from{
opacity:0;
transform:translateY(30px);
}

to{
opacity:1;
transform:translateY(0);
}

}

.icon{

font-size:90px;
margin-bottom:20px;
}

.title{

font-size:34px;
font-weight:800;
color:white;

margin-bottom:12px;
}

.sub{

font-size:15px;
line-height:1.8;
color:#cbd5e1;

margin-bottom:28px;
}

.statusBox{

padding:18px;
border-radius:20px;

font-size:18px;
font-weight:700;

margin-bottom:25px;

color:white;
}

.success{

background:
linear-gradient(
135deg,
#22c55e,
#16a34a
);
}

.warning{

background:
linear-gradient(
135deg,
#f59e0b,
#d97706
);
}

.danger{

background:
linear-gradient(
135deg,
#ef4444,
#dc2626
);
}

.blue{

background:
linear-gradient(
135deg,
#3b82f6,
#2563eb
);
}

.btn{

display:inline-block;

padding:15px 30px;

border-radius:16px;

background:
linear-gradient(
135deg,
#2563eb,
#1d4ed8
);

color:white;
font-size:16px;
font-weight:700;

text-decoration:none;

transition:0.3s;
}

.btn:hover{

transform:translateY(-5px);

box-shadow:
0 12px 25px rgba(37,99,235,0.35);
}

</style>

</head>

<body>

<div class="card">

<%

String idStr =
request.getParameter("id");

String action =
request.getParameter("action");

String status = "";
String icon = "🚨";
String cssClass = "blue";
String msg = "";

boolean updated = false;

if(idStr != null && action != null){

    try{

        int id =
        Integer.parseInt(idStr);

        Connection con =
        DBConnection.getConnection();

        if(action.equals("CANCEL_ORDER")){

            status = "CANCELLED";
            icon =  "&#10060;";
            cssClass = "danger";

            msg =
            "Order has been cancelled successfully.";

        }else if(action.equals("RETURN_ORDER")){

            status = "RETURN_ORDER";
            icon = "&#8617;";
            cssClass = "warning";

            msg =
            "Return request sent to delivery boy.";

        }else if(action.equals("REASSIGN_ORDER")){

            status = "REASSIGNED";
            icon = "&#128260;";
            cssClass = "blue";

            msg =
            "Order reassigned successfully.";
        }

        PreparedStatement ps =
        con.prepareStatement(

        "UPDATE support_tickets " +

        "SET status=? " +

        "WHERE id=?"

        );

        ps.setString(1, status);

        ps.setInt(2, id);

        int i =
        ps.executeUpdate();

        if(i > 0){

            updated = true;
        }

        ps.close();
        con.close();

    }catch(Exception e){

        e.printStackTrace();
    }
}

if(updated){

%>

<div class="icon">
<%=icon%>
</div>

<div class="title">
Action Updated
</div>

<div class="sub">
Support ticket status updated successfully.
</div>

<div class="statusBox <%=cssClass%>">

<%=msg%>

</div>

<a href="staffDashboard.jsp"
class="btn">

&#11013; Back To Dashboard

</a>

<%

}else{

%>

<div class="icon">
⚠
</div>

<div class="title">
Update Failed
</div>

<div class="sub">

Unable to update ticket action.

</div>

<div class="statusBox danger">

Something went wrong.

</div>

<a href="staffDashboard.jsp"
class="btn">

&#11013; Back To Dashboard

</a>

<%

}

%>

</div>

</body>

</html>