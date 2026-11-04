<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="java.util.List"%>
<%@page import="com.freshcart.entity.CustomerOrder"%>
<%@page import="com.freshcart.ejb.OrderBean"%>
<%@page import="javax.naming.InitialContext"%>

<%
    // KOD KUNCI KESELAMATAN ADMIN
    String adminCheck = (String) session.getAttribute("adminLog");
    if (adminCheck == null || !adminCheck.equals("yes")) {
        response.sendRedirect("login.jsp");
        return;
    }
%>

<!DOCTYPE html>
<html>
<head>
    <title>Admin Dashboard - FreshCart</title>
    <link rel="stylesheet" type="text/css" href="css/style.css">
</head>
<body style="background-color: #f8f9fa;">
    <div class="top-nav">
        <div class="logo"><h1>Admin Dashboard</h1></div>
        <div class="nav-links">
            <a href="admin_products.jsp"> Manage Products</a>
            <a href="LogoutServlet" style="color: #e74c3c;">🚪 Logout</a>
        </div>
    </div>

    <div style="padding: 40px; max-width: 900px; margin: 0 auto;">
        <h2 style="border-bottom: 2px solid #2980b9; padding-bottom: 10px; color: #2c3e50;">Sales & Orders Dashboard</h2>
        
        <table class="dashboard-table" style="width: 100%; margin-top: 20px;">
            <thead>
                <tr>
                    <th>Order ID</th>
                    <th>Cust ID</th>
                    <th>Confirmation #</th>
                    <th>Date & Time</th>
                    <th>Revenue (RM)</th>
                </tr>
            </thead>
            <tbody>
                <%
                    InitialContext ic = new InitialContext();
                    OrderBean orderBean = (OrderBean) ic.lookup("java:module/OrderBean");
                    List<CustomerOrder> allOrders = orderBean.getAllOrders();
                    double totalSales = 0;

                    java.text.SimpleDateFormat sdf = new java.text.SimpleDateFormat("dd/MM/yyyy hh:mm a");
                    sdf.setTimeZone(java.util.TimeZone.getTimeZone("Asia/Kuala_Lumpur"));

                    if (allOrders != null && !allOrders.isEmpty()) {
                        for (CustomerOrder o : allOrders) {
                            // Skip orders yang takde date (order lama sebelum fix)
                            if (o.getDateCreated() == null) continue;
                            if (o.getAmount() == null) continue;
                            totalSales += o.getAmount().doubleValue();
                            String formattedDate = sdf.format(o.getDateCreated());
                %>
                <tr>
                    <td>#<%= o.getId() %></td>
                    <td>CUST-<%= o.getCustomerId() %></td>
                    <td style="color: #e67e22; font-weight: bold;"><%= o.getConfirmationNumber() %></td>
                    <td style="font-size: 14px;"><%= formattedDate %></td>
                    <td style="color: #27ae60; font-weight: bold;">RM <%= String.format("%.2f", o.getAmount()) %></td>
                </tr>
                <%
                        }
                    } else {
                %>
                <tr><td colspan="5" style="text-align:center; padding: 20px;">No sales yet. Keep promoting!</td></tr>
                <%
                    }
                %>
            </tbody>
        </table>
        
        <div style="background-color: #2c3e50; color: white; padding: 25px; border-radius: 8px; margin-top: 30px; text-align: right; box-shadow: 0 4px 10px rgba(0,0,0,0.2);">
            <p style="margin: 0; font-size: 16px; color: #bdc3c7;">Total Store Revenue</p>
            <h1 style="margin: 5px 0 0 0; color: #2ecc71; font-size: 36px;">RM <%= String.format("%.2f", totalSales) %></h1>
        </div>
    </div>
</body>
</html>