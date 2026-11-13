package com.freshcart.ejb;

import com.freshcart.entity.ProductReview;
import java.util.Date;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import javax.annotation.PostConstruct;
import javax.ejb.Stateless;
import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;
import javax.persistence.Query;

@Stateless
public class ReviewBean {

    @PersistenceContext(unitName = "GroceryEnterpriseAppPU")
    private EntityManager em;

    @PostConstruct
    public void init() {
        ensureTableExists();
    }

    /**
     * Ensures the PRODUCT_REVIEW table exists in Apache Derby database.
     * Auto-creates the table and initial demo data if missing.
     */
    public void ensureTableExists() {
        try {
            // Test if table exists
            em.createNativeQuery("SELECT COUNT(*) FROM PRODUCT_REVIEW").getSingleResult();
        } catch (Exception ex) {
            // Table doesn't exist, create it
            try {
                em.createNativeQuery(
                    "CREATE TABLE PRODUCT_REVIEW (" +
                    "    ID INTEGER NOT NULL GENERATED ALWAYS AS IDENTITY PRIMARY KEY, " +
                    "    PRODUCT_ID INTEGER NOT NULL, " +
                    "    CUSTOMER_ID INTEGER NOT NULL, " +
                    "    CUSTOMER_NAME VARCHAR(100), " +
                    "    RATING INTEGER NOT NULL, " +
                    "    COMMENTS VARCHAR(1000), " +
                    "    DATE_POSTED TIMESTAMP" +
                    ")"
                ).executeUpdate();

                // Seed some realistic initial reviews for top items
                seedSampleReviews();
            } catch (Exception e) {
                // Table might already exist or handled concurrently
            }
        }
    }

    private void seedSampleReviews() {
        try {
            // Check if any product exists to attach reviews
            List<?> products = em.createNativeQuery("SELECT ID, NAME FROM PRODUCT FETCH FIRST 5 ROWS ONLY").getResultList();
            if (products != null && !products.isEmpty()) {
                Object[] firstProd = (Object[]) products.get(0);
                int prod1Id = ((Number) firstProd[0]).intValue();

                em.createNativeQuery(
                    "INSERT INTO PRODUCT_REVIEW (PRODUCT_ID, CUSTOMER_ID, CUSTOMER_NAME, RATING, COMMENTS, DATE_POSTED) " +
                    "VALUES (?, ?, ?, ?, ?, CURRENT_TIMESTAMP)")
                  .setParameter(1, prod1Id)
                  .setParameter(2, 1)
                  .setParameter(3, "Ahmad Faiz")
                  .setParameter(4, 5)
                  .setParameter(5, "Very fresh and great quality! Fast delivery as well.")
                  .executeUpdate();

                em.createNativeQuery(
                    "INSERT INTO PRODUCT_REVIEW (PRODUCT_ID, CUSTOMER_ID, CUSTOMER_NAME, RATING, COMMENTS, DATE_POSTED) " +
                    "VALUES (?, ?, ?, ?, ?, CURRENT_TIMESTAMP)")
                  .setParameter(1, prod1Id)
                  .setParameter(2, 2)
                  .setParameter(3, "Nur Sarah")
                  .setParameter(4, 4)
                  .setParameter(5, "Good product, nicely packed. Will order again.")
                  .executeUpdate();
            }
        } catch (Exception ignored) {
        }
    }

    /**
     * Add a new rating and comment for a product.
     */
    public boolean addReview(int productId, int customerId, String customerName, int rating, String comments) {
        try {
            ensureTableExists();

            // Clamp rating between 1 and 5
            if (rating < 1) rating = 1;
            if (rating > 5) rating = 5;

            ProductReview review = new ProductReview();
            review.setProductId(productId);
            review.setCustomerId(customerId);
            review.setCustomerName(customerName != null && !customerName.trim().isEmpty() ? customerName.trim() : "Valued Customer");
            review.setRating(rating);
            review.setComments(comments != null ? comments.trim() : "");
            review.setDatePosted(new Date());

            em.persist(review);
            return true;
        } catch (Exception e) {
            e.printStackTrace();
            return false;
        }
    }

    /**
     * Get all reviews for a specific product, ordered by newest first.
     */
    public List<ProductReview> getReviewsByProduct(int productId) {
        try {
            ensureTableExists();
            return em.createQuery(
                "SELECT r FROM ProductReview r WHERE r.productId = :pid ORDER BY r.datePosted DESC",
                ProductReview.class)
                .setParameter("pid", productId)
                .getResultList();
        } catch (Exception e) {
            return null;
        }
    }

    /**
     * Get ALL customer reviews (for Admin Feedback Management).
     */
    public List<ProductReview> getAllReviews() {
        try {
            ensureTableExists();
            return em.createQuery(
                "SELECT r FROM ProductReview r ORDER BY r.datePosted DESC",
                ProductReview.class)
                .getResultList();
        } catch (Exception e) {
            return null;
        }
    }

    /**
     * Delete a review by ID (Admin action).
     */
    public boolean deleteReview(int reviewId) {
        try {
            ensureTableExists();
            ProductReview review = em.find(ProductReview.class, reviewId);
            if (review != null) {
                em.remove(review);
                return true;
            }
            return false;
        } catch (Exception e) {
            e.printStackTrace();
            return false;
        }
    }

    /**
     * Calculate average star rating for a product (e.g. 4.5).
     */
    public double getAverageRating(int productId) {
        try {
            ensureTableExists();
            Double avg = (Double) em.createQuery(
                "SELECT AVG(CAST(r.rating as double)) FROM ProductReview r WHERE r.productId = :pid")
                .setParameter("pid", productId)
                .getSingleResult();
            return avg != null ? Math.round(avg * 10.0) / 10.0 : 0.0;
        } catch (Exception e) {
            return 0.0;
        }
    }

    /**
     * Get total number of reviews for a product.
     */
    public int getReviewCount(int productId) {
        try {
            ensureTableExists();
            Long count = (Long) em.createQuery(
                "SELECT COUNT(r) FROM ProductReview r WHERE r.productId = :pid")
                .setParameter("pid", productId)
                .getSingleResult();
            return count != null ? count.intValue() : 0;
        } catch (Exception e) {
            return 0;
        }
    }

    /**
     * Get bulk map of average ratings for all products (Product ID -> Avg Rating).
     */
    public Map<Integer, Double> getAllAverageRatings() {
        Map<Integer, Double> result = new HashMap<>();
        try {
            ensureTableExists();
            List<Object[]> rows = em.createQuery(
                "SELECT r.productId, AVG(CAST(r.rating as double)) FROM ProductReview r GROUP BY r.productId")
                .getResultList();
            for (Object[] row : rows) {
                Integer pid = (Integer) row[0];
                Double avg = (Double) row[1];
                result.put(pid, avg != null ? Math.round(avg * 10.0) / 10.0 : 0.0);
            }
        } catch (Exception ignored) {
        }
        return result;
    }

    /**
     * Get bulk map of review counts for all products (Product ID -> Review Count).
     */
    public Map<Integer, Integer> getAllReviewCounts() {
        Map<Integer, Integer> result = new HashMap<>();
        try {
            ensureTableExists();
            List<Object[]> rows = em.createQuery(
                "SELECT r.productId, COUNT(r) FROM ProductReview r GROUP BY r.productId")
                .getResultList();
            for (Object[] row : rows) {
                Integer pid = (Integer) row[0];
                Long count = (Long) row[1];
                result.put(pid, count != null ? count.intValue() : 0);
            }
        } catch (Exception ignored) {
        }
        return result;
    }
}
