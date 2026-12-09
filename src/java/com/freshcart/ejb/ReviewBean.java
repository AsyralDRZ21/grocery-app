/*
 * Click nbfs://nbhost/SystemFileSystem/Templates/Licenses/license-default.txt to change this license
 * Click nbfs://nbhost/SystemFileSystem/Templates/Classes/Class.java to edit this template
 */

package com.freshcart.ejb;

import com.freshcart.entity.Customer;
import com.freshcart.entity.Review;
import java.util.ArrayList;
import java.util.Date;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import javax.annotation.security.PermitAll;
import javax.ejb.Stateless;
import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;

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

            if (count != null && count > 0) {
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

            if (orderCount == null || orderCount == 0) {
                return false;
            }

            // Validate rating and review text
            if (rating < 1 || rating > 5 ||
                reviewText == null || reviewText.trim().isEmpty()) {
                return false;
            }

            String trimmedText = reviewText.trim();
            if (trimmedText.length() > 2000) {
                trimmedText = trimmedText.substring(0, 2000);
            }

            Review review = new Review();
            review.setCustomerOrderId(orderId);
            review.setCustomerId(customerId);
            review.setRating(rating);
            review.setReviewText(trimmedText);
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
        try {
            return em.createQuery(
                "SELECT r FROM Review r " +
                "WHERE r.customerId = :customerId " +
                "ORDER BY r.createdAt DESC, r.id DESC",
                Review.class)
                .setParameter("customerId", customerId)
                .getResultList();
        } catch (Exception e) {
            e.printStackTrace();
            return new ArrayList<>();
        }
    }

    // Check whether an order has already been reviewed
    public boolean hasReviewed(int orderId) {
        try {
            Long count = em.createQuery(
                "SELECT COUNT(r) FROM Review r WHERE r.customerOrderId = :orderId",
                Long.class)
                .setParameter("orderId", orderId)
                .getSingleResult();

            return count != null && count > 0;
        } catch (Exception e) {
            e.printStackTrace();
            return false;
        }
    }

    // Reply or update admin reply to a customer review (Admin)
    public boolean replyToReview(int reviewId, String replyText) {
        try {
            if (replyText == null || replyText.trim().isEmpty()) {
                return false;
            }
            Review review = em.find(Review.class, reviewId);
            if (review == null) {
                return false;
            }
            String trimmed = replyText.trim();
            if (trimmed.length() > 2000) {
                trimmed = trimmed.substring(0, 2000);
            }
            review.setAdminReply(trimmed);
            em.merge(review);
            return true;
        } catch (Exception e) {
            e.printStackTrace();
            return false;
        }
    }

    // Remove admin reply from a review without deleting the customer review (Admin)
    public boolean clearAdminReply(int reviewId) {
        try {
            Review review = em.find(Review.class, reviewId);
            if (review == null) {
                return false;
            }
            review.setAdminReply(null);
            em.merge(review);
            return true;
        } catch (Exception e) {
            e.printStackTrace();
            return false;
        }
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

    // Bulk delete multiple customer reviews (Admin)
    public int deleteReviews(List<Integer> reviewIds) {
        if (reviewIds == null || reviewIds.isEmpty()) {
            return 0;
        }
        int deletedCount = 0;
        try {
            for (Integer reviewId : reviewIds) {
                if (reviewId == null) {
                    continue;
                }
                Review review = em.find(Review.class, reviewId);
                if (review != null) {
                    em.remove(review);
                    deletedCount++;
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return deletedCount;
    }

    // Get average rating for each product
    public Map<Integer, Double> getAllAverageRatings() {
        Map<Integer, Double> ratingMap = new HashMap<>();
        try {
            List<Object[]> results = em.createQuery(
                "SELECT op.orderedProductPK.productId, AVG(r.rating) " +
                "FROM Review r, OrderedProduct op " +
                "WHERE r.customerOrderId = op.orderedProductPK.customerOrderId " +
                "GROUP BY op.orderedProductPK.productId",
                Object[].class
            ).getResultList();

            for (Object[] row : results) {
                if (row[0] != null && row[1] != null) {
                    ratingMap.put(
                        ((Number) row[0]).intValue(),
                        ((Number) row[1]).doubleValue()
                    );
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return ratingMap;
    }

    // Get review count for each product
    public Map<Integer, Integer> getAllReviewCounts() {
        Map<Integer, Integer> reviewCountMap = new HashMap<>();
        try {
            List<Object[]> results = em.createQuery(
                "SELECT op.orderedProductPK.productId, COUNT(r) " +
                "FROM Review r, OrderedProduct op " +
                "WHERE r.customerOrderId = op.orderedProductPK.customerOrderId " +
                "GROUP BY op.orderedProductPK.productId",
                Object[].class
            ).getResultList();

            for (Object[] row : results) {
                if (row[0] != null && row[1] != null) {
                    reviewCountMap.put(
                        ((Number) row[0]).intValue(),
                        ((Number) row[1]).intValue()
                    );
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return reviewCountMap;
    }

    // Get reviews associated with a product
    public List<Review> getReviewsByProduct(int productId) {
        List<Review> reviews = new ArrayList<>();
        try {
            List<Review> rawReviews = em.createQuery(
                "SELECT r " +
                "FROM Review r, OrderedProduct op " +
                "WHERE r.customerOrderId = op.orderedProductPK.customerOrderId " +
                "AND op.orderedProductPK.productId = :productId " +
                "ORDER BY r.createdAt DESC, r.id DESC",
                Review.class
            )
            .setParameter("productId", productId)
            .getResultList();

            Map<Integer, String> customerNames = loadCustomerNameMap();
            for (Review review : rawReviews) {
                String name = customerNames.get(review.getCustomerId());
                review.setCustomerName(
                    (name != null && !name.trim().isEmpty())
                        ? name
                        : ("Customer #" + review.getCustomerId())
                );
                reviews.add(review);
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return reviews;
    }

    // Get average rating for a specific product
    public double getAverageRating(int productId) {
        try {
            Object average = em.createQuery(
                "SELECT AVG(r.rating) " +
                "FROM Review r, OrderedProduct op " +
                "WHERE r.customerOrderId = op.orderedProductPK.customerOrderId " +
                "AND op.orderedProductPK.productId = :productId"
            )
            .setParameter("productId", productId)
            .getSingleResult();

            return average != null ? ((Number) average).doubleValue() : 0.0;
        } catch (Exception e) {
            e.printStackTrace();
            return 0.0;
        }
    }

    // Get review count for a specific product
    public int getReviewCount(int productId) {
        try {
            Long count = em.createQuery(
                "SELECT COUNT(r) " +
                "FROM Review r, OrderedProduct op " +
                "WHERE r.customerOrderId = op.orderedProductPK.customerOrderId " +
                "AND op.orderedProductPK.productId = :productId",
                Long.class
            )
            .setParameter("productId", productId)
            .getSingleResult();

            return count != null ? count.intValue() : 0;
        } catch (Exception e) {
            e.printStackTrace();
            return 0;
        }
    }

    // Get all customer reviews for Admin with customer name & ordered products summary
    public List<Review> getAllReviews() {
        List<Review> reviews = new ArrayList<>();
        try {
            List<Review> rawReviews = em.createQuery(
                "SELECT r FROM Review r ORDER BY r.createdAt DESC, r.id DESC",
                Review.class
            ).getResultList();

            Map<Integer, String> customerNames = loadCustomerNameMap();
            Map<Integer, String> orderProductsMap = loadOrderProductsSummaryMap();

            for (Review review : rawReviews) {
                String name = customerNames.get(review.getCustomerId());
                review.setCustomerName(
                    (name != null && !name.trim().isEmpty())
                        ? name
                        : ("Customer #" + review.getCustomerId())
                );
                review.setOrderedProductsSummary(orderProductsMap.get(review.getCustomerOrderId()));
                reviews.add(review);
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return reviews;
    }

    private Map<Integer, String> loadCustomerNameMap() {
        Map<Integer, String> map = new HashMap<>();
        try {
            List<Customer> customers = em.createQuery(
                "SELECT c FROM Customer c", Customer.class
            ).getResultList();
            for (Customer c : customers) {
                if (c.getId() != null) {
                    map.put(c.getId(), c.getName());
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return map;
    }

    private Map<Integer, String> loadOrderProductsSummaryMap() {
        Map<Integer, StringBuilder> builders = new HashMap<>();
        try {
            List<?> rows = em.createNativeQuery(
                "SELECT op.CUSTOMER_ORDER_ID, p.NAME, op.QUANTITY " +
                "FROM ORDERED_PRODUCT op " +
                "JOIN PRODUCT p ON op.PRODUCT_ID = p.ID " +
                "ORDER BY op.CUSTOMER_ORDER_ID, p.NAME"
            ).getResultList();

            for (Object obj : rows) {
                Object[] row = (Object[]) obj;
                if (row[0] == null || row[1] == null) {
                    continue;
                }
                int orderId = ((Number) row[0]).intValue();
                String prodName = row[1].toString();
                int qty = row[2] != null ? ((Number) row[2]).intValue() : 1;

                StringBuilder sb = builders.get(orderId);
                if (sb == null) {
                    sb = new StringBuilder();
                    builders.put(orderId, sb);
                } else {
                    sb.append(", ");
                }
                sb.append(prodName).append(" (x").append(qty).append(")");
            }
        } catch (Exception e) {
            e.printStackTrace();
        }

        Map<Integer, String> summaryMap = new HashMap<>();
        for (Map.Entry<Integer, StringBuilder> entry : builders.entrySet()) {
            summaryMap.put(entry.getKey(), entry.getValue().toString());
        }
        return summaryMap;
    }
}
