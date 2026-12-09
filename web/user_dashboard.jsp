<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="com.freshcart.entity.Customer"%>
<%@page import="com.freshcart.entity.CustomerOrder"%>
<%@page import="com.freshcart.ejb.OrderBean"%>
<%@page import="java.util.List"%>
<%@page import="java.text.SimpleDateFormat"%>
<%@page import="javax.naming.InitialContext"%>
<%@page import="com.freshcart.ejb.ReviewBean"%>
<%@page import="com.freshcart.entity.Review"%>
<%@page import="java.util.HashMap"%>
<%@page import="java.util.Map"%>
<%!
    private String escHtml(String input) {
        if (input == null) return "";
        return input.replace("&", "&amp;")
                    .replace("<", "&lt;")
                    .replace(">", "&gt;")
                    .replace("\"", "&quot;")
                    .replace("'", "&#39;");
    }
%>
<!DOCTYPE html>
<%
    Customer user = (Customer) session.getAttribute("currentCustomer");
    if (user == null) { response.sendRedirect("login.jsp"); return; }
%>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>My Account  FreshCart</title>
    <link rel="stylesheet" type="text/css" href="css/style.css">
    <style>
        .dashboard-hero {
            background: linear-gradient(135deg, #0f172a 0%, #1a9e5c 100%);
            padding: 40px 48px; color: white; margin-bottom: 32px;
        }
        .dashboard-hero h2 { font-size: 26px; font-weight: 800; margin-bottom: 4px; }
        .dashboard-hero p  { color: rgba(255,255,255,0.7); font-size: 14px; }
        .stats-row { display: grid; grid-template-columns: repeat(3,1fr); gap: 16px; margin-bottom: 28px; }
        .stat-card { background: white; border-radius: 14px; padding: 20px 24px;
                     box-shadow: 0 2px 8px rgba(0,0,0,0.07); border: 1px solid #e2e8f0; text-align: center; }
        .stat-card h4 { font-size: 30px; font-weight: 800; color: #1a9e5c; margin-bottom: 4px; }
        .stat-card p  { font-size: 13px; color: #94a3b8; }
        .order-card { background: white; border-radius: 14px; margin-bottom: 16px;
                      box-shadow: 0 2px 8px rgba(0,0,0,0.07); border: 1px solid #e2e8f0;
                      overflow: hidden; transition: transform 0.2s, box-shadow 0.2s; }
        .order-card:hover { transform: translateY(-2px); box-shadow: 0 6px 20px rgba(0,0,0,0.1); }
        .order-header { display: flex; justify-content: space-between; align-items: center;
                        padding: 16px 24px; border-bottom: 1px solid #f1f5f9; }
        .order-id { font-size: 13px; color: #94a3b8; }
        .order-id span { font-weight: 800; color: #0f172a; font-size: 15px; }
        .confirm-num { background: #dcfce7; color: #16a34a; padding: 4px 14px;
                       border-radius: 50px; font-size: 13px; font-weight: 700; }
        .order-body { display: flex; justify-content: space-between; align-items: center;
                      padding: 16px 24px; }
        .order-meta { display: flex; gap: 32px; }
        .meta-item p  { font-size: 11px; color: #94a3b8; font-weight: 600;
                        text-transform: uppercase; letter-spacing: 0.5px; margin-bottom: 4px; }
        .meta-item h5 { font-size: 15px; font-weight: 700; color: #0f172a; }
        .status-badge { background: #f0fdf4; color: #16a34a; padding: 8px 16px;
                        border-radius: 8px; font-size: 13px; font-weight: 600;
                        border: 1px solid #bbf7d0; }
        .empty-orders { text-align: center; padding: 60px 24px; background: white;
                        border-radius: 14px; border: 2px dashed #e2e8f0; }
        .empty-orders .icon { font-size: 56px; margin-bottom: 16px; }
        .page-wrap { max-width: 860px; margin: 0 auto; padding: 0 24px 48px; }
        .section-title { font-size: 18px; font-weight: 800; color: #0f172a;
                         margin-bottom: 16px; display: flex; align-items: center; gap: 8px; }
        .order-number { font-size: 11px; color: #94a3b8; margin-top: 2px; }
    </style>
</head>
<body style="background:#f8fafc;">

<!-- NAVBAR -->
<nav class="top-nav">
    <div class="logo">
        <a href="index.jsp" style="text-decoration:none;"><span class="logo-text"> FreshCart</span></a>
    </div>
    <div class="nav-links">
        <a href="index.jsp"> Shop</a>
        <a href="cart.jsp">🛒 Cart</a>
        <a href="LogoutServlet" style="color:#ef4444;">Sign Out</a>
    </div>
</nav>

<!-- HERO HEADER -->
<div class="dashboard-hero">
    <h2> Welcome back, <%= user.getName() %>!</h2>
    <p> <%= user.getEmail() %> &nbsp;|&nbsp; 📱 <%= user.getPhone() != null ? user.getPhone() : "—" %></p>
</div>

<div class="page-wrap">
<%
    InitialContext ic = new InitialContext();
    OrderBean orderBean = (OrderBean) ic.lookup("java:module/OrderBean");
    List<CustomerOrder> myOrders = orderBean.getCustomerOrders(user.getId());
    ReviewBean reviewBean = (ReviewBean) ic.lookup("java:module/ReviewBean");

    Map<Integer, Review> myReviewMap = new HashMap<Integer, Review>();
    List<Review> myReviews = reviewBean.getCustomerReviews(user.getId());
    if (myReviews != null) {
        for (Review r : myReviews) {
            if (r.getCustomerOrderId() != null) {
                myReviewMap.put(r.getCustomerOrderId(), r);
            }
        }
    }

    int totalOrders = (myOrders != null) ? myOrders.size() : 0;
    double totalSpent = 0;
    if (myOrders != null) {
        for (CustomerOrder o : myOrders) {
            if (o.getAmount() != null) totalSpent += o.getAmount().doubleValue();
        }
    }
    SimpleDateFormat sdf = new SimpleDateFormat("dd MMM yyyy, hh:mm a");
%>

    <!-- STATS -->
    <div class="stats-row">
        <div class="stat-card">
            <h4><%= totalOrders %></h4>
            <p> Total Orders</p>
        </div>
        <div class="stat-card">
            <h4>RM <%= String.format("%.2f", totalSpent) %></h4>
            <p> Total Spent</p>
        </div>
        <div class="stat-card">
            <h4><%= totalOrders > 0 ? "Active" : "New" %></h4>
            <p> Account Status</p>
        </div>
    </div>

    <!-- ORDER HISTORY -->
    <%
        String reviewMessage = request.getParameter("review");
        if ("success".equals(reviewMessage)) {
    %>
        <div style="background:#dcfce7;color:#166534;padding:14px;border-radius:8px;margin-bottom:20px;">
            ✅ Your review has been submitted successfully!
        </div>
    <%
        } else if ("failed".equals(reviewMessage)) {
    %>
        <div style="background:#fee2e2;color:#991b1b;padding:14px;border-radius:8px;margin-bottom:20px;">
            ❌ Unable to submit your review. Please try again.
        </div>
    <%
        }
    %>
    
    <%
        String writeReviewId = request.getParameter("writeReview");

        if (writeReviewId != null) {
            try {
                int selectedOrderId = Integer.parseInt(writeReviewId);

                boolean orderBelongsToCustomer = false;

                if (myOrders != null) {
                    for (CustomerOrder order : myOrders) {
                        if (order.getId() != null &&
                            order.getId().intValue() == selectedOrderId) {
                            orderBelongsToCustomer = true;
                            break;
                        }
                    }
                }

                if (orderBelongsToCustomer &&
                    !reviewBean.hasReviewed(selectedOrderId)) {
    %>

    <div style="background:white;padding:25px;border-radius:12px;margin-bottom:25px;border:1px solid #e5e7eb;">

        <h2 style="color:#166534;margin-top:0;">⭐ Write a Review</h2>

        <p>Order #<%= selectedOrderId %></p>

        <form action="ReviewServlet" method="POST">

            <input type="hidden" name="orderId"
                   value="<%= selectedOrderId %>">

            <label style="font-weight:700;">Your Rating</label>

            <div style="margin:12px 0;">
                <% for (int i = 1; i <= 5; i++) { %>
                    <label style="margin-right:12px;">
                        <input type="radio" name="rating"
                               value="<%= i %>" required>
                        <%= i %> ⭐
                    </label>
                <% } %>
            </div>

            <label style="font-weight:700;">Your Feedback</label>

            <textarea name="reviewText"
                      rows="5"
                      required
                      maxlength="2000"
                      placeholder="Share your shopping experience..."
                      style="width:100%;padding:12px;margin-top:10px;border:1px solid #d1d5db;border-radius:8px;box-sizing:border-box;"></textarea>

            <div style="margin-top:18px;">

                <button type="submit"
                        style="background:#1a9e5c;color:white;padding:11px 22px;border:none;border-radius:8px;cursor:pointer;font-weight:700;">
                    Submit Review
                </button>

                <a href="user_dashboard.jsp"
                   style="margin-left:12px;color:#6b7280;text-decoration:none;">
                    Cancel
                </a>

            </div>

        </form>

    </div>

    <%
                }
            } catch (NumberFormatException e) {
                // Invalid order ID
            }
        }
    %>
    
    <div class="section-title"> Purchase History</div>
    
    <% if (myOrders != null && !myOrders.isEmpty()) {
        for (CustomerOrder o : myOrders) {
            String dateStr = (o.getDateCreated() != null) ? sdf.format(o.getDateCreated()) : "—";
            boolean alreadyReviewed = reviewBean.hasReviewed(o.getId());
    %>
    <div class="order-card">
        <div class="order-header">
            <div>
                <div class="order-id">Order <span>#<%= o.getId() %></span></div>
                <div class="order-number">Placed on <%= dateStr %></div>
            </div>
            <span class="confirm-num">FC-<%= o.getConfirmationNumber() %></span>
        </div>
        <div class="order-body">
            <div class="order-meta">
                <div class="meta-item">
                    <p>Date & Time</p>
                    <h5><%= dateStr %></h5>
                </div>
                <div class="meta-item">
                    <p>Total Amount</p>
                    <h5 style="color:#1a9e5c;">RM <%= String.format("%.2f", o.getAmount()) %></h5>
                </div>
                <div class="meta-item">
                    <p>Confirmation</p>
                    <h5>#<%= o.getConfirmationNumber() %></h5>
                </div>
            </div>
            <div class="status-badge">✅ Delivered</div>
        </div>
             <div style="padding:0 24px 18px;">

                <%
                    Review existingReview = myReviewMap.get(o.getId());
                    if (alreadyReviewed) {
                %>
                    <div style="background:#f8fafc;border:1px solid #e2e8f0;border-radius:10px;padding:12px 16px;">
                        <div style="display:flex;justify-content:space-between;align-items:center;margin-bottom:6px;flex-wrap:wrap;gap:8px;">
                            <span style="background:#eff6ff;color:#2563eb;padding:5px 12px;border-radius:8px;font-size:12px;font-weight:700;">
                                ✓ Reviewed
                            </span>
                            <% if (existingReview != null && existingReview.getRating() != null) { %>
                                <span style="color:#f59e0b;font-size:14px;font-weight:700;">
                                    <% for (int s = 1; s <= 5; s++) { %><%= s <= existingReview.getRating() ? "★" : "☆" %><% } %>
                                    <span style="color:#0f172a;font-size:12px;margin-left:4px;"><%= existingReview.getRating() %>.0</span>
                                </span>
                            <% } %>
                        </div>
                        <% if (existingReview != null && existingReview.getReviewText() != null) { %>
                            <p style="margin:4px 0 0;font-size:13px;color:#334155;"><%= escHtml(existingReview.getReviewText()) %></p>
                        <% } %>
                        <% if (existingReview != null && existingReview.getAdminReply() != null && !existingReview.getAdminReply().trim().isEmpty()) { %>
                            <div style="margin-top:8px;padding:8px 12px;background:#f0fdf4;border-left:3px solid #1a9e5c;border-radius:6px;font-size:12px;color:#1e293b;">
                                <strong style="color:#15803d;">Store Admin Reply:</strong>
                                <%= escHtml(existingReview.getAdminReply()) %>
                            </div>
                        <% } %>
                    </div>
                <% } else { %>
                    <div style="text-align:right;">
                        <a href="user_dashboard.jsp?writeReview=<%= o.getId() %>"
                            style="display:inline-block;background:#1a9e5c;color:white;padding:9px 18px;border-radius:8px;text-decoration:none;font-size:13px;font-weight:700;">
                             ⭐ Write a Review
                        </a>
                    </div>
                <% } %>

            </div> 
    </div>
    <% } } else { %>
    <div class="empty-orders">
        <div class="icon">🛒</div>
        <h3 style="font-weight:800;color:#0f172a;margin-bottom:8px;">No orders yet!</h3>
        <p style="color:#94a3b8;margin-bottom:24px;">Start shopping to see your purchase history here.</p>
        <a href="index.jsp" class="btn-primary" style="text-decoration:none;">Browse Products →</a>
    </div>
    <% } %>

</div>

<footer class="footer">
    <p><strong>FreshCart</strong> &copy; 2026 &nbsp;|&nbsp; My Account</p>
</footer>
</body>
</html>