<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="java.util.List"%>
<%@page import="java.math.BigDecimal"%>
<%@page import="com.freshcart.model.TopProductSale"%>
<%@page import="com.freshcart.ejb.OrderBean"%>
<%@page import="javax.naming.InitialContext"%>
<!DOCTYPE html>
<%
    String adminCheck = (String) session.getAttribute("adminLog");
    if (adminCheck == null || !adminCheck.equals("yes")) {
        response.sendRedirect("login.jsp");
        return;
    }

    String viewMode = request.getParameter("view");
    if (viewMode == null) viewMode = "top"; // 'top' for best sellers, 'slow' for draft sale candidates

    InitialContext ic = new InitialContext();
    OrderBean orderBean = (OrderBean) ic.lookup("java:module/OrderBean");
    List<TopProductSale> productList;

    if ("slow".equals(viewMode)) {
        productList = orderBean.getSlowSellingProducts(50);
    } else {
        productList = orderBean.getTopSellingProducts(50);
    }

    int totalSoldSum = 0;
    double totalRevenueSum = 0.0;
    int chartMaxSold = 0;
    if (productList != null) {
        for (TopProductSale item : productList) {
            totalSoldSum += item.getTotalQuantitySold();
            totalRevenueSum += item.getTotalRevenue().doubleValue();
            if (item.getTotalQuantitySold() > chartMaxSold) {
                chartMaxSold = item.getTotalQuantitySold();
            }
        }
    }
