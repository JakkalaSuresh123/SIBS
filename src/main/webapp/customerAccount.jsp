<%@ page import="com.sibs.model.Customer" %>
<%
Customer customer = (Customer) session.getAttribute("customer");

if (customer == null) {
    response.sendRedirect("customerLogin.jsp");
    return;
}
%>

<!DOCTYPE html>
<html lang="te">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Premium My Account</title>
    
    <!-- Google Font: Poppins -->
    <link href="https://fonts.googleapis.com/css2?family=Poppins:wght@300;400;500;600;700&display=swap" rel="stylesheet">
    
    <!-- Font Awesome Icons Link (సింబల్స్ మిస్ అవ్వకుండా ఉండటానికి) -->
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.2/css/all.min.css">
    
    <style>
        :root {
            --primary-gradient: linear-gradient(135deg, #4f46e5 0%, #7c3aed 100%);
            --btn-orders: linear-gradient(135deg, #3b82f6 0%, #1d4ed8 100%);
            --btn-bills: linear-gradient(135deg, #8b5cf6 0%, #6d28d9 100%);
            --btn-address: linear-gradient(135deg, #10b981 0%, #047857 100%);
            --btn-help: linear-gradient(135deg, #f59e0b 0%, #b45309 100%);
            --card-bg: #ffffff;
            --text-dark: #0f172a;
            --text-muted: #64748b;
            --input-bg: #f8fafc;
            --shadow: 0 25px 50px -12px rgba(15, 23, 42, 0.15);
        }

        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
            font-family: 'Poppins', sans-serif;
        }

        body {
            background: linear-gradient(135deg, #f1f5f9 0%, #e2e8f0 100%);
            height: 100vh;
            display: flex;
            justify-content: center;
            align-items: center;
            overflow: hidden;
            padding: 20px;
        }

        body::before {
            content: '';
            position: absolute;
            width: 350px;
            height: 350px;
            background: var(--primary-gradient);
            border-radius: 50%;
            filter: blur(120px);
            opacity: 0.12;
            top: 10%;
            left: 15%;
            z-index: -1;
        }

        .account-card {
            background: var(--card-bg);
            width: 100%;
            max-width: 550px;
            padding: 35px;
            border-radius: 24px;
            box-shadow: var(--shadow);
            border: 1px solid rgba(255, 255, 255, 0.8);
            position: relative;
        }

        .header-area {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 30px;
        }

        .header-area h2 {
            font-size: 24px;
            font-weight: 700;
            background: var(--primary-gradient);
            -webkit-background-clip: text;
            -webkit-text-fill-color: transparent;
            display: flex;
            align-items: center;
            gap: 10px;
        }

        .btn-back {
            background: #ffffff;
            color: var(--text-muted);
            padding: 8px 16px;
            border-radius: 12px;
            text-decoration: none;
            font-size: 13px;
            font-weight: 600;
            border: 1.5px solid #e2e8f0;
            transition: all 0.2s;
            display: flex;
            align-items: center;
            gap: 6px;
        }

        .btn-back:hover {
            color: #4f46e5;
            border-color: #818cf8;
            background: #f8fafc;
        }

        .profile-badge {
            display: flex;
            align-items: center;
            gap: 15px;
            background: var(--input-bg);
            padding: 15px 20px;
            border-radius: 16px;
            margin-bottom: 25px;
            border: 1px solid #e2e8f0;
        }

        .avatar {
            width: 50px;
            height: 50px;
            background: var(--primary-gradient);
            color: white;
            font-size: 22px;
            font-weight: 700;
            border-radius: 50%;
            display: flex;
            justify-content: center;
            align-items: center;
            box-shadow: 0 4px 10px rgba(99, 102, 241, 0.3);
        }

        .user-meta {
            display: flex;
            flex-direction: column;
            gap: 2px;
        }

        .user-meta .name {
            font-size: 16px;
            font-weight: 600;
            color: var(--text-dark);
        }

        .user-meta .email {
            font-size: 13px;
            color: var(--text-muted);
            display: flex;
            align-items: center;
            gap: 6px;
        }

        .divider {
            height: 1px;
            background: #e2e8f0;
            margin-bottom: 25px;
            border: none;
        }

        .actions-grid {
            display: grid;
            grid-template-columns: repeat(2, 1fr);
            gap: 16px;
        }

        .premium-btn {
            display: flex;
            flex-direction: column;
            align-items: flex-start;
            justify-content: space-between;
            padding: 20px;
            border-radius: 16px;
            text-decoration: none;
            color: white;
            font-weight: 600;
            font-size: 15px;
            height: 115px;
            box-shadow: 0 4px 12px rgba(0, 0, 0, 0.05);
            transition: all 0.3s cubic-bezier(0.4, 0, 0.2, 1);
            position: relative;
            overflow: hidden;
        }

        .premium-btn .icon-box {
            background: rgba(255, 255, 255, 0.2);
            width: 40px;
            height: 40px;
            border-radius: 10px;
            display: flex;
            justify-content: center;
            align-items: center;
            backdrop-filter: blur(5px);
            font-size: 18px;
        }

        /* Gradient Colors */
        .btn-orders { background: var(--btn-orders); box-shadow: 0 8px 16px rgba(59, 130, 246, 0.2); }
        .btn-bills { background: var(--btn-bills); box-shadow: 0 8px 16px rgba(139, 92, 246, 0.2); }
        .btn-address { background: var(--btn-address); box-shadow: 0 8px 16px rgba(16, 185, 129, 0.2); }
        .btn-help { background: var(--btn-help); box-shadow: 0 8px 16px rgba(245, 158, 11, 0.2); }

        .premium-btn:hover {
            transform: translateY(-4px);
        }

        .btn-orders:hover { box-shadow: 0 12px 24px rgba(59, 130, 246, 0.35); }
        .btn-bills:hover { box-shadow: 0 12px 24px rgba(139, 92, 246, 0.35); }
        .btn-address:hover { box-shadow: 0 12px 24px rgba(16, 185, 129, 0.35); }
        .btn-help:hover { box-shadow: 0 12px 24px rgba(245, 158, 11, 0.35); }

        .premium-btn::after {
            content: '';
            position: absolute;
            inset: 0;
            background: linear-gradient(to bottom, rgba(255,255,255,0.1), transparent);
            opacity: 0;
            transition: opacity 0.3s;
        }
        .premium-btn:hover::after {
            opacity: 1;
        }

    </style>
</head>
<body>

<div class="account-card">
    
    <!-- Top Bar -->
    <div class="header-area">
        <h2><i class="fa-solid fa-user-gear"></i> My Account</h2>
        <a href="customerDashboard.jsp" class="btn-back"><i class="fa-solid fa-arrow-left"></i> Back</a>
    </div>

    <!-- User Profile Badge -->
    <div class="profile-badge">
        <div class="avatar">
            <%= customer.getName().substring(0, 1).toUpperCase() %>
        </div>
        <div class="user-meta">
            <span class="name"><%= customer.getName() %></span>
            <span class="email"><i class="fa-solid fa-envelope" style="font-size: 11px;"></i> <%= customer.getEmail() %></span>
        </div>
    </div>

    <hr class="divider">

    <!-- Action Grid Buttons (Font Awesome ఐకాన్స్‌తో) -->
    <div class="actions-grid">

        <a href="myOrders.jsp" class="premium-btn btn-orders">
            <div class="icon-box"><i class="fa-solid fa-box-open"></i></div>
            <span>My Orders</span>
        </a>

        <a href="billHistory.jsp" class="premium-btn btn-bills">
            <div class="icon-box"><i class="fa-solid fa-file-invoice-dollar"></i></div>
            <span>View Bills</span>
        </a>

        <a href="savedAddresses.jsp" class="premium-btn btn-address">
            <div class="icon-box"><i class="fa-solid fa-location-dot"></i></div>
            <span>Addresses</span>
        </a>

        <a href="helpCenter.jsp" class="premium-btn btn-help">
            <div class="icon-box"><i class="fa-solid fa-circle-question"></i></div>
            <span>Help Center</span>
        </a>

    </div>
</div>

</body>
</html>