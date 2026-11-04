<%@page contentType="text/html" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Order Confirmed – FreshCart</title>
    <link rel="stylesheet" type="text/css" href="css/style.css">
    <style>
        .receipt-box {
            max-width: 560px; margin: 60px auto; background: white;
            border-radius: 24px; padding: 48px; text-align: center;
            box-shadow: 0 8px 40px rgba(0,0,0,0.12);
            border: 1px solid #e2e8f0;
        }
        .checkmark {
            width: 80px; height: 80px; background: #dcfce7;
            border-radius: 50%; display: flex; align-items: center;
            justify-content: center; font-size: 38px; margin: 0 auto 24px;
            animation: pop 0.4s ease;
        }
        @keyframes pop {
            0% { transform: scale(0); } 70% { transform: scale(1.15); } 100% { transform: scale(1); }
        }
        .order-number {
            background: #f1f5f9; border-radius: 12px; padding: 16px 24px;
            margin: 24px 0; display: inline-block;
        }
        .order-number p { font-size: 13px; color: #94a3b8; margin-bottom: 4px; }
        .order-number h3 { font-size: 28px; font-weight: 800; color: #1a9e5c; letter-spacing: 2px; }
        .divider { border: none; border-top: 2px dashed #e2e8f0; margin: 24px 0; }
        .info-row { display: flex; justify-content: space-between; font-size: 14px; margin-bottom: 12px; }
        .info-row span:first-child { color: #94a3b8; }
        .info-row span:last-child { font-weight: 600; color: #0f172a; }
    </style>
</head>
<body style="background:linear-gradient(135deg,#f0fdf4 0%,#dcfce7 100%);min-height:100vh;">

<nav class="top-nav">
    <div class="logo"><span class="logo-text">FreshCart</span></div>
</nav>

<div class="receipt-box">
    <div class="checkmark">✅</div>
    <h2 style="font-size:26px;font-weight:800;color:#0f172a;margin-bottom:8px;">Order Confirmed!</h2>
    <p style="color:#94a3b8;font-size:15px;">Thank you for shopping with FreshCart. Your fresh groceries are on their way!</p>

    <div class="order-number">
        <p>Order Confirmation Number</p>
        <h3>#FC-<%= request.getParameter("confirm") != null ? request.getParameter("confirm") : "000000" %></h3>
    </div>

    <hr class="divider">

    <div style="text-align:left;">
        <div class="info-row">
            <span>Order Status</span>
            <span style="color:#16a34a;">✅ Confirmed</span>
        </div>
        <div class="info-row">
            <span>Delivery</span>
            <span>Within 2–4 hours</span>
        </div>
        <div class="info-row">
            <span>Payment</span>
            <span>Paid Successfully</span>
        </div>
    </div>

    <hr class="divider">

    <div style="display:flex;gap:12px;justify-content:center;margin-top:8px;">
        <a href="index.jsp" class="btn-primary" style="text-decoration:none;"> Continue Shopping</a>
        <a href="user_dashboard.jsp" style="display:inline-block;padding:13px 24px;border-radius:8px;border:2px solid #e2e8f0;font-weight:600;font-size:15px;text-decoration:none;color:#475569;transition:all 0.2s;">My Orders</a>
    </div>
</div>

<footer class="footer">
    <p><strong>FreshCart</strong> &copy; 2026 &nbsp;|&nbsp; Thank you for your purchase!</p>
</footer>
</body>
</html>