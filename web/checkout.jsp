<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="com.freshcart.entity.Customer"%>
<%@page import="com.freshcart.model.CartItem"%>
<%@page import="java.util.List"%>
<!DOCTYPE html>
<%
    Customer user = (Customer) session.getAttribute("currentCustomer");
    if (user == null) { response.sendRedirect("login.jsp"); return; }
    List<CartItem> cart = (List<CartItem>) session.getAttribute("cart");
    double total = 0;
    if (cart != null) {
        for (CartItem item : cart) {
            total += item.getProduct().getPrice().doubleValue() * item.getQuantity();
        }
    }
%>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Checkout  FreshCart</title>
    <link rel="stylesheet" type="text/css" href="css/style.css">
    <style>
        .checkout-grid { display: grid; grid-template-columns: 1fr 360px; gap: 28px; max-width: 980px; margin: 40px auto; padding: 0 24px; }
        .checkout-card { background: white; border-radius: 18px; padding: 32px; box-shadow: 0 4px 20px rgba(0,0,0,0.08); border: 1px solid #e2e8f0; }
        .checkout-card h3 { font-size: 17px; font-weight: 700; color: #0f172a; margin-bottom: 20px; padding-bottom: 12px; border-bottom: 2px solid #f1f5f9; }
        .summary-row { display: flex; justify-content: space-between; font-size: 14px; margin-bottom: 10px; color: #475569; }
        .summary-row.total { font-size: 18px; font-weight: 800; color: #0f172a; border-top: 2px solid #e2e8f0; padding-top: 14px; margin-top: 14px; }
        .summary-row.total span:last-child { color: #1a9e5c; }
        .card-row { display: flex; gap: 14px; }
        .card-row .form-group { flex: 1; }
        .mock-badge { background: #fef3c7; color: #92400e; font-size: 11px; font-weight: 700; padding: 3px 8px; border-radius: 4px; }
    </style>
</head>
<body style="background:#f8fafc;">

<nav class="top-nav">
    <div class="logo"><a href="index.jsp" style="text-decoration:none;"><span class="logo-text"> FreshCart</span></a></div>
    <div class="nav-links">
        <a href="cart.jsp"> Back to Cart</a>
    </div>
</nav>

<!-- Breadcrumb -->
<div style="padding:16px 48px;font-size:13px;color:#94a3b8;">
    <a href="index.jsp" style="color:#94a3b8;text-decoration:none;">Home</a> &rsaquo;
    <a href="cart.jsp" style="color:#94a3b8;text-decoration:none;">Cart</a> &rsaquo;
    <span style="color:#0f172a;font-weight:600;">Checkout</span>
</div>

<div class="checkout-grid">

    <!-- LEFT: FORM -->
    <div>
        <div class="checkout-card" style="margin-bottom:20px;">
            <h3>📦 Delivery Information</h3>
            <form action="CheckoutServlet" method="POST" id="checkoutForm">
                <div class="form-group">
                    <label>Full Name</label>
                    <input type="text" value="<%= user.getName() %>" readonly style="background:#f8fafc;color:#94a3b8;">
                </div>
                <div class="form-group">
                    <label>Email</label>
                    <input type="email" value="<%= user.getEmail() %>" readonly style="background:#f8fafc;color:#94a3b8;">
                </div>
                <div class="form-group">
                    <label for="address">Delivery Address *</label>
                    <textarea name="address" id="address" rows="3" required
                        placeholder="e.g. No 12, Jalan Ampang, 50450 Kuala Lumpur"
                        style="resize:vertical;"></textarea>
                </div>
        </div>

        <div class="checkout-card">
            💳 Payment Details &nbsp;
                <div class="form-group">
                    <label for="card">Card Number</label>
                    <input type="text" id="card" name="card" placeholder="1234  5678  9101  1121"
                           maxlength="19" required oninput="formatCard(this)">
                </div>
                <div class="card-row">
                    <div class="form-group">
                        <label for="expiry">Expiry Date</label>
                        <input type="text" id="expiry" placeholder="MM/YY" maxlength="5" required>
                    </div>
                    <div class="form-group">
                        <label for="cvv">CVV</label>
                        <input type="password" id="cvv" placeholder="•••" maxlength="3" required>
                    </div>
                </div>
                <button type="submit" style="background:#1a9e5c;margin-top:8px;">🔒 Place Order – RM <%= String.format("%.2f", total) %></button>
            </form>
        </div>
    </div>

    <!-- RIGHT: ORDER SUMMARY -->
    <div>
        <div class="checkout-card" style="position:sticky;top:88px;">
            <h3>🧾 Order Summary</h3>
            <%
                if (cart != null) {
                    for (CartItem item : cart) {
                        double sub = item.getProduct().getPrice().doubleValue() * item.getQuantity();
            %>
            <div class="summary-row">
                <span><%= item.getProduct().getName() %> × <%= item.getQuantity() %></span>
                <span>RM <%= String.format("%.2f", sub) %></span>
            </div>
            <% } } %>
            <div class="summary-row">
                <span>Delivery Fee</span>
                <span style="color:#16a34a;"><%= total >= 50 ? "FREE" : "RM 5.00" %></span>
            </div>
            <div class="summary-row total">
                <span>Total</span>
                <span>RM <%= String.format("%.2f", total >= 50 ? total : total + 5) %></span>
            </div>
            <div style="background:#f0fdf4;border-radius:8px;padding:12px;margin-top:16px;font-size:12px;color:#16a34a;text-align:center;">
                🚚 <%= total >= 50 ? "You qualify for FREE delivery!" : "Add RM " + String.format("%.2f", 50 - total) + " more for free delivery" %>
            </div>
        </div>
    </div>
</div>

<footer class="footer">
    <p><strong>FreshCart</strong> &copy; 2026 &nbsp;|&nbsp; 🔒 Secure Checkout</p>
</footer>

<script>
function formatCard(input) {
    var v = input.value.replace(/\D/g,'').substring(0,16);
    input.value = v.replace(/(.{4})/g,'$1 ').trim();
}
</script>
</body>
</html>