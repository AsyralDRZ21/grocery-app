<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="java.util.List"%>
<%@page import="com.freshcart.entity.CustomerOrder"%>
<%@page import="com.freshcart.ejb.OrderBean"%>
<%@page import="com.freshcart.ejb.ReviewBean"%>
<%@page import="javax.naming.InitialContext"%>

<%
    // KOD KUNCI KESELAMATAN ADMIN
    String adminCheck = (String) session.getAttribute("adminLog");
    if (adminCheck == null || !adminCheck.equals("yes")) {
        response.sendRedirect("login.jsp");
        return;
    }

    InitialContext ic = new InitialContext();
    OrderBean orderBean = (OrderBean) ic.lookup("java:module/OrderBean");
    ReviewBean reviewBean = (ReviewBean) ic.lookup("java:module/ReviewBean");

    List<CustomerOrder> allOrders = orderBean.getAllOrders();
    double totalSales = 0;
    int orderCount = 0;

    java.text.SimpleDateFormat sdf = new java.text.SimpleDateFormat("dd/MM/yyyy hh:mm a");
    sdf.setTimeZone(java.util.TimeZone.getTimeZone("Asia/Kuala_Lumpur"));

    if (allOrders != null && !allOrders.isEmpty()) {
        for (CustomerOrder o : allOrders) {
            if (o.getDateCreated() == null || o.getAmount() == null) continue;
            totalSales += o.getAmount().doubleValue();
            orderCount++;
        }
    }

    int totalReviews = 0;
    try {
        List<?> revs = reviewBean.getAllReviews();
        if (revs != null) totalReviews = revs.size();
    } catch (Exception ignored) {}
%>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Admin Dashboard – FreshCart</title>
    <link rel="stylesheet" type="text/css" href="css/style.css">
    <style>
        .admin-nav-card {
            background: white;
            border-radius: var(--radius);
            padding: 22px;
            border: 1px solid #e2e8f0;
            box-shadow: var(--shadow-sm);
            text-decoration: none;
            color: inherit;
            display: flex;
            align-items: center;
            gap: 16px;
            transition: all 0.2s ease;
        }
        .admin-nav-card:hover {
            transform: translateY(-3px);
            box-shadow: var(--shadow-md);
            border-color: #22c55e;
        }
        .admin-nav-icon {
            width: 52px;
            height: 52px;
            border-radius: 12px;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 24px;
        }
    </style>
