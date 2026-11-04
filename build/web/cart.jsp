<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="java.util.List"%>
<%@page import="com.freshcart.model.CartItem"%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>My Cart – FreshCart</title>
    <link rel="stylesheet" type="text/css" href="css/style.css">
</head>
<body>

<!-- NAVBAR -->
<nav class="top-nav">
    <div class="logo">
        <a href="index.jsp" style="text-decoration:none;">
            <span class="logo-text"> FreshCart</span>
        </a>
    </div>
    <div class="nav-links">
        <a href="index.jsp"> Continue Shopping</a>
    </div>
</nav>

<div class="page-container">
    <%
        List<CartItem> cart = (List<CartItem>) session.getAttribute("cart");
        double grandTotal = 0.0;

        if (cart == null || cart.isEmpty()) {
    %>
        <div class="empty-state" style="margin-top:40px;">
            <div class="icon"></div>
            <h3>Your Cart is Empty</h3>
            <p>Looks like you haven't added anything yet. Start exploring fresh products!</p>
            <a href="index.jsp" class="btn-primary">Browse Products →</a>
        </div>
    <%
        } else {
    %>
        <div class="page-header">
            <h2>Shopping Cart</h2>
            <span style="color:#94a3b8;font-size:14px;"><%= cart.size() %> item(s)</span>
        </div>

        <table class="dashboard-table">
            <thead>
                <tr>
                    <th>Product</th>
                    <th>Unit Price</th>
                    <th>Quantity</th>
                    <th>Subtotal</th>
                    <th>Action</th>
                </tr>
            </thead>
            <tbody>
            <%
                for (CartItem item : cart) {
                    double price    = item.getProduct().getPrice().doubleValue();
                    double subtotal = price * item.getQuantity();
                    grandTotal     += subtotal;
            %>
                <tr>
                    <td>
                        <div style="font-weight:700;color:#0f172a;"><%= item.getProduct().getName() %></div>
                        <div style="font-size:12px;color:#94a3b8;"><%= item.getProduct().getDescription() != null ? item.getProduct().getDescription() : "Fresh product" %></div>
                    </td>
                    <td style="font-weight:600;">RM <%= String.format("%.2f", price) %></td>
                    <td>
                        <span style="background:#f1f5f9;padding:4px 12px;border-radius:6px;font-weight:700;">
                            <%= item.getQuantity() %>
                        </span>
                    </td>
                    <td style="font-weight:700;color:#1a9e5c;">RM <%= String.format("%.2f", subtotal) %></td>
                    <td>
                        <form action="CartServlet" method="POST" style="margin:0;">
                            <input type="hidden" name="action" value="remove">
                            <input type="hidden" name="productId" value="<%= item.getProduct().getId() %>">
                            <button type="submit" class="btn-danger">🗑 Remove</button>
                        </form>
                    </td>
                </tr>
            <%  } %>
            </tbody>
        </table>

        <div class="cart-total-box">
            <div>
                <div class="grand-total-label">Grand Total</div>
                <div style="font-size:12px;color:#94a3b8;margin-top:2px;">Free delivery on orders over RM50</div>
            </div>
            <div style="display:flex;align-items:center;gap:24px;">
                <div class="grand-total-amount">RM <%= String.format("%.2f", grandTotal) %></div>
                <a href="checkout.jsp" class="btn-primary">Proceed to Checkout </a>
            </div>
        </div>
    <% } %>
</div>

<footer class="footer">
    <p><strong>FreshCart</strong> &copy; 2026 &nbsp;|&nbsp; Secure Shopping Guaranteed</p>
</footer>

</body>
</html>