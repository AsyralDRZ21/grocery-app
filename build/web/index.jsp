<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="com.freshcart.entity.Customer"%>
<%@page import="java.util.List"%>
<%@page import="java.util.Map"%>
<%@page import="com.freshcart.entity.Product"%>
<%@page import="com.freshcart.ejb.ProductBean"%>
<%@page import="com.freshcart.ejb.ReviewBean"%>
<%@page import="javax.naming.InitialContext"%>
<%@page import="com.freshcart.model.CartItem"%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>FreshCart – Fresh Groceries Delivered to Your Door</title>
    <meta name="description" content="Shop fresh vegetables, fruits, meat and more. Fast delivery across Malaysia.">
    <link rel="stylesheet" type="text/css" href="css/style.css">
</head>
<body>

<%
    List<CartItem> currentCart = (List<CartItem>) session.getAttribute("cart");
    int cartCount = 0;
    if (currentCart != null) {
        for (CartItem item : currentCart) { cartCount += item.getQuantity(); }
    }
    Customer loggedInUser = (Customer) session.getAttribute("currentCustomer");
    String adminLog = (String) session.getAttribute("adminLog");
%>

<!-- ===== NAVBAR ===== -->
<nav class="top-nav">
    <div class="logo">
        <span class="logo-text"> FreshCart</span>
    </div>

    <div class="search-bar">
        <input type="text" id="searchInput" placeholder="Search vegetables, fruits, meat...">
        <button type="button" onclick="searchProducts()">Search</button>
    </div>

    <div class="nav-links">
        <% if (loggedInUser != null) { %>
            <span class="user-greeting"> <%= loggedInUser.getName().split(" ")[0] %></span>
            <a href="user_dashboard.jsp">📋 My Orders</a>
            <a href="cart.jsp">🛒 Cart <span class="cart-badge"><%= cartCount %></span></a>
            <a href="LogoutServlet" class="logout">Sign Out</a>
        <% } else if ("yes".equals(adminLog)) { %>
            <span class="user-greeting"> Admin</span>
            <a href="admin_dashboard.jsp">Dashboard</a>
            <a href="LogoutServlet" class="logout">Sign Out</a>
        <% } else { %>
            <a href="login.jsp"> Login</a>
            <a href="register.jsp">Register</a>
            <a href="cart.jsp">🛒 Cart <span class="cart-badge"><%= cartCount %></span></a>
        <% } %>
    </div>
</nav>

<!-- ===== CATEGORY BAR ===== -->
<div class="category-menu">
    <a href="#" class="active" onclick="filterCategory('all')">🛍️ All Products</a>
    <a href="#" onclick="filterCategory('Fruits')">🍎 Fruits</a>
    <a href="#" onclick="filterCategory('Vegetables')">🥦 Vegetables</a>
    <a href="#" onclick="filterCategory('Meat')">🥩 Meat &amp; Seafood</a>
    <a href="#" onclick="filterCategory('Bakery')">🍞 Bakery</a>
    <a href="#" onclick="filterCategory('Dairy')">🥛 Dairy &amp; Eggs</a>
    <a href="#" onclick="filterCategory('Beverages')">🧃 Beverages</a>
</div>

<!-- ===== HERO BANNER ===== -->
<div class="hero-banner">
    <div class="hero-text">
        <div class="hero-badge"> Free Delivery Over RM50</div>
        <h2>Fresh Groceries,<br><span>Delivered Fast</span></h2>
        <p>Shop from thousands of fresh products. Sourced daily, delivered to your doorstep across Malaysia.</p>
        <a href="register.jsp" class="hero-btn">Start Shopping →</a>
    </div>
    <img src="img/hero_banner.png" alt="Fresh Groceries" class="hero-img"
         onerror="this.src='https://images.unsplash.com/photo-1542838132-92c53300491e?w=500&q=80'">
</div>

