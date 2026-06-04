<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="te">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Professional Add User</title>
    
    <link href="https://fonts.googleapis.com/css2?family=Poppins:wght@300;400;500;600;700&display=swap" rel="stylesheet">
    
    <style>
        :root {
            --primary: #6366f1;
            --primary-hover: #4f46e5;
            --bg-gradient: linear-gradient(135deg, #0f172a 0%, #1e293b 100%);
            --card-bg: #ffffff;
            --input-bg: #f8fafc;
            --text-main: #1e293b;
            --text-muted: #64748b;
        }

        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
            font-family: 'Poppins', sans-serif;
        }

        body {
            /* బ్యాక్‌గ్రౌండ్ మొత్తం డార్క్ గ్రేడియంట్ */
            background: var(--bg-gradient);
            height: 100vh;
            display: flex;
            justify-content: center;
            align-items: center;
            overflow: hidden;
        }

        /* మెయిన్ ఫ్లోటింగ్ కార్డ్ */
        .glass-card {
            background: var(--card-bg);
            width: 420px;
            padding: 35px;
            border-radius: 24px;
            box-shadow: 0 25px 50px -12px rgba(0, 0, 0, 0.5);
            position: relative;
            z-index: 10;
        }

        .header {
            text-align: center;
            margin-bottom: 25px;
        }

        .header h2 {
            font-size: 24px;
            font-weight: 700;
            color: var(--text-main);
            letter-spacing: -0.5px;
        }

        .header p {
            font-size: 13px;
            color: var(--text-muted);
        }

        /* Error Message Style */
        .error-box {
            background: #fef2f2;
            color: #dc2626;
            padding: 10px;
            border-radius: 10px;
            font-size: 12px;
            text-align: center;
            margin-bottom: 15px;
            border: 1px solid #fee2e2;
        }

        .form-group {
            margin-bottom: 15px;
        }

        label {
            display: block;
            font-size: 12px;
            font-weight: 600;
            color: #475569;
            margin-bottom: 6px;
            margin-left: 2px;
        }

        input, select {
            width: 100%;
            padding: 11px 15px;
            border: 1.5px solid #e2e8f0;
            border-radius: 12px;
            font-size: 14px;
            background: var(--input-bg);
            transition: all 0.3s ease;
        }

        input:focus, select:focus {
            outline: none;
            border-color: var(--primary);
            background: #fff;
            box-shadow: 0 0 0 4px rgba(99, 102, 241, 0.1);
        }

        .row {
            display: grid;
            grid-template-columns: 1fr 1fr;
            gap: 12px;
        }

        .btn-add {
            width: 100%;
            padding: 13px;
            background: var(--primary);
            color: white;
            border: none;
            border-radius: 12px;
            font-size: 15px;
            font-weight: 600;
            cursor: pointer;
            margin-top: 10px;
            transition: all 0.3s;
        }

        .btn-add:hover {
            background: var(--primary-hover);
            transform: translateY(-1px);
            box-shadow: 0 10px 15px -3px rgba(99, 102, 241, 0.3);
        }

        .back-nav {
            text-align: center;
            margin-top: 20px;
        }

        .back-nav a {
            text-decoration: none;
            font-size: 13px;
            color: var(--text-muted);
            font-weight: 500;
            transition: color 0.2s;
        }

        .back-nav a:hover {
            color: var(--primary);
        }

        /* Success Popup */
        .modal-overlay {
            display: none;
            position: fixed;
            inset: 0;
            background: rgba(0,0,0,0.7);
            backdrop-filter: blur(5px);
            z-index: 100;
            justify-content: center;
            align-items: center;
        }

        .modal-content {
            background: #fff;
            padding: 30px;
            border-radius: 20px;
            text-align: center;
            width: 320px;
            animation: popIn 0.3s cubic-bezier(0.68, -0.55, 0.265, 1.55);
        }

        @keyframes popIn {
            from { transform: scale(0.5); opacity: 0; }
            to { transform: scale(1); opacity: 1; }
        }

        .success-icon {
            font-size: 40px;
            color: #22c55e;
            margin-bottom: 10px;
        }

        .btn-close {
            margin-top: 15px;
            padding: 8px 25px;
            background: #22c55e;
            color: white;
            border: none;
            border-radius: 8px;
            cursor: pointer;
        }

    </style>
</head>
<body>

    <div class="glass-card">
        <div class="header">
            <h2>➕ Add New Staff</h2>
            <p>Enter user details to continue</p>
        </div>

        <% if(request.getAttribute("error") != null) { %>
            <div class="error-box">
                <%= request.getAttribute("error") %>
            </div>
        <% } %>

        <form action="user" method="post">
            <input type="hidden" name="action" value="add">

            <div class="form-group">
                <label>Username</label>
                <input type="text" name="username" placeholder="Enter username" required>
            </div>

            <div class="form-group">
                <label>Password</label>
                <input type="password" name="password" placeholder="••••••••" required>
            </div>

            <div class="form-group">
                <label>Email ID</label>
                <input type="email" name="email" placeholder="email@example.com" required>
            </div>

            <div class="row">
                <div class="form-group">
                    <label>Gender</label>
                    <select name="gender" required>
                        <option value="" hidden>Select</option>
                        <option value="male">Male</option>
                        <option value="female">Female</option>
                    </select>
                </div>
                <div class="form-group">
                    <label>Role</label>
                    <select name="role">
                        <option value="admin">Admin</option>
                        <option value="staff">Staff</option>
                    </select>
                </div>
            </div>

            <button type="submit" class="btn-add">Confirm & Add</button>
        </form>

        <div class="back-nav">
            <a href="dashboard.jsp">← Back to Dashboard</a>
        </div>
    </div>

    <div class="modal-overlay" id="successModal">
        <div class="modal-content">
            <div class="success-icon">✔</div>
            <h3>Well Done!</h3>
            <p style="font-size: 13px; color: #64748b; margin-top: 5px;">Staff member added successfully.</p>
            <button class="btn-close" onclick="closeModal()">OK</button>
        </div>
    </div>

    <% if(request.getAttribute("success") != null) { %>
    <script>
        document.getElementById("successModal").style.display = "flex";
    </script>
    <% } %>

    <script>
        function closeModal() {
            document.getElementById("successModal").style.display = "none";
        }
    </script>

</body>
</html>