</head>
<body style="background-color: #f8fafc;">

    <!-- TOP NAVBAR -->
    <nav class="top-nav" style="background:#0f172a;">
        <div class="logo">
            <span class="logo-text" style="color:#22c55e;">FreshCart</span>
            <span style="color:#475569;font-size:13px;margin-left:10px;">/ Admin Panel</span>
        </div>
        <div class="nav-links">
            <a href="admin_dashboard.jsp" style="color:#22c55e;font-weight:700;">Dashboard</a>
            <a href="admin_products.jsp" style="color:#94a3b8;">Products</a>
            <a href="admin_reports.jsp" style="color:#94a3b8;">Reports</a>
            <a href="admin_bestsellers.jsp" style="color:#94a3b8;">Best Sellers</a>
            <a href="admin_feedback.jsp" style="color:#94a3b8;">Customer Feedback</a>
            <a href="index.jsp" style="color:#94a3b8;">View Store</a>
            <a href="LogoutServlet" style="color:#ef4444;">Sign Out</a>
        </div>
    </nav>

    <div class="dashboard-container">
        
        <div class="page-header" style="margin-bottom:24px;">
            <div>
                <h2 style="font-size:26px;font-weight:800;color:#0f172a;">Sales &amp; Operations Overview</h2>
                <p style="color:#94a3b8;font-size:14px;margin-top:4px;">Welcome back, Admin. Quick access to reports, analytics, inventory, and reviews.</p>
            </div>
            <div style="font-size:13px;color:#64748b;background:white;padding:8px 16px;border-radius:8px;border:1px solid #e2e8f0;">
                Today: <strong><%= new java.text.SimpleDateFormat("dd MMMM yyyy").format(new java.util.Date()) %></strong>
            </div>
        </div>

        <!-- QUICK ACCESS FUNCTION CARDS -->
        <div style="display:grid;grid-template-columns:repeat(4,1fr);gap:16px;margin-bottom:28px;">
            
            <!-- REPORTS -->
            <a href="admin_reports.jsp" class="admin-nav-card">
                <div class="admin-nav-icon" style="background:#eff6ff;color:#2563eb;">📊</div>
                <div>
                    <h4 style="font-size:15px;font-weight:700;margin:0 0 2px 0;color:#0f172a;">Sales Reports</h4>
                    <p style="font-size:12px;color:#64748b;margin:0;">Filter by date &amp; type</p>
                </div>
            </a>

            <!-- BEST SELLERS -->
            <a href="admin_bestsellers.jsp" class="admin-nav-card">
                <div class="admin-nav-icon" style="background:#fefce8;color:#ca8a04;">🏆</div>
                <div>
                    <h4 style="font-size:15px;font-weight:700;margin:0 0 2px 0;color:#0f172a;">Best Sellers</h4>
                    <p style="font-size:12px;color:#64748b;margin:0;">Draft sale (paling laku)</p>
                </div>
            </a>

            <!-- FEEDBACK -->
            <a href="admin_feedback.jsp" class="admin-nav-card">
                <div class="admin-nav-icon" style="background:#f0fdf4;color:#16a34a;">💬</div>
                <div>
                    <h4 style="font-size:15px;font-weight:700;margin:0 0 2px 0;color:#0f172a;">Customer Feedback</h4>
                    <p style="font-size:12px;color:#64748b;margin:0;">Manage &amp; delete reviews</p>
                </div>
            </a>

            <!-- PRODUCTS -->
            <a href="admin_products.jsp" class="admin-nav-card">
                <div class="admin-nav-icon" style="background:#fdf2f8;color:#db2777;">📦</div>
                <div>
                    <h4 style="font-size:15px;font-weight:700;margin:0 0 2px 0;color:#0f172a;">Product Catalog</h4>
                    <p style="font-size:12px;color:#64748b;margin:0;">Add, edit &amp; stock</p>
                </div>
            </a>

        </div>

        <!-- REVENUE BANNER -->
        <div style="background: linear-gradient(135deg, #0f172a 0%, #1e293b 100%); color: white; padding: 28px 32px; border-radius: 14px; margin-bottom: 28px; display:flex; justify-content:space-between; align-items:center; box-shadow: 0 4px 14px rgba(0,0,0,0.15);">
            <div>
                <p style="margin: 0; font-size: 14px; color: #94a3b8; text-transform:uppercase; letter-spacing:0.5px; font-weight:600;">Total Store Revenue</p>
                <h1 style="margin: 4px 0 0 0; color: #22c55e; font-size: 38px; font-weight:800;">RM <%= String.format("%.2f", totalSales) %></h1>
            </div>
            <div style="display:flex;gap:36px;text-align:right;">
                <div>
                    <div style="font-size:12px;color:#94a3b8;text-transform:uppercase;font-weight:600;">Total Orders</div>
                    <div style="font-size:24px;font-weight:700;color:white;"><%= orderCount %></div>
                </div>
                <div>
                    <div style="font-size:12px;color:#94a3b8;text-transform:uppercase;font-weight:600;">Customer Reviews</div>
                    <div style="font-size:24px;font-weight:700;color:white;"><%= totalReviews %></div>
                </div>
            </div>
        </div>

        <!-- RECENT ORDERS TABLE -->
        <div class="dashboard-card" style="padding:0;overflow:hidden;">
            <div style="padding:18px 24px;border-bottom:1px solid #e2e8f0;display:flex;justify-content:space-between;align-items:center;">
                <h3 style="margin:0;">Recent Customer Orders</h3>
                <a href="admin_reports.jsp" style="font-size:13px;color:#1a9e5c;text-decoration:none;font-weight:600;">
                    Generate Full Report &rarr;
                </a>
            </div>

            <div style="overflow-x:auto;">
                <table class="data-table" style="margin:0;border:none;">
                    <thead>
                        <tr>
                            <th>Order ID</th>
                            <th>Customer ID</th>
                            <th>Confirmation #</th>
                            <th>Date & Time</th>
                            <th>Revenue (RM)</th>
                        </tr>
                    </thead>
                    <tbody>
                        <%
                            if (allOrders != null && !allOrders.isEmpty()) {
                                for (CustomerOrder o : allOrders) {
                                    if (o.getDateCreated() == null || o.getAmount() == null) continue;
                                    String formattedDate = sdf.format(o.getDateCreated());
                        %>
                        <tr>
                            <td style="font-weight:700;color:#2563eb;">#<%= o.getId() %></td>
                            <td>CUST-<%= o.getCustomerId() %></td>
                            <td style="color: #e67e22; font-weight: bold;"><%= o.getConfirmationNumber() %></td>
                            <td style="font-size: 13px;"><%= formattedDate %></td>
                            <td style="color: #16a34a; font-weight: bold;">RM <%= String.format("%.2f", o.getAmount()) %></td>
                        </tr>
                        <%
                                }
                            } else {
                        %>
                        <tr><td colspan="5" style="text-align:center; padding: 40px; color:#94a3b8;">No customer orders yet. Keep promoting!</td></tr>
                        <%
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