%>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Sales Performance – FreshCart Admin</title>
    <link rel="stylesheet" type="text/css" href="css/style.css">
    <style>
        .tab-btn {
            padding: 10px 20px;
            font-weight: 700;
            font-size: 14px;
            border-radius: 8px;
            text-decoration: none;
            display: inline-flex;
            align-items: center;
            gap: 8px;
            border: 2px solid transparent;
            transition: all 0.2s;
        }
        .tab-btn.active {
            background: #1a9e5c;
            color: white;
        }
        .tab-btn.inactive {
            background: white;
            color: #475569;
            border-color: #e2e8f0;
        }
        .tab-btn.inactive:hover {
            border-color: #cbd5e1;
            background: #f8fafc;
        }
        .product-thumb {
            width: 44px;
            height: 44px;
            border-radius: 8px;
            object-fit: cover;
            background: #f1f5f9;
        }
        .sales-chart-card {
            background: #fff;
            border: 1px solid #e2e8f0;
            border-radius: 14px;
            padding: 22px 24px;
            margin-bottom: 24px;
            box-shadow: var(--shadow-sm);
        }
        .sales-chart-row {
            display: grid;
            grid-template-columns: minmax(120px, 210px) minmax(80px, 1fr) 76px;
            align-items: center;
            gap: 14px;
            margin-top: 15px;
        }
        .sales-chart-name {
            overflow: hidden;
            text-overflow: ellipsis;
            white-space: nowrap;
            color: #334155;
            font-size: 13px;
            font-weight: 650;
        }
        .sales-chart-track {
            height: 18px;
            background: #f1f5f9;
            border-radius: 999px;
            overflow: hidden;
        }
        .sales-chart-bar {
            height: 100%;
            min-width: 5px;
            border-radius: 999px;
            background: linear-gradient(90deg, #16a34a, #4ade80);
        }
        .sales-chart-row.top-1 .sales-chart-bar { background: linear-gradient(90deg, #2563eb, #60a5fa); }
        .sales-chart-row.top-2 .sales-chart-bar { background: linear-gradient(90deg, #7c3aed, #a78bfa); }
        .sales-chart-row.top-3 .sales-chart-bar { background: linear-gradient(90deg, #0f9f75, #34d399); }
        .sales-chart-value {
            text-align: right;
            color: #0f172a;
            font-weight: 800;
            font-size: 13px;
        }
        @media (max-width: 700px) {
            .sales-chart-card { padding: 18px 14px; }
            .sales-chart-row { grid-template-columns: minmax(90px, 1fr) minmax(70px, 1.2fr) 58px; gap: 9px; }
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
        <a href="admin_reports.jsp" style="color:#94a3b8;">Reports</a>
        <a href="admin_bestsellers.jsp" style="color:#22c55e;font-weight:700;">Best Sellers</a>
        <a href="admin_feedback.jsp" style="color:#94a3b8;">Customer Feedback</a>
        <a href="index.jsp" style="color:#94a3b8;">View Store</a>
        <a href="LogoutServlet" style="color:#ef4444;">Sign Out</a>
    </div>
</nav>

<div class="dashboard-container">

    <div class="page-header" style="margin-bottom:20px;">
        <div>
            <h2 style="font-size:26px;font-weight:800;color:#0f172a;">
                <%= "slow".equals(viewMode) ? "Promotion Candidates (Slow-Moving Inventory)" : "Top-Selling Products" %>
            </h2>
            <p style="color:#94a3b8;font-size:14px;margin-top:4px;">
                <%= "slow".equals(viewMode) 
                    ? "Review low-selling products with available inventory when planning promotions."
                    : "Review products ranked by units sold and revenue to support inventory planning." %>
            </p>
        </div>
        <div style="display:flex;gap:12px;">
            <a href="admin_bestsellers.jsp?view=top" class="tab-btn <%= "top".equals(viewMode) ? "active" : "inactive" %>">
                Top-Selling Products
            </a>
            <a href="admin_bestsellers.jsp?view=slow" class="tab-btn <%= "slow".equals(viewMode) ? "active" : "inactive" %>">
                Promotion Candidates
            </a>
        </div>
    </div>

    <!-- STAT CARDS -->
    <div style="display:grid;grid-template-columns:repeat(3,1fr);gap:16px;margin-bottom:24px;">
        <div class="stat-card">
            <h4 style="color:#1a9e5c;"><%= productList != null ? productList.size() : 0 %></h4>
            <p>Products Analyzed</p>
        </div>
        <div class="stat-card">
            <h4 style="color:#2563eb;"><%= totalSoldSum %> units</h4>
            <p>Total Units Sold</p>
        </div>
        <div class="stat-card">
            <h4 style="color:#16a34a;">RM <%= String.format("%.2f", totalRevenueSum) %></h4>
            <p>Total Revenue Contribution</p>
        </div>
    </div>

    <% if (!"slow".equals(viewMode)) { %>
    <!-- TOP SELLERS GRAPH -->
    <section class="sales-chart-card" aria-label="Top selling products chart">
        <div style="display:flex;justify-content:space-between;align-items:flex-start;gap:16px;flex-wrap:wrap;">
            <div>
                <h3 style="margin:0;color:#0f172a;font-size:18px;">Most Purchased Products</h3>
                <p style="margin:5px 0 0;color:#94a3b8;font-size:13px;">Top 10 products ranked by units sold across customer orders</p>
            </div>
            <span style="background:#f0fdf4;color:#15803d;padding:6px 10px;border-radius:50px;font-size:12px;font-weight:700;">Units sold</span>
        </div>
        <% if (productList != null && !productList.isEmpty()) {
            int chartRows = Math.min(10, productList.size());
            for (int chartIndex = 0; chartIndex < chartRows; chartIndex++) {
                TopProductSale chartItem = productList.get(chartIndex);
                int barWidth = chartMaxSold > 0 ? (int) Math.round(chartItem.getTotalQuantitySold() * 100.0 / chartMaxSold) : 0;
        %>
        <div class="sales-chart-row <%= chartIndex < 3 ? "top-" + (chartIndex + 1) : "" %>" title="<%= chartItem.getProductName() %>: <%= chartItem.getTotalQuantitySold() %> units sold">
            <div class="sales-chart-name"><%= chartItem.getProductName() %></div>
            <div class="sales-chart-track" role="img" aria-label="<%= chartItem.getTotalQuantitySold() %> units sold">
                <div class="sales-chart-bar" style="width:<%= barWidth %>%;"></div>
            </div>
            <div class="sales-chart-value"><%= chartItem.getTotalQuantitySold() %> units</div>
        </div>
        <%  }
           } else { %>
        <div style="margin-top:18px;padding:26px;text-align:center;border:1px dashed #cbd5e1;border-radius:10px;color:#64748b;">
            No completed purchases to chart yet.
        </div>
        <% } %>
    </section>
    <% } %>

    <!-- SALES RANKING TABLE -->
    <div class="dashboard-card" style="padding:0;overflow:hidden;">
        <div style="padding:18px 24px;border-bottom:1px solid #e2e8f0;display:flex;justify-content:space-between;align-items:center;">
            <h3 style="margin:0;">
                <%= "slow".equals(viewMode) ? "Clearance & Promotion Recommendations" : "Ranked Sales Performance" %>
            </h3>
            <span style="font-size:13px;color:#94a3b8;">Updated in Real-Time from Customer Orders</span>
        </div>

        <div style="overflow-x:auto;">
            <table class="data-table" style="margin:0;border:none;">
                <thead>
                    <tr>
                        <th style="width:70px;text-align:center;">Rank</th>
                        <th>Product</th>
                        <th>Category</th>
                        <th>Unit Price (RM)</th>
                        <th>Units Sold</th>
                        <th>Total Revenue</th>
                        <th>Current Stock</th>
                        <th>Sales Insight / Action</th>
                    </tr>
                </thead>
                <tbody>
                <%
                    if (productList != null && !productList.isEmpty()) {
                        int rank = 1;
                        for (TopProductSale p : productList) {
                            String rankClass = (rank == 1) ? "rank-1" : ((rank == 2) ? "rank-2" : ((rank == 3) ? "rank-3" : "rank-other"));
                            String rankDisplay = (rank == 1) ? "🥇" : ((rank == 2) ? "🥈" : ((rank == 3) ? "🥉" : "#" + rank));

                            // Image fallback
                            String imgName = p.getImageName();
                            String imgSrc = (imgName != null && !imgName.isEmpty()) ? ("img/" + imgName) : "img/product_vegetables.png";

                            // Insight recommendation
                            String insightBadge;
                            if (p.getTotalQuantitySold() >= 10) {
                                insightBadge = "<span style='background:#dcfce7;color:#16a34a;padding:4px 10px;border-radius:50px;font-size:12px;font-weight:700;'>Top Seller</span>";
                            } else if (p.getTotalQuantitySold() > 0) {
                                insightBadge = "<span style='background:#f0fdf4;color:#15803d;padding:4px 10px;border-radius:50px;font-size:12px;font-weight:600;'>Consistent Demand</span>";
                            } else {
                                insightBadge = "<span style='background:#fee2e2;color:#b91c1c;padding:4px 10px;border-radius:50px;font-size:12px;font-weight:700;'>Promotion Candidate</span>";
                            }
                %>
                    <tr>
                        <td style="text-align:center;">
                            <span class="rank-badge <%= rankClass %>"><%= rankDisplay %></span>
                        </td>
                        <td>
                            <div style="display:flex;align-items:center;gap:12px;">
                                <img src="<%= imgSrc %>" class="product-thumb" alt="<%= p.getProductName() %>"
                                     onerror="this.src='https://images.unsplash.com/photo-1542838132-92c53300491e?w=100&q=80'">
                                <div>
                                    <div style="font-weight:700;color:#0f172a;"><%= p.getProductName() %></div>
                                    <div style="font-size:11px;color:#94a3b8;">PROD-<%= p.getProductId() %></div>
                                </div>
                            </div>
                        </td>
                        <td>
                            <span style="background:#f1f5f9;color:#475569;padding:3px 8px;border-radius:50px;font-size:12px;font-weight:600;">
                                <%= p.getCategory() %>
                            </span>
                        </td>
                        <td style="font-weight:600;">RM <%= String.format("%.2f", p.getPrice()) %></td>
                        <td style="font-weight:800;color:#2563eb;font-size:15px;text-align:center;">
                            <%= p.getTotalQuantitySold() %>
                        </td>
                        <td style="font-weight:800;color:#16a34a;font-size:15px;">
                            RM <%= String.format("%.2f", p.getTotalRevenue()) %>
                        </td>
                        <td>
                            <% if (p.getCurrentStock() <= 0) { %>
                                <span class="stock-out">Out of Stock (0)</span>
                            <% } else if (p.getCurrentStock() <= 5) { %>
                                <span class="stock-low">Low (<%= p.getCurrentStock() %>)</span>
                            <% } else { %>
                                <span class="stock-ok"><%= p.getCurrentStock() %> units</span>
                            <% } %>
                        </td>
                        <td>
                            <%= insightBadge %>
                            <% if (p.getCurrentStock() > 20 && p.getTotalQuantitySold() == 0) { %>
                                <div style="font-size:11px;color:#b91c1c;margin-top:3px;">High stock, 0 sales</div>
                            <% } %>
                        </td>
                    </tr>
                <%
                            rank++;
                        }
                    } else {
                %>
                    <tr>
                        <td colspan="8" style="text-align:center;padding:50px;color:#94a3b8;">
                            <div style="font-size:36px;margin-bottom:10px;">📦</div>
                            <strong>No sales data recorded yet.</strong>
                            <p style="margin:5px 0 0 0;font-size:13px;">As customers checkout items, sales rankings will appear here automatically.</p>
                        </td>
                    </tr>
                <%
                    }
                %>
                </tbody>
            </table>
        </div>
    </div>

</div>

<footer class="footer">
    <p><strong>FreshCart Sales Analytics</strong> &copy; 2026</p>
</footer>
</body>
</html>
