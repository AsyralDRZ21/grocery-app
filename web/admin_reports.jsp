<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="java.util.List"%>
<%@page import="java.util.Date"%>
<%@page import="java.text.SimpleDateFormat"%>
<%@page import="java.math.BigDecimal"%>
<%@page import="com.freshcart.model.SalesReportItem"%>
<%@page import="com.freshcart.ejb.OrderBean"%>
<%@page import="javax.naming.InitialContext"%>
<!DOCTYPE html>
<%
    String adminCheck = (String) session.getAttribute("adminLog");
    if (adminCheck == null || !adminCheck.equals("yes")) {
        response.sendRedirect("login.jsp");
        return;
    }

    String startParam = request.getParameter("startDate");
    String endParam = request.getParameter("endDate");
    String catParam = request.getParameter("category");
    if (catParam == null) catParam = "All";

    SimpleDateFormat inputDf = new SimpleDateFormat("yyyy-MM-dd");
    SimpleDateFormat displayDf = new SimpleDateFormat("dd/MM/yyyy hh:mm a");
    displayDf.setTimeZone(java.util.TimeZone.getTimeZone("Asia/Kuala_Lumpur"));

    Date startDate = null;
    Date endDate = null;
    try {
        if (startParam != null && !startParam.trim().isEmpty()) {
            startDate = inputDf.parse(startParam);
        }
        if (endParam != null && !endParam.trim().isEmpty()) {
            // Set to end of day 23:59:59
            Date parsedEnd = inputDf.parse(endParam);
            endDate = new Date(parsedEnd.getTime() + (24 * 60 * 60 * 1000 - 1000));
        }
    } catch (Exception e) {
    }

    InitialContext ic = new InitialContext();
    OrderBean orderBean = (OrderBean) ic.lookup("java:module/OrderBean");
    List<SalesReportItem> reportItems = orderBean.getSalesReport(startDate, endDate, catParam);

    double totalRevenue = 0;
    int totalUnits = 0;
    java.util.Set<Integer> uniqueOrders = new java.util.HashSet<Integer>();

    if (reportItems != null) {
        for (SalesReportItem item : reportItems) {
            totalRevenue += item.getSubtotal().doubleValue();
            totalUnits += item.getQuantity();
            uniqueOrders.add(item.getOrderId());
        }
    }
    int totalOrdersCount = uniqueOrders.size();
    double avgOrderValue = totalOrdersCount > 0 ? (totalRevenue / totalOrdersCount) : 0.0;
%>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Sales Reports – FreshCart Admin</title>
    <link rel="stylesheet" type="text/css" href="css/style.css">
    <style>
        .report-header {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 24px;
        }
        .stats-summary {
            display: grid;
            grid-template-columns: repeat(4, 1fr);
            gap: 16px;
            margin-bottom: 24px;
        }
        .summary-card {
            background: white;
            border-radius: var(--radius);
            padding: 20px;
            border: 1px solid #e2e8f0;
            box-shadow: var(--shadow-sm);
        }
        .summary-card .label {
            font-size: 13px;
            color: var(--gray-400);
            font-weight: 600;
            margin-bottom: 6px;
            text-transform: uppercase;
        }
        .summary-card .value {
            font-size: 26px;
            font-weight: 800;
            color: var(--dark);
        }
        .print-only-header {
            display: none;
        }
    </style>
</head>
<body style="background:#f8fafc;">

<!-- TOP NAVBAR -->
<nav class="top-nav" style="background:#0f172a;">
    <div class="logo">
        <span class="logo-text" style="color:#22c55e;">FreshCart</span>
        <span style="color:#475569;font-size:13px;margin-left:10px;">/ Admin Panel</span>
    </div>
    <div class="nav-links">
        <a href="admin_dashboard.jsp" style="color:#94a3b8;">Dashboard</a>
        <a href="admin_products.jsp" style="color:#94a3b8;">Products</a>
        <a href="admin_reports.jsp" style="color:#22c55e;font-weight:700;">Reports</a>
        <a href="admin_bestsellers.jsp" style="color:#94a3b8;">Best Sellers</a>
        <a href="admin_feedback.jsp" style="color:#94a3b8;">Customer Feedback</a>
        <a href="index.jsp" style="color:#94a3b8;">View Store</a>
        <a href="LogoutServlet" style="color:#ef4444;">Sign Out</a>
    </div>
</nav>