<!-- ===== FEATURES BAR ===== -->
<div class="features-bar">
    <div class="feature-card">
        <div class="feature-icon"></div>
        <div>
            <h4>Fast Delivery</h4>
            <p>Same-day delivery available</p>
        </div>
    </div>
    <div class="feature-card">
        <div class="feature-icon"></div>
        <div>
            <h4>100% Fresh</h4>
            <p>Sourced from local farms daily</p>
        </div>
    </div>
    <div class="feature-card">
        <div class="feature-icon"></div>
        <div>
            <h4>Secure Payment</h4>
            <p>Multiple payment methods</p>
        </div>
    </div>
    <div class="feature-card">
        <div class="feature-icon"></div>
        <div>
            <h4>Easy Returns</h4>
            <p>Not satisfied? Get refunded</p>
        </div>
    </div>
</div>

<!-- ===== PRODUCTS ===== -->
<div class="section-header">
    <h3 class="section-title">Popular <span>Right Now</span></h3>
    <a href="#" class="see-all">View All Products →</a>
</div>

<div class="product-grid" id="productGrid">
<%
    try {
        InitialContext ic = new InitialContext();
        ProductBean pBean = (ProductBean) ic.lookup("java:module/ProductBean");
        ReviewBean rBean = (ReviewBean) ic.lookup("java:module/ReviewBean");

        List<Product> allProducts = pBean.getAllProducts();
        Map<Integer, Double> ratingMap = rBean.getAllAverageRatings();
        Map<Integer, Integer> reviewCountMap = rBean.getAllReviewCounts();

        if (allProducts != null && !allProducts.isEmpty()) {
            for (Product p : allProducts) {
                String cat = p.getDescription() != null ? p.getDescription() : "";
                Double pRating = ratingMap != null ? ratingMap.get(p.getId()) : null;
                double currentRating = pRating != null ? pRating : 0.0;
                Integer pCount = reviewCountMap != null ? reviewCountMap.get(p.getId()) : null;
                int currentReviews = pCount != null ? pCount : 0;

                // Pilih gambar kategori (Java 5 compatible - guna if-else)
                String catFile;
                if ("Fruits".equals(cat))          catFile = "product_fruits.png";
                else if ("Vegetables".equals(cat)) catFile = "product_vegetables.png";
                else if ("Meat".equals(cat))       catFile = "product_meat.png";
                else if ("Seafood".equals(cat))    catFile = "product_seafood.png";
                else if ("Dairy".equals(cat))      catFile = "product_dairy.png";
                else if ("Bakery".equals(cat))     catFile = "product_bakery.png";
                else if ("Beverages".equals(cat))  catFile = "product_beverages.png";
                else                               catFile = "product_vegetables.png";

                // Unsplash fallback per kategori
                String unsplash;
                if ("Fruits".equals(cat))          unsplash = "https://images.unsplash.com/photo-1610832958506-aa56368176cf?w=400&q=80";
                else if ("Vegetables".equals(cat)) unsplash = "https://images.unsplash.com/photo-1542838132-92c53300491e?w=400&q=80";
                else if ("Meat".equals(cat))       unsplash = "https://images.unsplash.com/photo-1615937657715-bc7b4b7962c1?w=400&q=80";
                else if ("Seafood".equals(cat))    unsplash = "https://images.unsplash.com/photo-1519708227418-c8fd9a32b7a2?w=400&q=80";
                else if ("Dairy".equals(cat))      unsplash = "https://images.unsplash.com/photo-1563636619-e9143da7973b?w=400&q=80";
                else if ("Bakery".equals(cat))     unsplash = "https://images.unsplash.com/photo-1509440159596-0249088772ff?w=400&q=80";
                else if ("Beverages".equals(cat))  unsplash = "https://images.unsplash.com/photo-1556679343-c7306c1976bc?w=400&q=80";
                else                               unsplash = "https://images.unsplash.com/photo-1542838132-92c53300491e?w=400&q=80";

                // Guna gambar specific dari DB, kalau ada
                String specificImg = p.getImageName();
                String imgSrc, fallbackSrc;
                if (specificImg != null && !specificImg.isEmpty()) {
                    imgSrc      = "img/" + specificImg;
                    fallbackSrc = unsplash;
                } else {
                    imgSrc      = "img/" + catFile;
                    fallbackSrc = unsplash;
                }
%>
    <div class="product-card" data-category="<%= p.getDescription() != null ? p.getDescription() : "" %>">
        <a href="product_detail.jsp?id=<%= p.getId() %>" style="text-decoration:none;color:inherit;display:block;">
            <div class="product-img-wrap">
                <% if (!p.isInStock()) { %>
                    <span class="product-badge" style="background:#ef4444;">Out of Stock</span>
                <% } else if (p.getStockQuantity() <= 5) { %>
                    <span class="product-badge" style="background:#f97316;">Only <%= p.getStockQuantity() %> left!</span>
                <% } else { %>
                    <span class="product-badge">Fresh</span>
                <% } %>
                <img src="<%= imgSrc %>" class="product-img" alt="<%= p.getName() %>"
                     onerror="this.onerror=null;this.src='<%= fallbackSrc %>'">
            </div>
        </a>
        <div class="product-body">
            <div class="product-category"><%= p.getDescription() != null ? p.getDescription() : "Grocery" %></div>
            <a href="product_detail.jsp?id=<%= p.getId() %>" style="text-decoration:none;color:inherit;">
                <div class="product-title"><%= p.getName() %></div>
            </a>
            
            <!-- Customer Rating Display -->
            <a href="product_detail.jsp?id=<%= p.getId() %>" style="text-decoration:none;margin-bottom:8px;display:inline-block;">
                <div class="stars-display">
                    <span style="color:#f59e0b;">★</span>
                    <span class="rating-num"><%= currentRating > 0 ? String.format("%.1f", currentRating) : "New" %></span>
                    <span class="rating-count">(<%= currentReviews %> <%= currentReviews == 1 ? "review" : "reviews" %>)</span>
                </div>
            </a>

            <div class="product-bottom">
                <div class="price">RM <%= String.format("%.2f", p.getPrice()) %><small>/unit</small></div>
                <% if (p.isInStock()) { %>
                <form action="CartServlet" method="POST" style="margin:0;">
                    <input type="hidden" name="productId" value="<%= p.getId() %>">
                    <input type="hidden" name="action" value="add">
                    <button class="add-btn" type="submit" title="Add to Cart">+</button>
                </form>
                <% } else { %>
                <button class="add-btn" style="background:#e2e8f0;cursor:not-allowed;" disabled title="Out of Stock">✕</button>
                <% } %>
            </div>
        </div>
    </div>
<%
            }
        } else {
%>
    <div style="grid-column: 1/-1;">
        <div class="empty-state">
            <div class="icon">🛒</div>
            <h3>No Products Yet</h3>
            <p>The admin hasn't added any products. Check back soon!</p>
        </div>
    </div>
<%
        }
    } catch (Exception e) {
        out.println("<p style='color:red;padding:20px;'>Error loading products: " + e.getMessage() + "</p>");
    }
