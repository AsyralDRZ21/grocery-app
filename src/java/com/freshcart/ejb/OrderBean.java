package com.freshcart.ejb;

import com.freshcart.entity.CustomerOrder;
import com.freshcart.entity.Product;
import com.freshcart.model.CartItem;
import com.freshcart.model.SalesReportItem;
import com.freshcart.model.TopProductSale;
import java.math.BigDecimal;
import java.util.ArrayList;
import java.util.Date;
import java.util.List;
import java.util.Random;
import javax.ejb.Stateless;
import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;
import javax.persistence.Query;

@Stateless
public class OrderBean {

    @PersistenceContext(unitName = "GroceryEnterpriseAppPU")
    private EntityManager em;

    public int placeOrder(int customerId, double totalAmount, List<CartItem> cartItems) {
        try {
            CustomerOrder order = new CustomerOrder();
            order.setAmount(java.math.BigDecimal.valueOf(totalAmount));
            order.setCustomerId(customerId);
            order.setDateCreated(new Date());

            int confirmNum = new Random().nextInt(900000) + 100000;
            order.setConfirmationNumber(confirmNum);

            em.persist(order);
            em.flush();

            for (CartItem item : cartItems) {
                em.createNativeQuery(
                    "INSERT INTO ORDERED_PRODUCT (CUSTOMER_ORDER_ID, PRODUCT_ID, QUANTITY) VALUES (?, ?, ?)")
                  .setParameter(1, order.getId())
                  .setParameter(2, item.getProduct().getId())
                  .setParameter(3, item.getQuantity())
                  .executeUpdate();

                Product p = em.find(Product.class, item.getProduct().getId());
                if (p != null) {
                    int newStock = p.getStockQuantity() - item.getQuantity();
                    p.setStockQuantity(newStock < 0 ? 0 : newStock);
                    em.merge(p);
                }
            }

            return confirmNum;

        } catch (Exception e) {
            e.printStackTrace();
            return 0;
        }
    }

    public List<CustomerOrder> getCustomerOrders(int customerId) {
        try {
            return em.createQuery(
                "SELECT o FROM CustomerOrder o WHERE o.customerId = :custId ORDER BY o.id DESC",
                CustomerOrder.class)
                .setParameter("custId", customerId)
                .getResultList();
        } catch (Exception e) {
            return null;
        }
    }

    public List<CustomerOrder> getAllOrders() {
        try {
            return em.createQuery(
                "SELECT o FROM CustomerOrder o ORDER BY o.id DESC",
                CustomerOrder.class)
                .getResultList();
        } catch (Exception e) {
            return null;
        }
    }

    public int getOrderItemCount(int orderId) {
        try {
            Long count = (Long) em.createQuery(
                "SELECT SUM(op.quantity) FROM OrderedProduct op WHERE op.orderedProductPK.customerOrderId = :orderId")
                .setParameter("orderId", orderId)
                .getSingleResult();
            return count != null ? count.intValue() : 0;
        } catch (Exception e) {
            return 0;
        }
    }

    /**
     * GENERATE REPORT: Filter by Date range and Product Type (Category)
     */
    public List<SalesReportItem> getSalesReport(Date startDate, Date endDate, String category) {
        List<SalesReportItem> results = new ArrayList<>();
        try {
            StringBuilder sql = new StringBuilder();
            sql.append("SELECT o.ID, o.DATE_CREATED, o.CUSTOMER_ID, c.NAME, ");
            sql.append("       p.ID AS PROD_ID, p.NAME AS PROD_NAME, p.DESCRIPTION AS CATEGORY, ");
            sql.append("       p.PRICE, op.QUANTITY, (op.QUANTITY * p.PRICE) AS SUBTOTAL ");
            sql.append("FROM CUSTOMER_ORDER o ");
            sql.append("JOIN ORDERED_PRODUCT op ON o.ID = op.CUSTOMER_ORDER_ID ");
            sql.append("JOIN PRODUCT p ON op.PRODUCT_ID = p.ID ");
            sql.append("LEFT JOIN CUSTOMER c ON o.CUSTOMER_ID = c.ID ");
            sql.append("WHERE 1=1 ");

            if (startDate != null) {
                sql.append("AND o.DATE_CREATED >= ? ");
            }
            if (endDate != null) {
                sql.append("AND o.DATE_CREATED <= ? ");
            }
            if (category != null && !category.trim().isEmpty() && !category.equalsIgnoreCase("all")) {
                sql.append("AND LOWER(p.DESCRIPTION) = LOWER(?) ");
            }

            sql.append("ORDER BY o.DATE_CREATED DESC, o.ID DESC");

            Query query = em.createNativeQuery(sql.toString());

            int paramIndex = 1;
            if (startDate != null) {
                query.setParameter(paramIndex++, startDate);
            }
            if (endDate != null) {
                query.setParameter(paramIndex++, endDate);
            }
            if (category != null && !category.trim().isEmpty() && !category.equalsIgnoreCase("all")) {
                query.setParameter(paramIndex++, category.trim());
            }

            List<?> rows = query.getResultList();
            for (Object obj : rows) {
                Object[] row = (Object[]) obj;
                int orderId = ((Number) row[0]).intValue();
                Date dateCreated = (Date) row[1];
                int customerId = row[2] != null ? ((Number) row[2]).intValue() : 0;
                String custName = row[3] != null ? (String) row[3] : ("Customer #" + customerId);
                int prodId = ((Number) row[4]).intValue();
                String prodName = (String) row[5];
                String prodCat = (String) row[6];
                BigDecimal unitPrice = row[7] instanceof BigDecimal ? (BigDecimal) row[7] : BigDecimal.valueOf(((Number) row[7]).doubleValue());
                int qty = ((Number) row[8]).intValue();
                BigDecimal subtotal = row[9] instanceof BigDecimal ? (BigDecimal) row[9] : BigDecimal.valueOf(((Number) row[9]).doubleValue());

                results.add(new SalesReportItem(orderId, dateCreated, customerId, custName, prodId, prodName, prodCat, unitPrice, qty, subtotal));
            }

        } catch (Exception e) {
            e.printStackTrace();
        }
        return results;
    }

