<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="java.util.List"%>
<%@page import="java.text.SimpleDateFormat"%>
<%@page import="com.freshcart.entity.ProductReview"%>
<%@page import="com.freshcart.entity.Product"%>
<%@page import="com.freshcart.ejb.ReviewBean"%>
<%@page import="com.freshcart.ejb.ProductBean"%>
<%@page import="javax.naming.InitialContext"%>
<!DOCTYPE html>
<%
    String adminCheck = (String) session.getAttribute("adminLog");
    if (adminCheck == null || !adminCheck.equals("yes")) {
        response.sendRedirect("login.jsp");
        return;
    }

    String status = request.getParameter("status");
    String ratingFilter = request.getParameter("rating");

    InitialContext ic = new InitialContext();
    ReviewBean reviewBean = (ReviewBean) ic.lookup("java:module/ReviewBean");
    ProductBean productBean = (ProductBean) ic.lookup("java:module/ProductBean");

    List<ProductReview> allReviews = reviewBean.getAllReviews();

    // Summary calculations
    int totalReviews = allReviews != null ? allReviews.size() : 0;
    double sumRatings = 0;
    int count5Star = 0, countLowStar = 0;

    if (allReviews != null) {
        for (ProductReview r : allReviews) {
            sumRatings += r.getRating();
            if (r.getRating() >= 5) count5Star++;
            if (r.getRating() <= 2) countLowStar++;
        }
    }
    double overallAvg = totalReviews > 0 ? (Math.round((sumRatings / totalReviews) * 10.0) / 10.0) : 0.0;

    SimpleDateFormat df = new SimpleDateFormat("dd/MM/yyyy hh:mm a");
    df.setTimeZone(java.util.TimeZone.getTimeZone("Asia/Kuala_Lumpur"));
