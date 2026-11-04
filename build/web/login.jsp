<%@page contentType="text/html" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Login – FreshCart</title>
    <link rel="stylesheet" type="text/css" href="css/style.css">
</head>
<body class="auth-page">

<div class="auth-box">
    <div class="auth-logo">
        <h1>FreshCart</h1>
        <p>Fresh groceries, delivered fast</p>
    </div>

    <h2>Welcome Back</h2>
    <p class="subtitle">Sign in to continue shopping</p>

    <%
        String errorMsg = (String) request.getAttribute("errorMessage");
        String status   = request.getParameter("status");
        if (errorMsg != null) {
    %>
        <div class="error-msg">❌ <%= errorMsg %></div>
    <% } %>
    <% if ("success".equals(status)) { %>
        <div class="success-msg">✅ Registration successful! Please login.</div>
    <% } %>

    <form action="LoginServlet" method="POST">
        <div class="form-group">
            <label for="email">Email Address</label>
            <input type="email" id="email" name="email" placeholder="you@example.com" required>
        </div>
        <div class="form-group">
            <label for="password">Password</label>
            <input type="password" id="password" name="password" placeholder="Enter your password" required>
        </div>
        <button type="submit">Login to My Account </button>
    </form>

    <p class="link" style="margin-top:20px;">
        Don't have an account? <a href="register.jsp">Register here</a>
    </p>
    <p class="link">
        <a href="index.jsp" style="color:#94a3b8;font-size:13px;">Back to Home</a>
    </p>
</div>

</body>
</html>