    /**
     * DRAFT SALE / BEST SELLERS: Yang Paling Laku
     * Returns products ranked by total units sold and total revenue.
     */
    public List<TopProductSale> getTopSellingProducts(int limit) {
        List<TopProductSale> list = new ArrayList<>();
        try {
            String sql = 
                "SELECT p.ID, p.NAME, p.DESCRIPTION, p.PRICE, p.STOCK_QUANTITY, p.IMAGE_NAME, " +
                "       SUM(op.QUANTITY) AS TOTAL_SOLD, " +
                "       SUM(op.QUANTITY * p.PRICE) AS TOTAL_REVENUE " +
                "FROM ORDERED_PRODUCT op " +
                "JOIN PRODUCT p ON op.PRODUCT_ID = p.ID " +
                "GROUP BY p.ID, p.NAME, p.DESCRIPTION, p.PRICE, p.STOCK_QUANTITY, p.IMAGE_NAME " +
                "ORDER BY TOTAL_SOLD DESC";

            Query q = em.createNativeQuery(sql);
            if (limit > 0) {
                q.setMaxResults(limit);
            }

            List<?> rows = q.getResultList();
            for (Object obj : rows) {
                Object[] row = (Object[]) obj;
                int prodId = ((Number) row[0]).intValue();
                String name = (String) row[1];
                String cat = (String) row[2];
                BigDecimal price = row[3] instanceof BigDecimal ? (BigDecimal) row[3] : BigDecimal.valueOf(((Number) row[3]).doubleValue());
                int stock = row[4] != null ? ((Number) row[4]).intValue() : 0;
                String img = row[5] != null ? (String) row[5] : "";
                int totalSold = ((Number) row[6]).intValue();
                BigDecimal revenue = row[7] instanceof BigDecimal ? (BigDecimal) row[7] : BigDecimal.valueOf(((Number) row[7]).doubleValue());

                list.add(new TopProductSale(prodId, name, cat, price, stock, img, totalSold, revenue));
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return list;
    }

    /**
     * DRAFT SALE / SLOW-MOVING: Yang Kurang Laku / Belum Laku
     * Products with lowest or zero sales, ideal for promotions or drafting clearance sales.
     */
    public List<TopProductSale> getSlowSellingProducts(int limit) {
        List<TopProductSale> list = new ArrayList<>();
        try {
            String sql = 
                "SELECT p.ID, p.NAME, p.DESCRIPTION, p.PRICE, p.STOCK_QUANTITY, p.IMAGE_NAME, " +
                "       COALESCE(SUM(op.QUANTITY), 0) AS TOTAL_SOLD, " +
                "       COALESCE(SUM(op.QUANTITY * p.PRICE), 0) AS TOTAL_REVENUE " +
                "FROM PRODUCT p " +
                "LEFT JOIN ORDERED_PRODUCT op ON p.ID = op.PRODUCT_ID " +
                "GROUP BY p.ID, p.NAME, p.DESCRIPTION, p.PRICE, p.STOCK_QUANTITY, p.IMAGE_NAME " +
                "ORDER BY TOTAL_SOLD ASC, p.STOCK_QUANTITY DESC";

            Query q = em.createNativeQuery(sql);
            if (limit > 0) {
                q.setMaxResults(limit);
            }

            List<?> rows = q.getResultList();
            for (Object obj : rows) {
                Object[] row = (Object[]) obj;
                int prodId = ((Number) row[0]).intValue();
                String name = (String) row[1];
                String cat = (String) row[2];
                BigDecimal price = row[3] instanceof BigDecimal ? (BigDecimal) row[3] : BigDecimal.valueOf(((Number) row[3]).doubleValue());
                int stock = row[4] != null ? ((Number) row[4]).intValue() : 0;
                String img = row[5] != null ? (String) row[5] : "";
                int totalSold = ((Number) row[6]).intValue();
                BigDecimal revenue = row[7] instanceof BigDecimal ? (BigDecimal) row[7] : BigDecimal.valueOf(((Number) row[7]).doubleValue());

                list.add(new TopProductSale(prodId, name, cat, price, stock, img, totalSold, revenue));
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return list;
    }
}
