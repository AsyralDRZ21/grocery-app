<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="java.util.List"%>
<%@page import="java.text.SimpleDateFormat"%>
<%@page import="com.freshcart.entity.Customer"%>
<%@page import="com.freshcart.entity.Product"%>
<%@page import="com.freshcart.entity.ProductReview"%>
<%@page import="com.freshcart.ejb.ProductBean"%>
<%@page import="com.freshcart.ejb.ReviewBean"%>
<%@page import="com.freshcart.model.CartItem"%>
<%@page import="javax.naming.InitialContext"%>
<!DOCTYPE html>
<%
    String idParam = request.getParameter("id");
    int productId = 0;
    try {
        productId = Integer.parseInt(idParam);
    } catch (Exception e) {
        response.sendRedirect("index.jsp");
        return;
    }

    InitialContext ic = new InitialContext();
    ProductBean productBean = (ProductBean) ic.lookup("java:module/ProductBean");
    ReviewBean reviewBean = (ReviewBean) ic.lookup("java:module/ReviewBean");

    Product product = productBean.getProductById(productId);
    if (product == null) {
        response.sendRedirect("index.jsp");
        return;
    }

    List<ProductReview> reviews = reviewBean.getReviewsByProduct(productId);
    double avgRating = reviewBean.getAverageRating(productId);
    int reviewCount = reviewBean.getReviewCount(productId);

    Customer loggedInUser = (Customer) session.getAttribute("currentCustomer");
    String reviewStatus = request.getParameter("review");

    List<CartItem> currentCart = (List<CartItem>) session.getAttribute("cart");
    int cartCount = 0;
    if (currentCart != null) {
        for (CartItem item : currentCart) { cartCount += item.getQuantity(); }
    }

    // Category fallback image
    String cat = product.getDescription() != null ? product.getDescription() : "Vegetables";
    String catFile;
    if ("Fruits".equals(cat))          catFile = "product_fruits.png";
    else if ("Vegetables".equals(cat)) catFile = "product_vegetables.png";
    else if ("Meat".equals(cat))       catFile = "product_meat.png";
    else if ("Seafood".equals(cat))    catFile = "product_seafood.png";
    else if ("Dairy".equals(cat))      catFile = "product_dairy.png";
    else if ("Bakery".equals(cat))     catFile = "product_bakery.png";
    else if ("Beverages".equals(cat))  catFile = "product_beverages.png";
    else                               catFile = "product_vegetables.png";

    String specificImg = product.getImageName();
    String imgSrc = (specificImg != null && !specificImg.isEmpty()) ? ("img/" + specificImg) : ("img/" + catFile);

    SimpleDateFormat df = new SimpleDateFormat("dd MMM yyyy, hh:mm a");
%>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title><%= product.getName() %> – FreshCart</title>
    <link rel="stylesheet" type="text/css" href="css/style.css">
    <style>
        .product-detail-container {
            max-width: 1000px;
            margin: 36px auto;
            padding: 0 24px;
        }
        .detail-card {
            background: white;
            border-radius: var(--radius);
            border: 1px solid #e2e8f0;
            padding: 36px;
            display: grid;
            grid-template-columns: 400px 1fr;
            gap: 40px;
            box-shadow: var(--shadow-sm);
            margin-bottom: 32px;
        }
        .detail-img-wrap {
            height: 360px;
            background: #f8fafc;
            border-radius: 14px;
            overflow: hidden;
            display: flex;
            align-items: center;
            justify-content: center;
            border: 1px solid #e2e8f0;
        }
        .detail-img {
            width: 100%;
            height: 100%;
            object-fit: cover;
        }
        .detail-info {
            display: flex;
            flex-direction: column;
        }
        .detail-cat {
            font-size: 13px;
            text-transform: uppercase;
            font-weight: 700;
            color: var(--green);
            letter-spacing: 0.5px;
            margin-bottom: 8px;
        }
        .detail-title {
            font-size: 28px;
            font-weight: 800;
            color: var(--dark);
            margin-bottom: 12px;
        }
        .detail-price {
            font-size: 32px;
            font-weight: 800;
            color: var(--green);
            margin-bottom: 16px;
        }
        .detail-price small {
            font-size: 14px;
            color: var(--gray-400);
            font-weight: 500;
        }
        .reviews-section {
            background: white;
            border-radius: var(--radius);
            border: 1px solid #e2e8f0;
            padding: 32px;
            box-shadow: var(--shadow-sm);
        }
    </style>
</head>
<body>

