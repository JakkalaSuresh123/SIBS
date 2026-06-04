<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*, java.util.*" %>
<%@ page import="com.sibs.util.DBConnection" %>

<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>SIBS | Visual Reports</title>
    <script src="https://cdn.jsdelivr.net/npm/chart.js"></script>
    <style>
        :root {
            --text-main: #2d3748;
            --text-muted: #718096;
        }

        * { margin:0; padding:0; box-sizing:border-box; font-family: 'Inter', sans-serif; }
        
        body { 
            background-color: #f4f7f9; 
            color: var(--text-main);
            padding: 30px;
        }

        .container { max-width: 1400px; margin: 0 auto; }

        /* Header */
        .header {
            margin-bottom: 30px;
            display: flex; justify-content: space-between; align-items: center;
        }

        /* Grid System */
        .report-grid { display: grid; grid-template-columns: repeat(2, 1fr); gap: 25px; }

        /* Different Backgrounds for Each Card */
        .card {
            border-radius: 25px; padding: 30px;
            box-shadow: 0 10px 30px rgba(0,0,0,0.05);
            border: 1px solid rgba(255,255,255,0.3);
            transition: 0.3s;
        }
        .card:hover { transform: translateY(-5px); }
        .card h3 { font-size: 15px; margin-bottom: 20px; font-weight: 700; color: #1a202c; opacity: 0.8; }

        /* Specific Card Backgrounds */
        .sales-bg { background: linear-gradient(135deg, #e0f2f1 0%, #ffffff 100%); border-left: 8px solid #00bfa5; }
        .att-bg { background: linear-gradient(135deg, #fff9db 0%, #ffffff 100%); border-left: 8px solid #fab005; }
        .stock-bg { background: linear-gradient(135deg, #fff5f5 0%, #ffffff 100%); border-left: 8px solid #ff6b6b; }
        .del-bg { background: linear-gradient(135deg, #eef2ff 0%, #ffffff 100%); border-left: 8px solid #4c6ef5; }

        /* Table Style */
        .styled-table { width: 100%; border-collapse: collapse; margin-top: 10px; }
        .styled-table th { text-align: left; padding: 12px; font-size: 12px; border-bottom: 1px solid rgba(0,0,0,0.05); }
        .styled-table td { padding: 12px; font-size: 14px; border-bottom: 1px solid rgba(0,0,0,0.03); }

        .btn-back {
            text-decoration: none; background: #1a202c; color: white;
            padding: 10px 20px; border-radius: 12px; font-size: 14px;
        }

        canvas { width: 100% !important; max-height: 250px; }
    </style>
</head>
<body>

<div class="container">
    <div class="header">
        <h1>System <span style="color: #4c6ef5;">Visualizer</span></h1>
        <a href="dashboard" class="btn-back">Dashboard Overview</a>
    </div>

    <div class="report-grid">
        
        <!-- 1. SALES - Teal/Green Theme -->
        <div class="card sales-bg">
            <h3>📈 REVENUE TREND</h3>
            <canvas id="salesChart"></canvas>
            <%
                StringBuilder sDates = new StringBuilder(); StringBuilder sAmounts = new StringBuilder();
                try (Connection con = DBConnection.getConnection()) {
                    String sql = "SELECT DATE(bill_date) as d, SUM(total_amount) as t FROM bills WHERE bill_date >= DATE_SUB(CURDATE(), INTERVAL 7 DAY) GROUP BY d ORDER BY d ASC";
                    ResultSet rs = con.createStatement().executeQuery(sql);
                    while(rs.next()) {
                        sDates.append("'").append(rs.getDate("d")).append("',");
                        sAmounts.append(rs.getDouble("t")).append(",");
                    }
                } catch(Exception e) {}
            %>
        </div>

        <!-- 2. ATTENDANCE - Amber/Yellow Theme -->
        <div class="card att-bg">
            <h3>👥 STAFF AVAILABILITY</h3>
            <canvas id="attChart"></canvas>
            <%
                int f=0, h=0, a=0;
                try (Connection con = DBConnection.getConnection()) {
                    String sql = "SELECT attendance_status, COUNT(*) as c FROM staff_attendance GROUP BY attendance_status";
                    ResultSet rs = con.createStatement().executeQuery(sql);
                    while(rs.next()) {
                        String s = rs.getString("attendance_status");
                        if("FULL_DAY".equals(s)) f = rs.getInt("c");
                        else if("HALF_DAY".equals(s)) h = rs.getInt("c");
                        else if("ABSENT".equals(s)) a = rs.getInt("c");
                    }
                } catch(Exception e) {}
            %>
        </div>

        <!-- 3. STOCK - Rose/Red Theme -->
        <div class="card stock-bg">
            <h3>⚠️ INVENTORY ALERTS</h3>
            <table class="styled-table">
                <thead>
                    <tr><th>Item</th><th>Category</th><th>Qty</th></tr>
                </thead>
                <tbody>
                    <%
                        try (Connection con = DBConnection.getConnection()) {
                            String sql = "SELECT product_name, category, quantity FROM products WHERE quantity <= 10 ORDER BY quantity ASC LIMIT 5";
                            ResultSet rs = con.createStatement().executeQuery(sql);
                            while(rs.next()) {
                    %>
                    <tr>
                        <td><b><%= rs.getString("product_name") %></b></td>
                        <td style="color: #868e96;"><%= rs.getString("category") %></td>
                        <td style="color: #fa5252; font-weight: 800;"><%= rs.getInt("quantity") %></td>
                    </tr>
                    <% } } catch(Exception e) {} %>
                </tbody>
            </table>
        </div>

        <!-- 4. DELIVERY - Indigo/Blue Theme -->
        <div class="card del-bg">
            <h3>🚚 DELIVERY SUMMARY</h3>
            <canvas id="delChart"></canvas>
            <%
                StringBuilder dLabels = new StringBuilder(); StringBuilder dValues = new StringBuilder();
                try (Connection con = DBConnection.getConnection()) {
                    String sql = "SELECT d.name, SUM(s.orders_completed) as total FROM delivery_boys d JOIN delivery_slots s ON d.id = s.delivery_boy_id GROUP BY d.id LIMIT 5";
                    ResultSet rs = con.createStatement().executeQuery(sql);
                    while(rs.next()) {
                        dLabels.append("'").append(rs.getString("name")).append("',");
                        dValues.append(rs.getInt("total")).append(",");
                    }
                } catch(Exception e) {}
            %>
        </div>

    </div>
</div>

<script>
    // Sales - Teal
    new Chart(document.getElementById('salesChart'), {
        type: 'line',
        data: {
            labels: [<%= sDates %>],
            datasets: [{
                data: [<%= sAmounts %>],
                borderColor: '#00bfa5',
                backgroundColor: 'rgba(0, 191, 165, 0.1)',
                fill: true, tension: 0.4
            }]
        },
        options: { plugins: { legend: { display: false } } }
    });

    // Attendance - Amber
    new Chart(document.getElementById('attChart'), {
        type: 'pie',
        data: {
            labels: ['Present', 'Half', 'Absent'],
            datasets: [{
                data: [<%= f %>, <%= h %>, <%= a %>],
                backgroundColor: ['#40c057', '#fab005', '#fa5252']
            }]
        }
    });

    // Delivery - Indigo
    new Chart(document.getElementById('delChart'), {
        type: 'bar',
        data: {
            labels: [<%= dLabels %>],
            datasets: [{
                data: [<%= dValues %>],
                backgroundColor: '#4c6ef5',
                borderRadius: 10
            }]
        },
        options: { plugins: { legend: { display: false } } }
    });
</script>

</body>
</html>