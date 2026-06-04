<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="te">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Premium Add Product</title>
    
    <!-- Google Font: Poppins -->
    <link href="https://fonts.googleapis.com/css2?family=Poppins:wght@400;500;600;700&display=swap" rel="stylesheet">
    
    <style>
        :root {
            --primary-gradient: linear-gradient(135deg, #4f46e5 0%, #7c3aed 100%);
            --panel-bg: #ffffff;
            --text-dark: #0f172a;
            --text-muted: #64748b;
            --input-bg: #f8fafc;
            --input-focus-border: #818cf8;
            --shadow: 0 20px 40px -15px rgba(15, 23, 42, 0.15);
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
            overflow: hidden; /* మొబైల్/డెస్క్‌టాప్ మొత్తం స్క్రీన్ స్క్రోల్ అవ్వదు */
            padding: 20px;
        }

        .wrapper {
            background: var(--panel-bg);
            width: 100%;
            max-width: 800px;
            max-height: 90vh; /* స్క్రీన్ సైజును బట్టి కార్డ్ ఎత్తు అడ్జస్ట్ అవుతుంది */
            padding: 30px;
            border-radius: 20px;
            box-shadow: var(--shadow);
            border: 1px solid rgba(255, 255, 255, 0.7);
            
            /* ఫ్లెక్స్ బాక్స్ ద్వారా హెడర్, ఫామ్, ఫుటర్ సెట్ చేయడం */
            display: flex;
            flex-direction: column;
        }

        .header-section {
            text-align: center;
            margin-bottom: 20px;
            flex-shrink: 0; /* హెడర్ ఎప్పటికీ కట్ అవ్వదు */
        }

        .header-section h2 {
            font-size: 26px;
            font-weight: 700;
            background: var(--primary-gradient);
            -webkit-background-clip: text;
            -webkit-text-fill-color: transparent;
            margin-bottom: 4px;
        }

        .header-section p {
            font-size: 13px;
            color: var(--text-muted);
        }

        /* స్క్రోలబుల్ ఫామ్ కంటైనర్ */
        .form-container {
            flex-grow: 1;
            overflow-y: auto; /* ఫీల్డ్స్ ఎక్కువైతే లోపలే స్క్రోల్ అవుతుంది */
            padding-right: 10px; /* స్క్రోల్ బార్ కోసం గ్యాప్ */
            margin-bottom: 15px;
        }

        /* స్క్రోల్ బార్ స్టైలింగ్ (చూడటానికి నీట్‌గా ఉండటం కోసం) */
        .form-container::-webkit-scrollbar {
            width: 6px;
        }
        .form-container::-webkit-scrollbar-track {
            background: #f1f1f1;
            border-radius: 10px;
        }
        .form-container::-webkit-scrollbar-thumb {
            background: #cbd5e1;
            border-radius: 10px;
        }
        .form-container::-webkit-scrollbar-thumb:hover {
            background: #94a3b8;
        }

        form {
            display: grid;
            grid-template-columns: repeat(2, 1fr);
            gap: 16px;
        }

        .span-2 {
            grid-column: span 2;
        }

        .form-group {
            display: flex;
            flex-direction: column;
            gap: 6px;
        }

        label {
            font-size: 13px;
            font-weight: 600;
            color: #475569;
            display: flex;
            align-items: center;
            gap: 6px;
        }

        input, select, textarea {
            padding: 11px 14px;
            border: 1.5px solid #e2e8f0;
            border-radius: 10px;
            font-size: 14px;
            color: var(--text-dark);
            background: var(--input-bg);
            transition: all 0.25s ease;
        }

        input:focus, select:focus, textarea:focus {
            outline: none;
            border-color: var(--input-focus-border);
            background: #ffffff;
            box-shadow: 0 0 0 4px rgba(99, 102, 241, 0.15);
        }

        input[type="file"] {
            padding: 8px 12px;
            background: #fff;
            cursor: pointer;
        }

        textarea {
            height: 60px;
            resize: none;
        }

        /* బటన్ & ఫుటర్ కింది భాగంలో స్థిరంగా ఉంటాయి */
        .footer-section {
            flex-shrink: 0; 
            margin-top: 5px;
        }

        .btn-premium {
            width: 100%;
            padding: 14px;
            background: var(--primary-gradient);
            color: white;
            border: none;
            border-radius: 10px;
            font-size: 15px;
            font-weight: 600;
            cursor: pointer;
            box-shadow: 0 4px 12px rgba(99, 102, 241, 0.3);
            transition: all 0.3s;
        }

        .btn-premium:hover {
            transform: translateY(-2px);
            box-shadow: 0 8px 20px rgba(99, 102, 241, 0.4);
        }

        .footer-action {
            text-align: center;
            margin-top: 15px;
        }

        .footer-action a {
            text-decoration: none;
            color: var(--text-muted);
            font-size: 13px;
            font-weight: 500;
            transition: color 0.2s;
        }

        .footer-action a:hover {
            color: #4f46e5;
        }

        select optgroup {
            font-weight: 600;
            color: #4f46e5;
        }

        /* రెస్పాన్సివ్ (మొబైల్ ఫోన్స్ కోసం) */
        @media (max-width: 640px) {
            form {
                grid-template-columns: 1fr;
            }
            .span-2 {
                grid-column: span 1;
            }
        }
    </style>

    <script>
        function changeUnit() {
            const category = document.getElementById("category").value;
            const unit = document.getElementById("unit");
            unit.innerHTML = "";
            let options = "";

            if (category === "Leafy Vegetables") {
                options = `<option value="1 Piece">1 Piece</option><option value="5 Pieces">5 Pieces</option>`;
            } else if (["Milk", "Curd", "Butter", "Paneer"].includes(category)) {
                options = `<option value="500ml">500 ML</option><option value="1L">1 Litre</option>`;
            } else if (["Rice", "Oil", "Dal"].includes(category)) {
                options = `<option value="1 KG">1 KG</option><option value="5 KG">5 KG</option>`;
            } else {
                options = `<option value="1 KG">1 KG</option><option value="Half KG">Half KG</option>`;
            }
            unit.innerHTML = options;
        }
    </script>
</head>
<body>

<div class="wrapper">
    <!-- స్థిరమైన హెడర్ (ఎప్పటికీ కట్ అవ్వదు) -->
    <div class="header-section">
        <h2>✨ Add New Product</h2>
        <p>Fill in the details below to update your inventory</p>
    </div>

    <!-- స్క్రోలబుల్ ఫామ్ ఏరియా -->
    <div class="form-container">
        <form id="productForm" action="addProduct" method="post" enctype="multipart/form-data">
            
            <!-- Product Name -->
            <div class="form-group span-2">
                <label>📦 Product Name</label>
                <input type="text" name="productName" placeholder="Enter full product title" required>
            </div>

            <!-- Price & Quantity -->
            <div class="form-group">
                <label>💰 Price (₹)</label>
                <input type="number" name="price" step="1" min="0" placeholder="0" required>
            </div>
            <div class="form-group">
                <label>📊 Stock Quantity</label>
                <input type="number" name="quantity" min="0" placeholder="0" required>
            </div>

            <!-- Discount & GST -->
            <div class="form-group">
                <label>📉 Discount (%)</label>
                <input type="number" name="discount" step="0.1" value="0">
            </div>
            <div class="form-group">
                <label>🏛️ GST (%)</label>
                <input type="number" name="gst" step="0.1" value="0">
            </div>

            <!-- Category & Unit -->
            <div class="form-group">
                <label>🗂️ Category</label>
                <select name="category" id="category" onchange="changeUnit()" required>
                    <option value="">Select Category</option>
                    <optgroup label="Vegetables">
                        <option value="Daily Vegetables">Daily Vegetables</option>
                        <option value="Leafy Vegetables">Leafy Vegetables</option>
                    </optgroup>
                    <optgroup label="Dairy & Grocery">
                        <option value="Milk">Milk</option>
                        <option value="Rice">Rice</option>
                        <option value="Oil">Oil</option>
                    </optgroup>
                </select>
            </div>
            <div class="form-group">
                <label>⚖️ Unit</label>
                <select name="unit" id="unit" required>
                    <option value="">Select Unit</option>
                </select>
            </div>

            <!-- Stock Status & Image -->
            <div class="form-group">
                <label>⚡ Stock Status</label>
                <select name="stockStatus">
                    <option value="In Stock">In Stock</option>
                    <option value="Out Of Stock">Out Of Stock</option>
                </select>
            </div>
            <div class="form-group">
                <label>🖼️ Product Image</label>
                <input type="file" name="image" accept="image/*" required>
            </div>

            <!-- Description -->
            <div class="form-group span-2">
                <label>📝 Short Description</label>
                <textarea name="description" placeholder="Briefly describe the product..."></textarea>
            </div>
        </form>
    </div>

    <!-- స్థిరమైన బటన్ & ఫుటర్ లింక్ (ఎప్పటికీ కట్ అవ్వదు) -->
    <div class="footer-section">
        <button type="submit" form="productForm" class="btn-premium">🚀 Publish Product</button>
        <div class="footer-action">
            <a href="dashboard">← Go Back to Dashboard</a>
        </div>
    </div>
</div>

</body>
</html>