<!-- TOP NAVBAR -->
<nav class="top-nav">
    <div class="logo">
        <a href="index.jsp" style="text-decoration:none;"><span class="logo-text"> FreshCart</span></a>
    </div>

    <div class="nav-links">
        <a href="index.jsp">🏪 All Products</a>
        <% if (loggedInUser != null) { %>
            <span class="user-greeting"> <%= loggedInUser.getName().split(" ")[0] %></span>
            <a href="user_dashboard.jsp">📋 My Orders</a>
            <a href="cart.jsp">🛒 Cart <span class="cart-badge"><%= cartCount %></span></a>
            <a href="LogoutServlet" class="logout">Sign Out</a>
        <% } else { %>
            <a href="login.jsp"> Login</a>
            <a href="register.jsp">Register</a>
            <a href="cart.jsp">🛒 Cart <span class="cart-badge"><%= cartCount %></span></a>
        <% } %>
    </div>
</nav>

<div class="product-detail-container">

    <div style="margin-bottom: 16px;">
        <a href="index.jsp" style="color:var(--gray-600);text-decoration:none;font-weight:600;font-size:14px;">
            &larr; Back to Grocery Store
        </a>
    </div>

    <!-- ALERTS -->
    <% if ("success".equals(reviewStatus)) { %>
        <div class="success-msg">
            🎉 Thank you! Your review and rating have been posted successfully.
        </div>
    <% } else if ("error".equals(reviewStatus)) { %>
        <div class="error-msg">
            ❌ Unable to submit review. Please try again.
        </div>
    <% } %>

    <!-- PRODUCT DETAIL CARD -->
    <div class="detail-card">
        <div class="detail-img-wrap">
            <img src="<%= imgSrc %>" class="detail-img" alt="<%= product.getName() %>"
                 onerror="this.src='https://images.unsplash.com/photo-1542838132-92c53300491e?w=500&q=80'">
        </div>

        <div class="detail-info">
            <div class="detail-cat"><%= product.getDescription() != null ? product.getDescription() : "Grocery" %></div>
            <h1 class="detail-title"><%= product.getName() %></h1>

            <!-- RATING SUMMARY -->
            <div class="stars-display" style="margin-bottom: 16px;">
                <% for (int s = 1; s <= 5; s++) { %>
                    <span style="color:<%= s <= Math.round(avgRating) ? "#f59e0b" : "#cbd5e1" %>; font-size:18px;">★</span>
                <% } %>
                <span class="rating-num" style="font-size:15px;"><%= avgRating > 0 ? String.format("%.1f", avgRating) : "New" %></span>
                <span class="rating-count" style="font-size:14px;">(<%= reviewCount %> customer reviews)</span>
            </div>

            <div class="detail-price">
                RM <%= String.format("%.2f", product.getPrice()) %> <small>/ unit</small>
            </div>

            <div style="margin-bottom: 24px;">
                <% if (!product.isInStock()) { %>
                    <span class="stock-out" style="font-size:14px;padding:6px 16px;">❌ Out of Stock</span>
                <% } else if (product.getStockQuantity() <= 5) { %>
                    <span class="stock-low" style="font-size:14px;padding:6px 16px;">⚠️ Only <%= product.getStockQuantity() %> left in stock!</span>
                <% } else { %>
                    <span class="stock-ok" style="font-size:14px;padding:6px 16px;">✅ In Stock (<%= product.getStockQuantity() %> available)</span>
                <% } %>
            </div>

            <p style="color:var(--gray-600);font-size:15px;margin-bottom:28px;line-height:1.6;">
                Fresh, premium grade quality sourced directly from local producers. Sourced daily and stored under optimal conditions for maximum freshness.
            </p>

            <div style="margin-top:auto;">
                <% if (product.isInStock()) { %>
                <form action="CartServlet" method="POST" style="margin:0;display:flex;gap:12px;">
                    <input type="hidden" name="productId" value="<%= product.getId() %>">
                    <input type="hidden" name="action" value="add">
                    <button class="btn-primary" type="submit" style="padding:14px 32px;font-size:16px;">
                        🛒 Add to Cart
                    </button>
                </form>
                <% } else { %>
                <button class="btn-primary" style="background:#cbd5e1;cursor:not-allowed;" disabled>
                    Out of Stock
                </button>
                <% } %>
            </div>
        </div>
    </div>

    <!-- REVIEWS & COMMENTS SECTION -->
    <div class="reviews-section">
        <div style="display:flex;justify-content:space-between;align-items:center;margin-bottom:24px;border-bottom:2px solid #e2e8f0;padding-bottom:16px;">
            <div>
                <h2 style="font-size:22px;font-weight:800;color:var(--dark);">Customer Ratings &amp; Reviews</h2>
                <p style="color:var(--gray-400);font-size:13px;margin-top:2px;">Read authentic reviews from verified shoppers</p>
            </div>
            <div style="text-align:right;">
                <div style="font-size:32px;font-weight:800;color:var(--dark);">
                    <%= avgRating > 0 ? String.format("%.1f", avgRating) : "0.0" %> <span style="font-size:16px;color:#f59e0b;">★</span>
                </div>
                <div style="font-size:12px;color:var(--gray-400);"><%= reviewCount %> total reviews</div>
            </div>
        </div>

        <!-- WRITE A REVIEW FORM -->
        <div style="background:#f8fafc;border-radius:12px;padding:24px;border:1px solid #e2e8f0;margin-bottom:32px;">
            <h3 style="font-size:16px;font-weight:700;color:var(--dark);margin-bottom:8px;">Write a Review</h3>

            <% if (loggedInUser != null) { %>
                <form action="ReviewServlet" method="POST">
                    <input type="hidden" name="productId" value="<%= product.getId() %>">

                    <label style="font-size:13px;font-weight:600;color:var(--gray-600);display:block;margin-bottom:4px;">
                        Select Your Rating:
                    </label>

                    <!-- Interactive Star Selector -->
                    <div class="star-rating-input">
                        <input type="radio" id="star5" name="rating" value="5" required checked><label for="star5" title="5 stars">★</label>
                        <input type="radio" id="star4" name="rating" value="4"><label for="star4" title="4 stars">★</label>
                        <input type="radio" id="star3" name="rating" value="3"><label for="star3" title="3 stars">★</label>
                        <input type="radio" id="star2" name="rating" value="2"><label for="star2" title="2 stars">★</label>
                        <input type="radio" id="star1" name="rating" value="1"><label for="star1" title="1 star">★</label>
                    </div>

                    <div class="form-group" style="margin-bottom:14px;">
                        <label for="comments" style="font-size:13px;font-weight:600;color:var(--gray-600);display:block;margin-bottom:6px;">
                            Your Review &amp; Comments:
                        </label>
                        <textarea id="comments" name="comments" rows="3" placeholder="Share your experience about the taste, freshness, delivery, or packaging..." required style="resize:vertical;"></textarea>
                    </div>

                    <button type="submit" class="btn-primary" style="width:auto;padding:10px 24px;">
                        ✍️ Submit Review
                    </button>
                </form>
            <% } else { %>
                <div style="text-align:center;padding:16px;">
                    <p style="color:var(--gray-600);font-size:14px;margin-bottom:12px;">
                        You must be signed in to leave a rating and comment.
                    </p>
                    <a href="login.jsp" class="btn-primary" style="display:inline-block;padding:9px 20px;font-size:13px;">
                        🔑 Login to Rate Product
                    </a>
                </div>
            <% } %>
        </div>

        <!-- REVIEWS LIST -->
        <div>
            <h3 style="font-size:17px;font-weight:700;color:var(--dark);margin-bottom:16px;">
                Customer Feedback (<%= reviewCount %>)
            </h3>

            <%
                if (reviews != null && !reviews.isEmpty()) {
                    for (ProductReview rev : reviews) {
            %>
                <div class="review-item">
                    <div class="review-header">
                        <div class="review-user">
                            <span style="background:#e0f2fe;color:#0369a1;width:28px;height:28px;border-radius:50%;display:inline-flex;align-items:center;justify-content:center;font-weight:700;font-size:12px;">
                                <%= rev.getCustomerName().substring(0, 1).toUpperCase() %>
                            </span>
                            <span><%= rev.getCustomerName() %></span>
                        </div>
                        <div class="review-date">
                            <%= rev.getDatePosted() != null ? df.format(rev.getDatePosted()) : "Recently" %>
                        </div>
                    </div>
                    <div style="margin-bottom:6px;">
                        <% for (int s = 1; s <= 5; s++) { %>
                            <span style="color:<%= s <= rev.getRating() ? "#f59e0b" : "#cbd5e1" %>; font-size:14px;">★</span>
                        <% } %>
                        <span style="font-size:12px;font-weight:700;color:var(--dark);margin-left:4px;"><%= rev.getRating() %>.0</span>
                    </div>
                    <div class="review-body">
                        <%= rev.getComments() %>
                    </div>
                </div>
            <%
                    }
                } else {
            %>
                <div style="text-align:center;padding:40px;color:var(--gray-400);">
                    <div style="font-size:32px;margin-bottom:8px;">🌟</div>
                    <p style="font-weight:600;margin:0;">No reviews yet for this product.</p>
                    <p style="font-size:13px;margin-top:4px;">Be the first customer to rate and comment!</p>
                </div>
            <% } %>
        </div>

    </div>

</div>

<footer class="footer">
    <p><strong>FreshCart</strong> &copy; 2026 &nbsp;|&nbsp; Fresh Groceries Delivered Across Malaysia</p>
</footer>

</body>
</html>
