/*
 * Click nbfs://nbhost/SystemFileSystem/Templates/Licenses/license-default.txt to change this license
 * Click nbfs://nbhost/SystemFileSystem/Templates/Classes/Class.java to edit this template
 */

package com.freshcart.ejb;

import com.freshcart.entity.Review;
import java.util.Date;
import java.util.List;
import javax.ejb.Stateless;
import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;
import javax.annotation.security.PermitAll;
import java.util.HashMap;
import java.util.Map;
import com.freshcart.entity.Customer;
import com.freshcart.entity.OrderedProduct;
import java.util.ArrayList;

@Stateless
@PermitAll
public class ReviewBean {

    @PersistenceContext(unitName = "GroceryEnterpriseAppPU")
    private EntityManager em;

    // Submit a customer review
    public boolean submitReview(int orderId, int customerId,
                                int rating, String reviewText) {
        try {
            // Check whether this order already has a review
            Long count = em.createQuery(
                "SELECT COUNT(r) FROM Review r WHERE r.customerOrderId = :orderId",
                Long.class)
                .setParameter("orderId", orderId)
                .getSingleResult();

            if (count > 0) {
                return false;
            }

            // Verify that the order belongs to this customer
            Long orderCount = em.createQuery(
                "SELECT COUNT(o) FROM CustomerOrder o " +
                "WHERE o.id = :orderId AND o.customerId = :customerId",
                Long.class)
                .setParameter("orderId", orderId)
                .setParameter("customerId", customerId)
                .getSingleResult();

            if (orderCount == 0) {
                return false;
            }

            // Validate rating and review text
            if (rating < 1 || rating > 5 ||
                reviewText == null || reviewText.trim().isEmpty()) {
                return false;
            }

            Review review = new Review();
            review.setCustomerOrderId(orderId);
            review.setCustomerId(customerId);
            review.setRating(rating);
            review.setReviewText(reviewText.trim());
            review.setCreatedAt(new Date());

            em.persist(review);
            return true;

        } catch (Exception e) {
            e.printStackTrace();
            return false;
        }
    }

    // Get all reviews submitted by a customer
    public List<Review> getCustomerReviews(int customerId) {
        return em.createQuery(
            "SELECT r FROM Review r " +
            "WHERE r.customerId = :customerId " +
            "ORDER BY r.createdAt DESC",
            Review.class)
            .setParameter("customerId", customerId)
            .getResultList();
    }

    // Check whether an order has already been reviewed
    public boolean hasReviewed(int orderId) {
        Long count = em.createQuery(
            "SELECT COUNT(r) FROM Review r WHERE r.customerOrderId = :orderId",
            Long.class)
            .setParameter("orderId", orderId)
            .getSingleResult();

        return count > 0;
    }
    
    // Delete a customer review (Admin)
    public boolean deleteReview(int reviewId) {
        try {
            Review review = em.find(Review.class, reviewId);

            if (review == null) {
                return false;
            }

            em.remove(review);
            return true;

        } catch (Exception e) {
            e.printStackTrace();
            return false;
        }
    }
    
    // Get average rating for each product
public Map<Integer, Double> getAllAverageRatings() {
    Map<Integer, Double> ratingMap = new HashMap<>();

    List<Object[]> results = em.createQuery(
        "SELECT op.orderedProductPK.productId, AVG(r.rating) " +
        "FROM Review r, OrderedProduct op " +
        "WHERE r.customerOrderId = op.orderedProductPK.customerOrderId " +
        "GROUP BY op.orderedProductPK.productId",
        Object[].class
    ).getResultList();

    for (Object[] row : results) {
        ratingMap.put(
            (Integer) row[0],
            ((Number) row[1]).doubleValue()
        );
    }

    return ratingMap;
}

    // Get review count for each product
    public Map<Integer, Integer> getAllReviewCounts() {
        Map<Integer, Integer> reviewCountMap = new HashMap<>();

        List<Object[]> results = em.createQuery(
            "SELECT op.orderedProductPK.productId, COUNT(r) " +
            "FROM Review r, OrderedProduct op " +
            "WHERE r.customerOrderId = op.orderedProductPK.customerOrderId " +
            "GROUP BY op.orderedProductPK.productId",
            Object[].class
        ).getResultList();

        for (Object[] row : results) {
            reviewCountMap.put(
                (Integer) row[0],
                ((Number) row[1]).intValue()
            );
        }

        return reviewCountMap;
    }
    
    // Get reviews associated with a product
    public List<Review> getReviewsByProduct(int productId) {
        List<Object[]> results = em.createQuery(
            "SELECT r, c.name " +
            "FROM Review r, Customer c, OrderedProduct op " +
            "WHERE r.customerId = c.id " +
            "AND r.customerOrderId = op.orderedProductPK.customerOrderId " +
            "AND op.orderedProductPK.productId = :productId " +
            "ORDER BY r.createdAt DESC",
            Object[].class
        )
        .setParameter("productId", productId)
        .getResultList();

        List<Review> reviews = new ArrayList<>();

        for (Object[] row : results) {
            Review review = (Review) row[0];
            review.setCustomerName((String) row[1]);
            reviews.add(review);
        }

        return reviews;
    }
    
    // Get average rating for a specific product
    public double getAverageRating(int productId) {
        Double average = em.createQuery(
            "SELECT AVG(r.rating) " +
            "FROM Review r, OrderedProduct op " +
            "WHERE r.customerOrderId = op.orderedProductPK.customerOrderId " +
            "AND op.orderedProductPK.productId = :productId",
            Double.class
        )
        .setParameter("productId", productId)
        .getSingleResult();

        return average != null ? average : 0.0;
    }
    
    // Get review count for a specific product
    public int getReviewCount(int productId) {
        Long count = em.createQuery(
            "SELECT COUNT(r) " +
            "FROM Review r, OrderedProduct op " +
            "WHERE r.customerOrderId = op.orderedProductPK.customerOrderId " +
            "AND op.orderedProductPK.productId = :productId",
            Long.class
        )
        .setParameter("productId", productId)
        .getSingleResult();

        return count.intValue();
    }
    
    // Get all customer reviews for Admin
    public List<Review> getAllReviews() {
        List<Object[]> results = em.createQuery(
            "SELECT r, c.name " +
            "FROM Review r, Customer c " +
            "WHERE r.customerId = c.id " +
            "ORDER BY r.createdAt DESC",
            Object[].class
        ).getResultList();

        List<Review> reviews = new ArrayList<>();

        for (Object[] row : results) {
            Review review = (Review) row[0];
            review.setCustomerName((String) row[1]);
            reviews.add(review);
        }

        return reviews;
    }
}
