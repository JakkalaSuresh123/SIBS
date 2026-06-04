<%@ page import="java.util.*" %>

<%
Map<String, Integer> map = (Map<String, Integer>) request.getAttribute("map");

// SAFE extraction
int delivered = 0;
int cancelled = 0;
int failed = 0;
int refunded = 0;

if(map != null){
    for(String key : map.keySet()){
        if(key.equalsIgnoreCase("Delivered")){
            delivered = map.get(key);
        }else if(key.equalsIgnoreCase("Cancelled")){
            cancelled = map.get(key);
        }else if(key.equalsIgnoreCase("Failed")){
            failed = map.get(key);
        }else if(key.equalsIgnoreCase("Refunded")){
            refunded = map.get(key);
        }
    }
}
%>

<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>SIBS Order Summary</title>

<script src="https://cdn.jsdelivr.net/npm/chart.js"></script>

<style>

/* ===== BODY ===== */
body{
    margin:0;
    font-family:Segoe UI;
    background:linear-gradient(135deg,#020617,#000000,#0a0f1f);
    color:white;
}

/* ===== HEADER ===== */
h2{
    text-align:center;
    color:#ffd700;
    margin:20px 0;
}

/* ===== MAIN LAYOUT ===== */
.wrapper{
    display:flex;
    justify-content:space-between;
    align-items:flex-start;
    padding:20px 40px;
    gap:30px;
}

/* ===== LEFT CARD ===== */
.card{
    flex:1;
    background:#1e293b;
    padding:25px;
    border-radius:12px;
}

/* ===== RIGHT GRAPH ===== */
.graph-box{
    width:350px;
    background:rgba(0,0,0,0.85);
    border-radius:16px;
    padding:15px;
    box-shadow:0 10px 30px rgba(0,0,0,0.6);
    border:1px solid rgba(255,215,0,0.3);
}

.graph-box h4{
    text-align:center;
    color:#ffd700;
    margin-bottom:10px;
}

/* ===== STATS ===== */
.stats{
    display:flex;
    justify-content:space-around;
    margin-top:20px;
    flex-wrap:wrap;
    gap:10px;
}

.box{
    padding:12px;
    border-radius:10px;
    width:45%;
    text-align:center;
}

.delivered{background:#22c55e;}
.cancelled{background:#ef4444;}
.failed{background:#f59e0b;}
.refunded{background:#3b82f6;}

/* ===== RESPONSIVE ===== */
@media(max-width:900px){
    .wrapper{
        flex-direction:column;
    }
    .graph-box{
        width:100%;
    }
}

</style>

</head>

<body>

<h2>&#128202; SIBS Order Summary</h2>

<div class="wrapper">

    <!-- LEFT SIDE -->
    <div class="card">

        <h3>Main Overview</h3>

        <div class="stats">

            <div class="box delivered">
                <h4>Delivered</h4>
                <h2><%=delivered%></h2>
            </div>

            <div class="box cancelled">
                <h4>Cancelled</h4>
                <h2><%=cancelled%></h2>
            </div>

            <div class="box failed">
                <h4>Failed</h4>
                <h2><%=failed%></h2>
            </div>

            <div class="box refunded">
                <h4>Refunded</h4>
                <h2><%=refunded%></h2>
            </div>

        </div>

    </div>

    <!-- RIGHT SIDE GRAPH -->
    <div class="graph-box">

        <h4>&#128202; Analytics</h4>

        <canvas id="chart"></canvas>

    </div>

</div>

<script>

const delivered = <%=delivered%>;
const cancelled = <%=cancelled%>;
const failed = <%=failed%>;
const refunded = <%=refunded%>;

const total = delivered + cancelled + failed + refunded;

function percent(val){
    return total > 0 ? ((val/total)*100).toFixed(1) : 0;
}

new Chart(document.getElementById("chart"), {
    type: 'doughnut',
    data: {
        labels: [
            'Delivered (' + percent(delivered) + '%)',
            'Cancelled (' + percent(cancelled) + '%)',
            'Failed (' + percent(failed) + '%)',
            'Refunded (' + percent(refunded) + '%)'
        ],
        datasets: [{
            data: [delivered, cancelled, failed, refunded],
            backgroundColor: [
                '#22c55e',
                '#ef4444',
                '#f59e0b',
                '#3b82f6'
            ],
            borderWidth: 2
        }]
    },
    options:{
        cutout: '65%',
        plugins:{
            legend:{
                labels:{
                    color:'white',
                    font:{size:13}
                }
            },
            tooltip:{
                callbacks:{
                    label: function(context){
                        let value = context.raw;
                        let pct = percent(value);
                        return value + " orders (" + pct + "%)";
                    }
                }
            }
        },
        animation:{
            animateScale:true,
            animateRotate:true
        }
    }
});

</script>

</body>
</html>