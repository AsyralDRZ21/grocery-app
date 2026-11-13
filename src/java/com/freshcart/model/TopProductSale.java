package com.freshcart.model;

import java.math.BigDecimal;

public class TopProductSale {
    private int productId;
    private String productName;
    private String category;
    private BigDecimal price;
    private int currentStock;
    private String imageName;
    private int totalQuantitySold;
    private BigDecimal totalRevenue;

    public TopProductSale() {
    }

    public TopProductSale(int productId, String productName, String category, BigDecimal price,
                          int currentStock, String imageName, int totalQuantitySold, BigDecimal totalRevenue) {
        this.productId = productId;
        this.productName = productName;
        this.category = category;
        this.price = price;
        this.currentStock = currentStock;
        this.imageName = imageName;
        this.totalQuantitySold = totalQuantitySold;
        this.totalRevenue = totalRevenue;
    }

    public int getProductId() {
        return productId;
    }

    public void setProductId(int productId) {
        this.productId = productId;
    }

    public String getProductName() {
        return productName;
    }

    public void setProductName(String productName) {
        this.productName = productName;
    }

    public String getCategory() {
        return category != null ? category : "General";
    }

    public void setCategory(String category) {
        this.category = category;
    }

    public BigDecimal getPrice() {
        return price != null ? price : BigDecimal.ZERO;
    }

    public void setPrice(BigDecimal price) {
        this.price = price;
    }

    public int getCurrentStock() {
        return currentStock;
    }

    public void setCurrentStock(int currentStock) {
        this.currentStock = currentStock;
    }

    public String getImageName() {
        return imageName != null ? imageName : "";
    }

    public void setImageName(String imageName) {
        this.imageName = imageName;
    }

    public int getTotalQuantitySold() {
        return totalQuantitySold;
    }

    public void setTotalQuantitySold(int totalQuantitySold) {
        this.totalQuantitySold = totalQuantitySold;
    }

    public BigDecimal getTotalRevenue() {
        return totalRevenue != null ? totalRevenue : BigDecimal.ZERO;
    }

    public void setTotalRevenue(BigDecimal totalRevenue) {
        this.totalRevenue = totalRevenue;
    }
}