<div class="dashboard-container">

    <!-- PRINT HEADER (ONLY VISIBLE ON PRINT) -->
    <div class="print-only-header">
        <h1 style="color:#1a9e5c;margin:0;">FreshCart - Official Sales Report</h1>
        <p style="margin:5px 0 0 0;color:#666;font-size:13px;">
            Generated on: <%= new SimpleDateFormat("dd/MM/yyyy HH:mm").format(new Date()) %> |
            Filter: Date [<%= startParam != null && !startParam.isEmpty() ? startParam : "All time" %> to <%= endParam != null && !endParam.isEmpty() ? endParam : "Present" %>] |
            Category: <%= catParam %>
        </p>
    </div>

    <!-- PAGE HEADER -->
    <div class="report-header no-print">
        <div>
            <h2 style="font-size:26px;font-weight:800;color:#0f172a;">📊 Sales & Revenue Reports</h2>
            <p style="color:#94a3b8;font-size:14px;margin-top:4px;">Filter detailed transactions by date range and product category</p>
        </div>
        <div style="display:flex;gap:10px;">
            <button onclick="window.print()" class="btn-secondary">🖨️ Print Report</button>
            <button onclick="exportTableToCSV('freshcart_sales_report.csv')" class="btn-secondary">📥 Export CSV</button>
        </div>
    </div>

    <!-- FILTER FORM -->
    <form method="GET" action="admin_reports.jsp" class="filter-bar no-print">
        <div class="filter-group">
            <label>Start Date</label>
            <input type="date" name="startDate" value="<%= startParam != null ? startParam : "" %>">
        </div>
        <div class="filter-group">
            <label>End Date</label>
            <input type="date" name="endDate" value="<%= endParam != null ? endParam : "" %>">
        </div>
        <div class="filter-group">
            <label>Product Type / Category</label>
            <select name="category">
                <option value="All" <%= "All".equalsIgnoreCase(catParam) ? "selected" : "" %>>All Categories</option>
                <option value="Fruits" <%= "Fruits".equalsIgnoreCase(catParam) ? "selected" : "" %>>🍎 Fruits</option>
                <option value="Vegetables" <%= "Vegetables".equalsIgnoreCase(catParam) ? "selected" : "" %>>🥦 Vegetables</option>
                <option value="Meat" <%= "Meat".equalsIgnoreCase(catParam) ? "selected" : "" %>>🥩 Meat</option>
                <option value="Seafood" <%= "Seafood".equalsIgnoreCase(catParam) ? "selected" : "" %>>🐟 Seafood</option>
                <option value="Dairy" <%= "Dairy".equalsIgnoreCase(catParam) ? "selected" : "" %>>🥛 Dairy &amp; Eggs</option>
                <option value="Bakery" <%= "Bakery".equalsIgnoreCase(catParam) ? "selected" : "" %>>🍞 Bakery</option>
                <option value="Beverages" <%= "Beverages".equalsIgnoreCase(catParam) ? "selected" : "" %>>🧃 Beverages</option>
            </select>
        </div>
        <div>
            <button type="submit" class="btn-filter">🔍 Apply Filter</button>
        </div>
        <div>
            <a href="admin_reports.jsp" class="btn-secondary" style="height:44px;display:flex;align-items:center;">Reset</a>
        </div>
    </form>

    <!-- STATS SUMMARY -->
    <div class="stats-summary">
        <div class="summary-card">
            <div class="label">Filtered Sales Revenue</div>
            <div class="value" style="color:#1a9e5c;">RM <%= String.format("%.2f", totalRevenue) %></div>
        </div>
        <div class="summary-card">
            <div class="label">Items / Units Sold</div>
            <div class="value" style="color:#2563eb;"><%= totalUnits %></div>
        </div>
        <div class="summary-card">
            <div class="label">Total Orders</div>
            <div class="value" style="color:#7c3aed;"><%= totalOrdersCount %></div>
        </div>
        <div class="summary-card">
            <div class="label">Avg Order Value</div>
            <div class="value" style="color:#d97706;">RM <%= String.format("%.2f", avgOrderValue) %></div>
        </div>
    </div>

    <!-- SALES REPORT TABLE -->
    <div class="dashboard-card" style="padding:0;overflow:hidden;">
        <div style="padding:20px 24px;border-bottom:1px solid #e2e8f0;display:flex;justify-content:space-between;align-items:center;">
            <h3 style="margin:0;">Detailed Sales Transactions (<%= reportItems != null ? reportItems.size() : 0 %> line items)</h3>
            <span style="font-size:13px;color:#64748b;">
                Showing: <strong><%= catParam %></strong> | 
                <%= startParam != null && !startParam.isEmpty() ? startParam : "All past dates" %> &rarr; 
                <%= endParam != null && !endParam.isEmpty() ? endParam : "Today" %>
            </span>
        </div>

        <div style="overflow-x:auto;">
            <table class="data-table" id="reportTable" style="margin:0;border:none;">
                <thead>
                    <tr>
                        <th>Order ID</th>
                        <th>Date & Time</th>
                        <th>Customer</th>
                        <th>Product Name</th>
                        <th>Category</th>
                        <th>Unit Price (RM)</th>
                        <th>Quantity</th>
                        <th>Subtotal (RM)</th>
                    </tr>
                </thead>
                <tbody>
                <%
                    if (reportItems != null && !reportItems.isEmpty()) {
                        for (SalesReportItem row : reportItems) {
                %>
                    <tr>
                        <td style="font-weight:700;color:#2563eb;">#<%= row.getOrderId() %></td>
                        <td style="font-size:13px;"><%= row.getDateCreated() != null ? displayDf.format(row.getDateCreated()) : "-" %></td>
                        <td>
                            <strong><%= row.getCustomerName() %></strong>
                            <div style="font-size:11px;color:#94a3b8;">CUST-<%= row.getCustomerId() %></div>
                        </td>
                        <td style="font-weight:600;color:#0f172a;"><%= row.getProductName() %></td>
                        <td>
                            <span style="background:#f1f5f9;color:#475569;padding:3px 10px;border-radius:50px;font-size:12px;font-weight:600;">
                                <%= row.getCategory() %>
                            </span>
                        </td>
                        <td>RM <%= String.format("%.2f", row.getUnitPrice()) %></td>
                        <td style="font-weight:700;color:#0f172a;text-align:center;"><%= row.getQuantity() %></td>
                        <td style="font-weight:700;color:#16a34a;">RM <%= String.format("%.2f", row.getSubtotal()) %></td>
                    </tr>
                <%
                        }
                    } else {
                %>
                    <tr>
                        <td colspan="8" style="text-align:center;padding:50px 20px;color:#94a3b8;">
                            <div style="font-size:36px;margin-bottom:10px;">📉</div>
                            <strong>No sales transactions found for the selected criteria.</strong>
                            <p style="margin:5px 0 0 0;font-size:13px;">Try choosing a broader date range or select "All Categories".</p>
                        </td>
                    </tr>
                <%
                    }
                %>
                </tbody>
                <% if (reportItems != null && !reportItems.isEmpty()) { %>
                <tfoot>
                    <tr style="background:#f8fafc;font-weight:700;border-top:2px solid #cbd5e1;">
                        <td colspan="6" style="text-align:right;padding:16px 18px;font-size:15px;color:#0f172a;">Total Summary:</td>
                        <td style="text-align:center;padding:16px 18px;font-size:16px;color:#2563eb;"><%= totalUnits %> units</td>
                        <td style="padding:16px 18px;font-size:18px;color:#16a34a;">RM <%= String.format("%.2f", totalRevenue) %></td>
                    </tr>
                </tfoot>
                <% } %>
            </table>
        </div>
    </div>

</div>

<footer class="footer no-print">
    <p><strong>FreshCart Admin Reporting System</strong> &copy; 2026</p>
</footer>

<script>
function exportTableToCSV(filename) {
    var csv = [];
    var rows = document.querySelectorAll("#reportTable tr");
    
    for (var i = 0; i < rows.length; i++) {
        var row = [], cols = rows[i].querySelectorAll("td, th");
        for (var j = 0; j < cols.length; j++) {
            var data = cols[j].innerText.replace(/(\r\n|\n|\r)/gm, " ").replace(/(\s\s+)/gm, " ");
            data = data.replace(/"/g, '""');
            row.push('"' + data + '"');
        }
        csv.push(row.join(","));
    }

    var csvFile = new Blob([csv.join("\n")], {type: "text/csv;charset=utf-8;"});
    var downloadLink = document.createElement("a");
    downloadLink.download = filename;
    downloadLink.href = window.URL.createObjectURL(csvFile);
    downloadLink.style.display = "none";
    document.body.appendChild(downloadLink);
    downloadLink.click();
    document.body.removeChild(downloadLink);
}
</script>
</body>
</html>
