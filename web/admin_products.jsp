<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="java.util.List"%>
<%@page import="com.freshcart.entity.Product"%>
<%@page import="com.freshcart.ejb.ProductBean"%>
<%@page import="javax.naming.InitialContext"%>
<!DOCTYPE html>
<%
    String adminCheck = (String) session.getAttribute("adminLog");
    if (adminCheck == null || !adminCheck.equals("yes")) {
        response.sendRedirect("login.jsp"); return;
    }
%>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Product Management – FreshCart Admin</title>
    <link rel="stylesheet" type="text/css" href="css/style.css">
    <style>
        .stock-ok  { background:#dcfce7;color:#16a34a;padding:5px 14px;border-radius:50px;font-size:12px;font-weight:700;white-space:nowrap;display:inline-block; }
        .stock-low { background:#fef3c7;color:#92400e;padding:5px 14px;border-radius:50px;font-size:12px;font-weight:700;white-space:nowrap;display:inline-block; }
        .stock-out { background:#fee2e2;color:#dc2626;padding:5px 14px;border-radius:50px;font-size:12px;font-weight:700;white-space:nowrap;display:inline-block; }
        .stat-card  { background:white;border-radius:14px;padding:20px 24px;box-shadow:0 1px 4px rgba(0,0,0,0.08);border:1px solid #e2e8f0;text-align:center; }
        .stat-card h4 { font-size:28px;font-weight:800;margin-bottom:4px; }
        .stat-card p  { font-size:13px;color:#94a3b8; }
        .stats-row { display:grid;grid-template-columns:repeat(4,1fr);gap:16px;margin-bottom:24px; }
        .tbl-input { margin:0;width:100%;padding:6px 9px;font-size:13px; }
        .data-table th, .data-table td { white-space:nowrap; vertical-align:middle; }
        .data-table td:nth-child(2) input  { min-width:170px; }
        .data-table td:nth-child(3) select { min-width:130px; }
        .data-table td:nth-child(4) input  { min-width:70px; max-width:90px; }
        .data-table td:nth-child(5) input  { min-width:60px; max-width:80px; }
        .data-table td:nth-child(6) input  { min-width:155px; }
        .data-table td:nth-child(7)        { min-width:120px; text-align:center; }
    </style>
</head>
<body style="background:#f8fafc;">

<nav class="top-nav" style="background:#0f172a;">
    <div class="logo">
        <span class="logo-text" style="color:#22c55e;">FreshCart</span>
        <span style="color:#475569;font-size:13px;margin-left:10px;">/ Admin Panel</span>
    </div>
    <div class="nav-links">
        <a href="admin_dashboard.jsp" style="color:#94a3b8;">Dashboard</a>
        <a href="admin_products.jsp" style="color:#22c55e;font-weight:700;">Products</a>
        <a href="admin_reports.jsp" style="color:#94a3b8;">Reports</a>
        <a href="admin_bestsellers.jsp" style="color:#94a3b8;">Best Sellers</a>
        <a href="admin_feedback.jsp" style="color:#94a3b8;">Customer Feedback</a>
        <a href="index.jsp" style="color:#94a3b8;">View Store</a>
        <a href="LogoutServlet" style="color:#ef4444;">Sign Out</a>
    </div>
</nav>

<div class="dashboard-container">

    <div class="page-header" style="margin-bottom:20px;">
        <div>
            <h2 style="font-size:26px;font-weight:800;color:#0f172a;"> Product Management</h2>
            <p style="color:#94a3b8;font-size:14px;margin-top:4px;">Admin inventory add, edit, delete and track stock</p>
        </div>
        <a href="admin_dashboard.jsp" style="font-size:13px;color:#1a9e5c;text-decoration:none;font-weight:600;"> Back to Dashboard</a>
    </div>

<%
    InitialContext ic2 = new InitialContext();
    ProductBean pBean2 = (ProductBean) ic2.lookup("java:module/ProductBean");
    List<Product> allP = pBean2.getAllProducts();
    int totalItems = allP != null ? allP.size() : 0;
    int inStock = 0, lowStock = 0, outOfStock = 0;
    if (allP != null) {
        for (Product px : allP) {
            if (px.getStockQuantity() == 0) outOfStock++;
            else if (px.getStockQuantity() <= 5) lowStock++;
            else inStock++;
        }
    }
%>

    <!-- STAT CARDS -->
    <div class="stats-row">
        <div class="stat-card">
            <h4 style="color:#1a9e5c;"><%= totalItems %></h4>
            <p>Total Products</p>
        </div>
        <div class="stat-card">
            <h4 style="color:#16a34a;"><%= inStock %></h4>
            <p> In Stock</p>
        </div>
        <div class="stat-card">
            <h4 style="color:#f59e0b;"><%= lowStock %></h4>
            <p>⚠️ Low Stock (≤5)</p>
        </div>
        <div class="stat-card">
            <h4 style="color:#ef4444;"><%= outOfStock %></h4>
            <p>❌ Out of Stock</p>
        </div>
    </div>

    <!-- ADD PRODUCT FORM -->
    <div class="dashboard-card">
        <h3>Add New Product</h3>
        <form action="AdminProductServlet" method="POST"
              style="display:flex;gap:12px;flex-wrap:wrap;align-items:flex-end;">
            <input type="hidden" name="action" value="add">
            <div style="flex:2;min-width:140px;">
                <label style="font-size:12px;font-weight:600;color:#475569;display:block;margin-bottom:5px;">Product Name</label>
                <input type="text" name="prodName" placeholder="e.g. Red Apple" required style="margin:0;">
            </div>
            <div style="flex:1;min-width:120px;">
                <label style="font-size:12px;font-weight:600;color:#475569;display:block;margin-bottom:5px;">Category</label>
                <select name="category" style="margin:0;padding:12px 16px;border:2px solid #e2e8f0;border-radius:8px;font-family:Inter,sans-serif;font-size:14px;width:100%;background:white;color:#0f172a;">
                    <option value="Fruits">🍎 Fruits</option>
                    <option value="Vegetables">🥦 Vegetables</option>
                    <option value="Meat">🥩 Meat</option>
                    <option value="Seafood">🐟 Seafood</option>
                    <option value="Dairy">🥛 Dairy &amp; Eggs</option>
                    <option value="Bakery">🍞 Bakery</option>
                    <option value="Beverages">🧃 Beverages</option>
                </select>
            </div>
            <div style="flex:1;min-width:90px;">
                <label style="font-size:12px;font-weight:600;color:#475569;display:block;margin-bottom:5px;">Price (RM)</label>
                <input type="number" step="0.01" name="price" placeholder="0.00" required style="margin:0;">
            </div>
            <div style="min-width:90px;">
                <label style="font-size:12px;font-weight:600;color:#475569;display:block;margin-bottom:5px;">Stock Qty</label>
                <input type="number" name="stock" placeholder="e.g. 50" min="0" required style="margin:0;width:100%;">
            </div>
            <div style="flex:1;min-width:130px;">
                <label style="font-size:12px;font-weight:600;color:#475569;display:block;margin-bottom:5px;">Image File <span style="color:#94a3b8;font-weight:400;">(optional)</span></label>
                <input type="text" name="imageName" placeholder="prod_apple.png" style="margin:0;">
            </div>
            <div>
                <button type="submit" style="width:auto;margin:0;padding:12px 24px;background:#1a9e5c;">+ Add Product</button>
            </div>
        </form>
    </div>

    <!-- PRODUCT TABLE -->
    <div class="dashboard-card">
        <h3>Inventory List (<%= totalItems %> products)</h3>
        <div style="overflow-x:auto;">
        <table class="data-table">
            <thead>
                <tr>
                    <th>#</th>
                    <th>Product Name</th>
                    <th>Category</th>
                    <th>Price (RM)</th>
                    <th>Stock Qty</th>
                    <th>Image File</th>
                    <th>Status</th>
                    <th>Update</th>
                    <th>Delete</th>
                </tr>
            </thead>
            <tbody>
            <%
                try {
                    if (allP != null && !allP.isEmpty()) {
                        for (Product p : allP) {
                            String statusClass = "stock-ok";
                            String statusText  = "✅ In Stock";
                            if (p.getStockQuantity() == 0) {
                                statusClass = "stock-out"; statusText = "❌ Out of Stock";
                            } else if (p.getStockQuantity() <= 5) {
                                statusClass = "stock-low"; statusText = "⚠️ Low (" + p.getStockQuantity() + ")";
                            }
            %>
                <tr>
                    <form action="UpdateProductServlet" method="POST">
                        <input type="hidden" name="id" value="<%= p.getId() %>">
                        <td style="font-weight:700;color:#94a3b8;">#<%= p.getId() %></td>
                        <td><input type="text" name="name" value="<%= p.getName() %>" class="tbl-input"></td>
                        <td>
                            <select name="description" class="tbl-input" style="padding:7px 10px;border:2px solid #e2e8f0;border-radius:8px;font-family:Inter,sans-serif;background:white;">
                                <option value="Fruits"     <%= "Fruits".equals(p.getDescription())     ? "selected" : "" %>>🍎 Fruits</option>
                                <option value="Vegetables" <%= "Vegetables".equals(p.getDescription()) ? "selected" : "" %>>🥦 Vegetables</option>
                                <option value="Meat"       <%= "Meat".equals(p.getDescription())       ? "selected" : "" %>>🥩 Meat</option>
                                <option value="Seafood"    <%= "Seafood".equals(p.getDescription())    ? "selected" : "" %>>🐟 Seafood</option>
                                <option value="Dairy"      <%= "Dairy".equals(p.getDescription())      ? "selected" : "" %>>🥛 Dairy</option>
                                <option value="Bakery"     <%= "Bakery".equals(p.getDescription())     ? "selected" : "" %>>🍞 Bakery</option>
                                <option value="Beverages"  <%= "Beverages".equals(p.getDescription())  ? "selected" : "" %>>🧃 Beverages</option>
                            </select>
                        </td>
                        <td><input type="number" step="0.01" name="price" value="<%= p.getPrice() %>" class="tbl-input" style="min-width:75px;"></td>
                        <td><input type="number" name="stock" value="<%= p.getStockQuantity() %>" min="0" class="tbl-input" style="min-width:70px;"></td>
                        <td>
                            <input type="text" name="imageName" value="<%= p.getImageName() %>"
                                   class="tbl-input" style="min-width:130px;"
                                   placeholder="e.g. prod_apple.png"
                                   title="Leave blank to keep existing image">
                        </td>
                        <td><span class="<%= statusClass %>"><%= statusText %></span></td>
                        <td><button type="submit" class="action-btn btn-edit"> Save</button></td>
                    </form>
                    <td>
                        <form action="AdminProductServlet" method="POST" style="margin:0;">
                            <input type="hidden" name="action" value="delete">
                            <input type="hidden" name="id" value="<%= p.getId() %>">
                            <button type="submit" class="action-btn btn-delete"
                                    onclick="return confirm('Delete &quot;<%= p.getName() %>&quot;?')"> Del</button>
                        </form>
                    </td>
                </tr>
            <%      }
                    } else {
            %>
                <tr><td colspan="8" style="text-align:center;padding:40px;color:#94a3b8;">No products yet. Add your first product above!</td></tr>
            <%  }
                } catch(Exception e) {
                    out.println("<tr><td colspan='8' style='color:red;padding:20px;'>Error: " + e.getMessage() + "</td></tr>");
                }
            %>
            </tbody>
        </table>
        </div>
    </div>
</div>

<footer class="footer">
    <p><strong>FreshCart Admin Panel</strong> &copy; 2026</p>
</footer>
</body>
</html>