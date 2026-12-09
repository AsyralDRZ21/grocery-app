<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="java.util.ArrayList"%>
<%@page import="java.util.List"%>
<%@page import="java.text.SimpleDateFormat"%>
<%@page import="com.freshcart.entity.Review"%>
<%@page import="com.freshcart.ejb.ReviewBean"%>
<%@page import="javax.naming.InitialContext"%>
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
    String adminCheck = (String) session.getAttribute("adminLog");
    if (adminCheck == null || !"yes".equals(adminCheck)) {
        response.sendRedirect("login.jsp");
        return;
    }

    String status = request.getParameter("status");
    String countParam = request.getParameter("count");
    String ratingFilter = request.getParameter("rating");
    String replyStatusFilter = request.getParameter("replyStatus");
    String searchQuery = request.getParameter("q");

    if (ratingFilter == null) ratingFilter = "";
    if (replyStatusFilter == null) replyStatusFilter = "";
    if (searchQuery == null) searchQuery = "";
    String qLower = searchQuery.trim().toLowerCase();

    InitialContext ic = new InitialContext();
    ReviewBean reviewBean = (ReviewBean) ic.lookup("java:module/ReviewBean");

    List<Review> allReviews = reviewBean.getAllReviews();
    if (allReviews == null) {
        allReviews = new ArrayList<Review>();
    }

    // Summary calculations across all reviews
    int totalReviews = allReviews.size();
    double sumRatings = 0;
    int count5Star = 0;
    int countLowStar = 0;
    int countReplied = 0;
    int countUnreplied = 0;

    for (Review r : allReviews) {
        int rat = r.getRating() != null ? r.getRating().intValue() : 0;
        sumRatings += rat;
        if (rat >= 5) count5Star++;
        if (rat > 0 && rat <= 2) countLowStar++;
        boolean hasReply = r.getAdminReply() != null && !r.getAdminReply().trim().isEmpty();
        if (hasReply) countReplied++;
        else countUnreplied++;
    }
    double overallAvg = totalReviews > 0 ? (Math.round((sumRatings / totalReviews) * 10.0) / 10.0) : 0.0;

    // Apply search + filters
    List<Review> filteredReviews = new ArrayList<Review>();
    for (Review rev : allReviews) {
        int rat = rev.getRating() != null ? rev.getRating().intValue() : 0;
        boolean hasReply = rev.getAdminReply() != null && !rev.getAdminReply().trim().isEmpty();

        if ("low".equals(ratingFilter) && rat > 2) continue;
        if ("5".equals(ratingFilter) && rat != 5) continue;
        if ("4".equals(ratingFilter) && rat != 4) continue;
        if ("3".equals(ratingFilter) && rat != 3) continue;

        if ("replied".equals(replyStatusFilter) && !hasReply) continue;
        if ("unreplied".equals(replyStatusFilter) && hasReply) continue;

        if (!qLower.isEmpty()) {
            String custName = rev.getCustomerName() != null ? rev.getCustomerName().toLowerCase() : "";
            String comment = rev.getReviewText() != null ? rev.getReviewText().toLowerCase() : "";
            String reply = rev.getAdminReply() != null ? rev.getAdminReply().toLowerCase() : "";
            String prods = rev.getOrderedProductsSummary() != null ? rev.getOrderedProductsSummary().toLowerCase() : "";
            String orderStr = rev.getCustomerOrderId() != null ? ("#" + rev.getCustomerOrderId()) : "";

            boolean matches = custName.contains(qLower)
                    || comment.contains(qLower)
                    || reply.contains(qLower)
                    || prods.contains(qLower)
                    || orderStr.contains(qLower);
            if (!matches) continue;
        }

        filteredReviews.add(rev);
    }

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
        .filter-pill-active {
            border-color: #1a9e5c !important;
            background: #f0fdf4 !important;
            color: #15803d !important;
        }
        .admin-reply-box {
            margin-top: 10px;
            padding: 10px 12px;
            background: #f0fdf4;
            border-left: 3px solid #1a9e5c;
            border-radius: 6px;
            font-size: 13px;
            color: #1e293b;
        }
        .admin-reply-header {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 4px;
            font-size: 11px;
            font-weight: 700;
            color: #15803d;
            text-transform: uppercase;
            letter-spacing: 0.4px;
        }
        .reply-form-box {
            margin-top: 10px;
            padding: 12px;
            background: #f8fafc;
            border: 1px solid #cbd5e1;
            border-radius: 8px;
        }
        .btn-reply {
            background: #2563eb;
            color: white;
        }
        .btn-reply:hover {
            background: #1d4ed8;
        }
        .btn-ghost-sm {
            background: transparent;
            border: 1px solid #cbd5e1;
            color: #475569;
            padding: 4px 10px;
            border-radius: 6px;
            font-size: 12px;
            font-weight: 600;
            cursor: pointer;
            width: auto;
            margin: 0;
        }
        .btn-ghost-sm:hover {
            background: #f1f5f9;
        }
        .btn-danger-sm {
            background: #fef2f2;
            border: 1px solid #fecaca;
            color: #b91c1c;
            padding: 4px 10px;
            border-radius: 6px;
            font-size: 12px;
            font-weight: 600;
            cursor: pointer;
            width: auto;
            margin: 0;
        }
        .btn-danger-sm:hover {
            background: #fee2e2;
        }
        .bulk-bar {
            display: flex;
            align-items: center;
            justify-content: space-between;
            padding: 12px 24px;
            background: #f8fafc;
            border-bottom: 1px solid #e2e8f0;
            gap: 12px;
            flex-wrap: wrap;
        }
        .prod-pill {
            display: inline-block;
            background: #f1f5f9;
            color: #475569;
            padding: 2px 8px;
            border-radius: 6px;
            font-size: 11px;
            font-weight: 600;
            margin-top: 4px;
            line-height: 1.4;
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
    <% } else if ("bulk_deleted".equals(status)) { %>
        <div class="success-msg">
            ✅ Successfully deleted <%= escHtml(countParam != null ? countParam : "selected") %> customer feedback record(s).
        </div>
    <% } else if ("replied".equals(status)) { %>
        <div class="success-msg">
            ✅ Your admin reply has been saved successfully.
        </div>
    <% } else if ("reply_deleted".equals(status)) { %>
        <div class="success-msg">
            ✅ Admin reply has been removed.
        </div>
    <% } else if ("invalid_reply".equals(status)) { %>
        <div class="error-msg">
            ❌ Reply message cannot be empty. Please write a response before saving.
        </div>
    <% } else if ("none_selected".equals(status)) { %>
        <div class="error-msg">
            ⚠️ No reviews were selected for bulk deletion.
        </div>
    <% } else if ("notfound".equals(status)) { %>
        <div class="error-msg">
            ❌ Feedback record not found. It may have already been deleted.
        </div>
    <% } else if ("error".equals(status)) { %>
        <div class="error-msg">
            ❌ Failed to process feedback action. Please try again.
        </div>
    <% } %>

    <div class="page-header" style="margin-bottom:20px;flex-wrap:wrap;gap:12px;">
        <div>
            <h2 style="font-size:26px;font-weight:800;color:#0f172a;">💬 Customer Feedback &amp; Reviews</h2>
            <p style="color:#94a3b8;font-size:14px;margin-top:4px;">Monitor customer sentiment, reply to feedback, and moderate or delete reviews</p>
        </div>
        <div style="display:flex;gap:8px;flex-wrap:wrap;">
            <a href="admin_feedback.jsp" class="btn-secondary <%= (ratingFilter.isEmpty() && replyStatusFilter.isEmpty()) ? "filter-pill-active" : "" %>">
                All Reviews (<%= totalReviews %>)
            </a>
            <a href="admin_feedback.jsp?replyStatus=unreplied" class="btn-secondary <%= "unreplied".equals(replyStatusFilter) ? "filter-pill-active" : "" %>" style="color:#2563eb;">
                📩 Needs Reply (<%= countUnreplied %>)
            </a>
            <a href="admin_feedback.jsp?rating=low" class="btn-secondary <%= "low".equals(ratingFilter) ? "filter-pill-active" : "" %>" style="color:#b91c1c;">
                ⚠️ Low Ratings (1-2★) (<%= countLowStar %>)
            </a>
            <a href="admin_feedback.jsp?rating=5" class="btn-secondary <%= "5".equals(ratingFilter) ? "filter-pill-active" : "" %>" style="color:#15803d;">
                ⭐ 5 Stars (<%= count5Star %>)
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
            <h4 style="color:#2563eb;"><%= countReplied %> / <%= totalReviews %></h4>
            <p>Replied by Admin</p>
        </div>
        <div class="stat-card">
            <h4 style="color:#ef4444;"><%= countLowStar %></h4>
            <p>Critical / Low Reviews</p>
        </div>
    </div>

    <!-- SEARCH & FILTER BAR -->
    <form method="GET" action="admin_feedback.jsp" class="filter-bar">
        <div class="filter-group" style="flex:2;min-width:220px;">
            <label>Search Feedback</label>
            <input type="text" name="q" value="<%= escHtml(searchQuery) %>"
                   placeholder="Customer name, product, comment, or #order ID...">
        </div>
        <div class="filter-group">
            <label>Rating</label>
            <select name="rating">
                <option value="" <%= ratingFilter.isEmpty() ? "selected" : "" %>>All Ratings</option>
                <option value="5" <%= "5".equals(ratingFilter) ? "selected" : "" %>>5 Stars</option>
                <option value="4" <%= "4".equals(ratingFilter) ? "selected" : "" %>>4 Stars</option>
                <option value="3" <%= "3".equals(ratingFilter) ? "selected" : "" %>>3 Stars</option>
                <option value="low" <%= "low".equals(ratingFilter) ? "selected" : "" %>>Low (1-2 Stars)</option>
            </select>
        </div>
        <div class="filter-group">
            <label>Reply Status</label>
            <select name="replyStatus">
                <option value="" <%= replyStatusFilter.isEmpty() ? "selected" : "" %>>All Statuses</option>
                <option value="unreplied" <%= "unreplied".equals(replyStatusFilter) ? "selected" : "" %>>Needs Reply</option>
                <option value="replied" <%= "replied".equals(replyStatusFilter) ? "selected" : "" %>>Replied</option>
            </select>
        </div>
        <div>
            <button type="submit" class="btn-filter" style="margin-top:0;width:auto;">🔍 Filter</button>
        </div>
        <div>
            <a href="admin_feedback.jsp" class="btn-secondary" style="height:44px;display:inline-flex;align-items:center;">Reset</a>
        </div>
    </form>

    <!-- REVIEWS TABLE -->
    <div class="dashboard-card" style="padding:0;overflow:hidden;">
        <div style="padding:18px 24px;border-bottom:1px solid #e2e8f0;display:flex;justify-content:space-between;align-items:center;flex-wrap:wrap;gap:10px;">
            <h3 style="margin:0;">Customer Feedback Records (<%= filteredReviews.size() %>)</h3>
            <span style="font-size:13px;color:#94a3b8;">
                <%= "low".equals(ratingFilter) ? "Showing: 1 & 2 Star Critical Feedback"
                    : ("5".equals(ratingFilter) ? "Showing: 5-Star Reviews"
                    : ("4".equals(ratingFilter) ? "Showing: 4-Star Reviews"
                    : ("3".equals(ratingFilter) ? "Showing: 3-Star Reviews"
                    : "Showing: All Ratings"))) %>
                <%= "unreplied".equals(replyStatusFilter) ? " • Unreplied Only"
                    : ("replied".equals(replyStatusFilter) ? " • Replied Only" : "") %>
            </span>
        </div>

        <!-- BULK DELETE TOOLBAR (outside table to avoid nested forms) -->
        <% if (!filteredReviews.isEmpty()) { %>
        <div class="bulk-bar">
            <div style="display:flex;align-items:center;gap:10px;font-size:13px;color:#475569;">
                <label style="display:inline-flex;align-items:center;gap:6px;cursor:pointer;font-weight:600;margin:0;">
                    <input type="checkbox" id="selectAllTop" onchange="toggleAllSelection(this.checked)" style="width:auto;">
                    Select All
                </label>
                <span id="selectedCounter" style="color:#64748b;">0 selected</span>
            </div>
            <form id="bulkDeleteForm" action="AdminFeedbackServlet" method="POST" style="margin:0;"
                  onsubmit="return prepareBulkDelete();">
                <input type="hidden" name="action" value="bulkDelete">
                <input type="hidden" name="rating" value="<%= escHtml(ratingFilter) %>">
                <input type="hidden" name="replyStatus" value="<%= escHtml(replyStatusFilter) %>">
                <input type="hidden" name="q" value="<%= escHtml(searchQuery) %>">
                <div id="bulkIdsContainer"></div>
                <button type="submit" id="bulkDeleteBtn" class="action-btn btn-delete" disabled
                        style="margin-top:0;opacity:0.5;cursor:not-allowed;">
                    🗑️ Delete Selected
                </button>
            </form>
        </div>
        <% } %>

        <div style="overflow-x:auto;">
            <table class="data-table" style="margin:0;border:none;">
                <thead>
                    <tr>
                        <th style="width:36px;text-align:center;">
                            <input type="checkbox" id="selectAllHeader" onchange="toggleAllSelection(this.checked)" style="width:auto;" title="Select All">
                        </th>
                        <th style="width:60px;">#ID</th>
                        <th>Order &amp; Products</th>
                        <th>Customer</th>
                        <th>Rating</th>
                        <th>Comment &amp; Admin Reply</th>
                        <th>Date Posted</th>
                        <th style="text-align:center;min-width:155px;">Actions</th>
                    </tr>
                </thead>
                <tbody>
                <%
                    if (!filteredReviews.isEmpty()) {
                        for (Review rev : filteredReviews) {
                            int revRating = rev.getRating() != null ? rev.getRating().intValue() : 0;
                            String badgeClass = revRating >= 4 ? "rating-high" : (revRating == 3 ? "rating-mid" : "rating-low");
                            String adminReply = rev.getAdminReply();
                            boolean hasReply = adminReply != null && !adminReply.trim().isEmpty();
                            String prodSummary = rev.getOrderedProductsSummary();
                %>
                    <tr>
                        <td style="text-align:center;vertical-align:top;">
                            <input type="checkbox" class="review-checkbox" value="<%= rev.getId() %>"
                                   onchange="updateSelectionState()" style="width:auto;margin-top:4px;">
                        </td>
                        <td style="font-weight:700;color:#94a3b8;vertical-align:top;">#<%= rev.getId() %></td>
                        <td style="vertical-align:top;max-width:210px;">
                            <strong style="color:#0f172a;">Order #<%= rev.getCustomerOrderId() %></strong>
                            <% if (prodSummary != null && !prodSummary.isEmpty()) { %>
                                <div class="prod-pill"><%= escHtml(prodSummary) %></div>
                            <% } else { %>
                                <div style="font-size:11px;color:#94a3b8;margin-top:2px;">Customer Order</div>
                            <% } %>
                        </td>
                        <td style="vertical-align:top;">
                            <strong><%= escHtml(rev.getCustomerName() != null ? rev.getCustomerName() : ("Customer #" + rev.getCustomerId())) %></strong>
                            <div style="font-size:11px;color:#94a3b8;">CUST-<%= rev.getCustomerId() %></div>
                        </td>
                        <td style="vertical-align:top;white-space:nowrap;">
                            <span class="rating-badge <%= badgeClass %>">
                                <span>★ <%= revRating %>.0</span>
                            </span>
                            <div style="margin-top:3px;">
                                <% for (int s = 1; s <= 5; s++) { %>
                                    <span class="<%= s <= revRating ? "star-gold" : "star-gray" %>">★</span>
                                <% } %>
                            </div>
                        </td>
                        <td style="min-width:260px;max-width:380px;line-height:1.45;vertical-align:top;">
                            <div style="color:#334155;font-size:14px;">
                                <% if (rev.getReviewText() != null && !rev.getReviewText().trim().isEmpty()) { %>
                                    <%= escHtml(rev.getReviewText()) %>
                                <% } else { %>
                                    <em style="color:#94a3b8;">No written comment provided.</em>
                                <% } %>
                            </div>

                            <% if (hasReply) { %>
                                <div class="admin-reply-box" id="reply-display-<%= rev.getId() %>">
                                    <div class="admin-reply-header">
                                        <span>🛡️ Store Admin Reply</span>
                                        <div style="display:flex;gap:6px;">
                                            <button type="button" class="btn-ghost-sm"
                                                    onclick="toggleReplyForm(<%= rev.getId() %>)">
                                                ✏️ Edit
                                            </button>
                                            <form action="AdminFeedbackServlet" method="POST" style="margin:0;display:inline;"
                                                  onsubmit="return confirm('Remove your admin reply? The customer review will remain.');">
                                                <input type="hidden" name="action" value="deleteReply">
                                                <input type="hidden" name="id" value="<%= rev.getId() %>">
                                                <input type="hidden" name="rating" value="<%= escHtml(ratingFilter) %>">
                                                <input type="hidden" name="replyStatus" value="<%= escHtml(replyStatusFilter) %>">
                                                <input type="hidden" name="q" value="<%= escHtml(searchQuery) %>">
                                                <button type="submit" class="btn-danger-sm">Remove</button>
                                            </form>
                                        </div>
                                    </div>
                                    <div><%= escHtml(adminReply) %></div>
                                </div>
                            <% } %>

                            <!-- INLINE REPLY / EDIT FORM -->
                            <div id="reply-form-<%= rev.getId() %>" class="reply-form-box" style="display:none;">
                                <form action="AdminFeedbackServlet" method="POST" style="margin:0;">
                                    <input type="hidden" name="action" value="reply">
                                    <input type="hidden" name="id" value="<%= rev.getId() %>">
                                    <input type="hidden" name="rating" value="<%= escHtml(ratingFilter) %>">
                                    <input type="hidden" name="replyStatus" value="<%= escHtml(replyStatusFilter) %>">
                                    <input type="hidden" name="q" value="<%= escHtml(searchQuery) %>">
                                    <label style="display:block;font-size:12px;font-weight:700;color:#334155;margin-bottom:6px;">
                                        <%= hasReply ? "Edit Admin Reply" : "Write Admin Reply" %>
                                    </label>
                                    <textarea name="adminReply" rows="3" maxlength="2000" required
                                              placeholder="Thank the customer or address their issue..."
                                              style="padding:8px 10px;font-size:13px;"><%= hasReply ? escHtml(adminReply) : "" %></textarea>
                                    <div style="display:flex;gap:8px;margin-top:8px;justify-content:flex-end;">
                                        <button type="button" class="btn-ghost-sm"
                                                onclick="toggleReplyForm(<%= rev.getId() %>)">Cancel</button>
                                        <button type="submit" class="action-btn btn-reply" style="margin-top:0;padding:6px 14px;font-size:12px;">
                                            Save Reply
                                        </button>
                                    </div>
                                </form>
                            </div>
                        </td>
                        <td style="font-size:13px;color:#64748b;white-space:nowrap;vertical-align:top;">
                            <%= rev.getCreatedAt() != null ? df.format(rev.getCreatedAt()) : "-" %>
                        </td>
                        <td style="text-align:center;vertical-align:top;white-space:nowrap;">
                            <div style="display:flex;gap:6px;justify-content:center;flex-wrap:wrap;">
                                <button type="button" class="action-btn btn-reply"
                                        style="margin-top:0;"
                                        onclick="toggleReplyForm(<%= rev.getId() %>)">
                                    <%= hasReply ? "✏️ Reply" : "💬 Reply" %>
                                </button>
                                <form action="AdminFeedbackServlet" method="POST" style="margin:0;"
                                      onsubmit="return confirm('Are you sure you want to permanently delete this customer review?');">
                                    <input type="hidden" name="action" value="delete">
                                    <input type="hidden" name="id" value="<%= rev.getId() %>">
                                    <input type="hidden" name="rating" value="<%= escHtml(ratingFilter) %>">
                                    <input type="hidden" name="replyStatus" value="<%= escHtml(replyStatusFilter) %>">
                                    <input type="hidden" name="q" value="<%= escHtml(searchQuery) %>">
                                    <button type="submit" class="action-btn btn-delete" style="margin-top:0;" title="Delete Review">
                                        🗑️ Delete
                                    </button>
                                </form>
                            </div>
                        </td>
                    </tr>
                <%
                        }
                    } else {
                %>
                    <tr>
                        <td colspan="8" style="text-align:center;padding:50px 20px;color:#94a3b8;">
                            <div style="font-size:36px;margin-bottom:10px;">💬</div>
                            <strong>No feedback matching this filter.</strong>
                            <p style="margin:5px 0 0 0;font-size:13px;">Try clearing your search or filter criteria.</p>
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

<script>
function toggleReplyForm(reviewId) {
    var formBox = document.getElementById('reply-form-' + reviewId);
    if (!formBox) return;
    if (formBox.style.display === 'none' || formBox.style.display === '') {
        formBox.style.display = 'block';
        var ta = formBox.querySelector('textarea');
        if (ta) ta.focus();
    } else {
        formBox.style.display = 'none';
    }
}

function toggleAllSelection(checked) {
    var checkboxes = document.querySelectorAll('.review-checkbox');
    for (var i = 0; i < checkboxes.length; i++) {
        checkboxes[i].checked = checked;
    }
    var topCb = document.getElementById('selectAllTop');
    var hdrCb = document.getElementById('selectAllHeader');
    if (topCb) topCb.checked = checked;
    if (hdrCb) hdrCb.checked = checked;
    updateSelectionState();
}

function updateSelectionState() {
    var checkboxes = document.querySelectorAll('.review-checkbox');
    var checkedCount = 0;
    for (var i = 0; i < checkboxes.length; i++) {
        if (checkboxes[i].checked) checkedCount++;
    }
    var counterEl = document.getElementById('selectedCounter');
    if (counterEl) counterEl.textContent = checkedCount + ' selected';

    var allChecked = checkboxes.length > 0 && checkedCount === checkboxes.length;
    var topCb = document.getElementById('selectAllTop');
    var hdrCb = document.getElementById('selectAllHeader');
    if (topCb) topCb.checked = allChecked;
    if (hdrCb) hdrCb.checked = allChecked;

    var btn = document.getElementById('bulkDeleteBtn');
    if (btn) {
        btn.disabled = checkedCount === 0;
        btn.style.opacity = checkedCount === 0 ? '0.5' : '1';
        btn.style.cursor = checkedCount === 0 ? 'not-allowed' : 'pointer';
    }
}

function prepareBulkDelete() {
    var checkboxes = document.querySelectorAll('.review-checkbox:checked');
    if (checkboxes.length === 0) {
        alert('Please select at least one review to delete.');
        return false;
    }
    if (!confirm('Are you sure you want to permanently delete ' + checkboxes.length + ' selected review(s)?')) {
        return false;
    }
    var container = document.getElementById('bulkIdsContainer');
    container.innerHTML = '';
    for (var i = 0; i < checkboxes.length; i++) {
        var hidden = document.createElement('input');
        hidden.type = 'hidden';
        hidden.name = 'selectedIds';
        hidden.value = checkboxes[i].value;
        container.appendChild(hidden);
    }
    return true;
}
</script>
</body>
</html>