%>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Customer Feedback Management – FreshCart Admin</title>
    <link rel="stylesheet" type="text/css" href="css/style.css">
    <style>
        .star-gold { color: #f59e0b; font-size: 15px; }
        .star-gray { color: #cbd5e1; font-size: 15px; }
        .rating-badge {
            display: inline-flex;
            align-items: center;
            gap: 4px;
            padding: 3px 10px;
            border-radius: 50px;
            font-size: 12px;
            font-weight: 700;
        }
        .rating-high { background: #dcfce7; color: #15803d; }
        .rating-mid  { background: #fef3c7; color: #b45309; }
        .rating-low  { background: #fee2e2; color: #b91c1c; }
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
        <a href="admin_bestsellers.jsp" style="color:#94a3b8;">Best Sellers</a>
        <a href="admin_feedback.jsp" style="color:#22c55e;font-weight:700;">Customer Feedback</a>
        <a href="index.jsp" style="color:#94a3b8;">View Store</a>
        <a href="LogoutServlet" style="color:#ef4444;">Sign Out</a>
    </div>
</nav>

<div class="dashboard-container">

    <!-- NOTIFICATIONS -->
    <% if ("deleted".equals(status)) { %>
        <div class="success-msg">
            ✅ Customer feedback/review has been successfully deleted.
        </div>
    <% } else if ("error".equals(status)) { %>
        <div class="error-msg">
            ❌ Failed to delete review. Please try again.
        </div>
    <% } %>

    <div class="page-header" style="margin-bottom:20px;">
        <div>
            <h2 style="font-size:26px;font-weight:800;color:#0f172a;">💬 Customer Feedback & Reviews</h2>
            <p style="color:#94a3b8;font-size:14px;margin-top:4px;">Monitor customer sentiment, ratings, and moderate or delete inappropriate reviews</p>
        </div>
        <div style="display:flex;gap:8px;">
            <a href="admin_feedback.jsp" class="btn-secondary <%= (ratingFilter == null || ratingFilter.isEmpty()) ? "style='border-color:#1a9e5c;'" : "" %>">
                All Reviews (<%= totalReviews %>)
            </a>
            <a href="admin_feedback.jsp?rating=low" class="btn-secondary" style="color:#b91c1c;">
                ⚠️ Low Ratings (1-2★) (<%= countLowStar %>)
            </a>
            <a href="admin_feedback.jsp?rating=5" class="btn-secondary" style="color:#15803d;">
                ⭐ 5 Stars Only (<%= count5Star %>)
            </a>
        </div>
    </div>

    <!-- STATS SUMMARY -->
    <div style="display:grid;grid-template-columns:repeat(4,1fr);gap:16px;margin-bottom:24px;">
        <div class="stat-card">
            <h4 style="color:#1a9e5c;"><%= totalReviews %></h4>
            <p>Total Reviews</p>
        </div>
        <div class="stat-card">
            <h4 style="color:#f59e0b;">★ <%= String.format("%.1f", overallAvg) %> / 5.0</h4>
            <p>Overall Store Rating</p>
        </div>
        <div class="stat-card">
            <h4 style="color:#16a34a;"><%= count5Star %></h4>
            <p>5-Star Reviews</p>
        </div>
        <div class="stat-card">
            <h4 style="color:#ef4444;"><%= countLowStar %></h4>
            <p>Critical / Low Reviews</p>
        </div>
    </div>

    <!-- REVIEWS TABLE -->
    <div class="dashboard-card" style="padding:0;overflow:hidden;">
        <div style="padding:18px 24px;border-bottom:1px solid #e2e8f0;display:flex;justify-content:space-between;align-items:center;">
            <h3 style="margin:0;">Customer Feedback Records</h3>
            <span style="font-size:13px;color:#94a3b8;">
                <%= "low".equals(ratingFilter) ? "Showing: 1 & 2 Star Critical Feedback" : ("5".equals(ratingFilter) ? "Showing: 5-Star Reviews" : "Showing: All Feedback") %>
            </span>
        </div>

        <div style="overflow-x:auto;">
            <table class="data-table" style="margin:0;border:none;">
                <thead>
                    <tr>
                        <th style="width:60px;">#ID</th>
                        <th>Product</th>
                        <th>Customer</th>
                        <th>Rating</th>
                        <th>Comment / Feedback</th>
                        <th>Date Posted</th>
                        <th style="text-align:center;">Action</th>
                    </tr>
                </thead>
                <tbody>
                <%
                    boolean hasItems = false;
                    if (allReviews != null && !allReviews.isEmpty()) {
                        for (ProductReview rev : allReviews) {
                            // Apply filter
                            if ("low".equals(ratingFilter) && rev.getRating() > 2) continue;
                            if ("5".equals(ratingFilter) && rev.getRating() != 5) continue;
                            hasItems = true;

                            Product prod = productBean.getProductById(rev.getProductId());
                            String prodName = (prod != null) ? prod.getName() : ("Product #" + rev.getProductId());

                            String badgeClass = rev.getRating() >= 4 ? "rating-high" : (rev.getRating() == 3 ? "rating-mid" : "rating-low");
                %>
                    <tr>
                        <td style="font-weight:700;color:#94a3b8;">#<%= rev.getId() %></td>
                        <td>
                            <strong style="color:#0f172a;"><%= prodName %></strong>
                            <div style="font-size:11px;color:#94a3b8;">PROD-<%= rev.getProductId() %></div>
                        </td>
                        <td>
                            <strong><%= rev.getCustomerName() %></strong>
                            <div style="font-size:11px;color:#94a3b8;">CUST-<%= rev.getCustomerId() %></div>
                        </td>
                        <td>
                            <span class="rating-badge <%= badgeClass %>">
                                <span>★ <%= rev.getRating() %>.0</span>
                            </span>
                            <div style="margin-top:3px;">
                                <% for (int s = 1; s <= 5; s++) { %>
                                    <span class="<%= s <= rev.getRating() ? "star-gold" : "star-gray" %>">★</span>
                                <% } %>
                            </div>
                        </td>
                        <td style="max-width:320px;line-height:1.4;">
                            <div style="color:#334155;font-size:14px;">
                                <%= (rev.getComments() != null && !rev.getComments().trim().isEmpty()) 
                                    ? rev.getComments() 
                                    : "<em style='color:#94a3b8;'>No written comment provided.</em>" %>
                            </div>
                        </td>
                        <td style="font-size:13px;color:#64748b;white-space:nowrap;">
                            <%= rev.getDatePosted() != null ? df.format(rev.getDatePosted()) : "-" %>
                        </td>
                        <td style="text-align:center;">
                            <form action="AdminFeedbackServlet" method="POST" style="margin:0;"
                                  onsubmit="return confirm('Are you sure you want to permanently delete this customer review?');">
                                <input type="hidden" name="action" value="delete">
                                <input type="hidden" name="id" value="<%= rev.getId() %>">
                                <button type="submit" class="action-btn btn-delete" title="Delete Review">
                                    🗑️ Delete
                                </button>
                            </form>
                        </td>
                    </tr>
                <%
                        }
                    }
                    if (!hasItems) {
                %>
                    <tr>
                        <td colspan="7" style="text-align:center;padding:50px 20px;color:#94a3b8;">
                            <div style="font-size:36px;margin-bottom:10px;">💬</div>
                            <strong>No feedback matching this filter.</strong>
                            <p style="margin:5px 0 0 0;font-size:13px;">Customer ratings and comments will be listed here.</p>
                        </td>
                    </tr>
                <% } %>
                </tbody>
            </table>
        </div>
    </div>

</div>

<footer class="footer">
    <p><strong>FreshCart Customer Experience Management</strong> &copy; 2026</p>
</footer>
</body>
</html>