%>
</div>

<!-- ===== FOOTER ===== -->
<footer class="footer">
    <p><strong>FreshCart</strong> &copy; 2026 &nbsp;|&nbsp; Fresh Groceries Delivered Across Malaysia &nbsp;|&nbsp; Built with Java EE &amp; GlassFish</p>
</footer>

<script>
function searchProducts() {
    var q = document.getElementById('searchInput').value.toLowerCase();
    var cards = document.querySelectorAll('.product-card');
    cards.forEach(function(card) {
        var title = card.querySelector('.product-title').textContent.toLowerCase();
        card.style.display = (title.includes(q) || q === '') ? '' : 'none';
    });
}
document.getElementById('searchInput').addEventListener('keyup', function(e) {
    if (e.key === 'Enter') searchProducts();
});
function filterCategory(cat) {
    var cards = document.querySelectorAll('.product-card');
    cards.forEach(function(card) {
        if (cat === 'all') { card.style.display = ''; return; }
        var cat2 = card.getAttribute('data-category') || '';
        card.style.display = cat2.toLowerCase().includes(cat.toLowerCase()) ? '' : 'none';
    });
    document.querySelectorAll('.category-menu a').forEach(function(a) { a.classList.remove('active'); });
    event.target.classList.add('active');
}
</script>
</body>
</html>