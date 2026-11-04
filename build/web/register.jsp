<%@page contentType="text/html" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Register – FreshCart</title>
    <link rel="stylesheet" type="text/css" href="css/style.css">
</head>
<body class="auth-page">

<div class="auth-box">
    <div class="auth-logo">
        <h1> FreshCart</h1>
        <p>Join thousands of happy shoppers</p>
    </div>

    <h2>Create Account</h2>
    <p class="subtitle">Fresh groceries, one click away</p>

    <% if ("true".equals(request.getParameter("error"))) { %>
        <div class="error-msg">❌ Registration failed. Email may already be in use.</div>
    <% } %>

    <form action="RegisterServlet" method="POST">
        <div class="form-group">
            <label for="fullName">Full Name</label>
            <input type="text" id="fullName" name="fullName" placeholder="e.g. Ahmad bin Ali" required>
        </div>
        <div class="form-group">
            <label for="email">Email Address</label>
            <input type="email" id="email" name="email" placeholder="you@example.com" required>
        </div>
        <div class="form-group">
            <label for="phone">Phone Number</label>
            <input type="text" id="phone" name="phone" placeholder="e.g. 0123456789" required>
        </div>
        <div class="form-group">
            <label for="password">Password</label>
            <input type="password" id="password" name="password" placeholder="Min. 6 characters" required>
        </div>
        <button type="submit">Create My Account </button>
    </form>

    <p class="link" style="margin-top:20px;">
        Already have an account? <a href="login.jsp">Login here</a>
    </p>
    <p class="link">
        <a href="index.jsp" style="color:#94a3b8;font-size:13px;"> Back to Home</a>
    </p>
</div>

</body>
</html>