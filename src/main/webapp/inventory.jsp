<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*" %>
<%@ page import="com.sibs.util.DBConnection" %>

<!DOCTYPE html>
<html lang="te-IN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Inventory | SIBS Enterprise</title>
    <link href="https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@300;400;500;600;700&display=swap" rel="stylesheet">
    <style>
        :root {
            --bg-main: #f8fafc;
            --sidebar-bg: #0f172a;
            --sidebar-text: #94a3b8;
            --sidebar-active: #38bdf8;
            --card-bg: #ffffff;
            --text-primary: #1e293b;
            --text-muted: #64748b;
            --border-color: #e2e8f0;
            
            /* Status Colors */
            --critical-bg: #fef2f2;
            --critical-text: #ef4444;
            --warn-bg: #fff7ed;
            --warn-text: #f97316;
            --ok-bg: #f0fdf4;
            --ok-text: #22c55e;
        }

        * { 
            margin: 0; 
            padding: 0; 
            box-sizing: border-box; 
            font-family: 'Plus Jakarta Sans', sans-serif; 
        }

        body { 
            background-color: var(--bg-main); 
            color: var(--text-primary);
            display: flex;
            min-height: 100vh;
        }

        /* App Layout Container */
        .app-container {
            display: flex;
            width: 100%;
        }

        /* Sidebar Styling */
        .sidebar {
            width: 260px;
            background: var(--sidebar-bg);
            color: #ffffff;
            padding: 30px 24px;
            display: flex;
            flex-direction: column;
            position: fixed;
            height: 100vh;
        }

        .brand-area {
            display: flex;
            align-items: center;
            gap: 12px;
            margin-bottom: 50px;
            padding-left: 8px;
        }

        .brand-logo {
            background: linear-gradient(135deg, #38bdf8, #0284c7);
            width: 36px;
            height: 36px;
            border-radius: 10px;
            display: flex;
            align-items: center;
            justify-content: center;
            font-weight: 700;
            color: white;
            font-size: 16px;
        }

        .brand-name {
            font-size: 20px;
            font-weight: 700;
            letter-spacing: 0.5px;
        }

        .sidebar-menu {
            list-style: none;
            display: flex;
            flex-direction: column;
            gap: 8px;
        }

        .menu-item a {
            display: flex;
            align-items: center;
            padding: 14px 16px;
            color: var(--sidebar-text);
            text-decoration: none;
            border-radius: 12px;
            font-weight: 500;
            font-size: 14px;
            transition: all 0.2s ease;
        }

        .menu-item a:hover {
            background: rgba(255, 255, 255, 0.05);
            color: #ffffff;
        }

        .menu-item.active a {
            background: rgba(56, 189, 248, 0.1);
            color: var(--sidebar-active);
            font-weight: 600;
        }

        /* Main Content Wrapper */
        .main-content {
            margin-left: 260px;
            flex-grow: 1;
            padding: 40px 50px;
            max-width: 1300px;
        }

        /* Page Header */
        .page-header {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 40px;
        }

        .page-header h1 { 
            font-size: 28px; 
            font-weight: 700; 
            color: var(--text-primary);
            letter-spacing: -0.5px;
        }
        
        .page-header p { 
            color: var(--text-muted); 
            font-size: 14px; 
            margin-top: 4px;
        }

        /* Modern Dashboard Stats Grid */
        .stats-grid { 
            display: grid; 
            grid-template-columns: repeat(3, 1fr); 
            gap: 24px; 
            margin-bottom: 40px;
        }

        .s-card {
            background: var(--card-bg); 
            border: 1px solid var(--border-color);
            padding: 24px; 
            border-radius: 16px;
            box-shadow: 0 4px 6px -1px rgba(0,0,0,0.02), 0 2px 4px -1px rgba(0,0,0,0.01);
            transition: transform 0.2s ease;
        }
        
        .s-card:hover {
            transform: translateY(-2px);
        }

        .s-card span { 
            font-size: 12px; 
            color: var(--text-muted); 
            text-transform: uppercase; 
            font-weight: 600; 
            letter-spacing: 0.5px;
        }
        
        .s-card h2 { 
            font-size: 26px; 
            margin-top: 8px; 
            font-weight: 700; 
            color: var(--text-primary);
        }

        /* Modernized Table Container */
        .table-container {
            background: var(--card-bg); 
            border-radius: 16px;
            border: 1px solid var(--border-color); 
            overflow: hidden;
            box-shadow: 0 10px 15px -3px rgba(0,0,0,0.02);
        }

        .table-header {
            padding: 24px 30px; 
            border-bottom: 1px solid var(--border-color);
            display: flex; 
            justify-content: space-between; 
            align-items: center;
            background: #ffffff;
        }

        .table-header h3 {
            font-size: 18px;
            font-weight: 600;
            color: var(--text-primary);
        }

        .search-field {
            border: 1px solid var(--border-color); 
            background: #f8fafc; 
            padding: 10px 16px;
            border-radius: 10px; 
            width: 300px; 
            outline: none; 
            font-size: 14px;
            transition: all 0.2s ease;
        }

        .search-field:focus {
            border-color: #38bdf8;
            background: #ffffff;
            box-shadow: 0 0 0 3px rgba(56, 189, 248, 0.15);
        }

        /* Responsive Table Design */
        table { width: 100%; border-collapse: collapse; }
        
        th { 
            text-align: left; 
            padding: 16px 30px; 
            font-size: 11px; 
            color: var(--text-muted); 
            text-transform: uppercase; 
            letter-spacing: 0.75px;
            background: #f8fafc;
            border-bottom: 1px solid var(--border-color);
            font-weight: 600;
        }
        
        td { 
            padding: 18px 30px; 
            border-bottom: 1px solid var(--border-color); 
            font-size: 14px; 
            color: var(--text-primary);
        }

        tr:last-child td { border-bottom: none; }
        tr:hover td { background: #fafafa; }

        /* Modern Badge Badges */
        .badge {
            display: inline-flex;
            align-items: center;
            gap: 6px;
            font-weight: 600;
            font-size: 12px;
            padding: 6px 12px;
            border-radius: 50px;
        }
        
        .badge-critical { background: var(--critical-bg); color: var(--critical-text); }
        .badge-warn { background: var(--warn-bg); color: var(--warn-text); }
        .badge-ok { background: var(--ok-bg); color: var(--ok-text); }

        .dot { 
            width: 6px; 
            height: 6px; 
            border-radius: 50%; 
        }
        .badge-critical .dot { background: var(--critical-text); }
        .badge-warn .dot { background: var(--warn-text); }
        .badge-ok .dot { background: var(--ok-text); }
    </style>
</head>
<body>

<div class="app-container">
    <!-- Sidebar Component -->
    <aside class="sidebar">
        <div class="brand-area">
            <div class="brand-logo">S</div>
            <span class="brand-name">SIBS</span>
        </div>
        <ul class="sidebar-menu">
            <li class="menu-item">
                <a href="dashboard">Dashboard Overview</a>
            </li>
            <li class="menu-item active">
                <a href="#">Inventory Control</a>
            </li>
        </ul>
    </aside>

    <!-- Main Content Stream -->
    <main class="main-content">
        <header class="page-header">
            <div>
                <h1>Inventory Management</h1>
                <p>Real-time stock analytics and control hub for SIBS Enterprise.</p>
            </div>
        </header>

        <% 
            int total = 0, critical = 0;
            double value = 0;
            try (Connection con = DBConnection.getConnection()) {
                ResultSet rs1 = con.createStatement().executeQuery("SELECT COUNT(*) FROM products");
                if(rs1.next()) total = rs1.getInt(1);

                ResultSet rs2 = con.createStatement().executeQuery("SELECT COUNT(*) FROM products WHERE quantity <= 10");
                if(rs2.next()) critical = rs2.getInt(1);

                ResultSet rs3 = con.createStatement().executeQuery("SELECT SUM(price * quantity) FROM products");
                if(rs3.next()) value = rs3.getDouble(1);
            } catch(Exception e) {
                // Production level context logs can go here
            }
        %>

        <!-- Key Metrics Cards -->
        <section class="stats-grid">
            <div class="s-card">
                <span>Total Catalog Items</span>
                <h2><%= total %> Units</h2>
            </div>
            <div class="s-card" style="border-left: 4px solid var(--critical-text);">
                <span>Critical Alerts</span>
                <h2 style="color: var(--critical-text);"><%= critical %> Low Stock</h2>
            </div>
            <div class="s-card">
                <span>Total Net Valuation</span>
                <h2>₹<%= String.format("%.2f", value) %></h2>
            </div>
        </section>

        <!-- Product Table Architecture -->
        <div class="table-container">
            <div class="table-header">
                <h3>Product Stock Registry</h3>
                <input type="text" id="pSearch" class="search-field" placeholder="Search item by description..." onkeyup="searchFn()">
            </div>

            <table id="pTable">
                <thead>
                    <tr>
                        <th>Description</th>
                        <th>Category</th>
                        <th>Stock Qty</th>
                        <th>Price (Unit)</th>
                        <th>Status</th>
                    </tr>
                </thead>
                <tbody>
                    <%
                        try (Connection con = DBConnection.getConnection()) {
                            ResultSet rs = con.createStatement().executeQuery("SELECT * FROM products ORDER BY quantity ASC");
                            while(rs.next()) {
                                int q = rs.getInt("quantity");
                                String statusClass = q <= 10 ? "badge-critical" : (q <= 30 ? "badge-warn" : "badge-ok");
                                String statusLabel = q <= 10 ? "Reorder Now" : (q <= 30 ? "Running Low" : "Optimal");
                    %>
                    <tr>
                        <td style="font-weight: 600; color: var(--text-primary);"><%= rs.getString("product_name") %></td>
                        <td style="color: var(--text-muted);"><%= rs.getString("category") %></td>
                        <td style="font-weight: 600;"><%= q %></td>
                        <td style="font-weight: 500;">₹<%= String.format("%.2f", rs.getDouble("price")) %></td>
                        <td>
                            <div class="badge <%= statusClass %>">
                                <div class="dot"></div>
                                <span><%= statusLabel %></span>
                            </div>
                        </td>
                    </tr>
                    <% 
                            } 
                        } catch(Exception e) {
                            // Handler exception 
                        } 
                    %>
                </tbody>
            </table>
        </div>
    </main>
</div>

<script>
    function searchFn() {
        let input = document.getElementById("pSearch").value.toUpperCase();
        let rows = document.getElementById("pTable").getElementsByTagName("tr");
        for (let i = 1; i < rows.length; i++) {
            let name = rows[i].getElementsByTagName("td")[0].textContent.toUpperCase();
            rows[i].style.display = name.indexOf(input) > -1 ? "" : "none";
        }
    }
</script>

</body>
</html>