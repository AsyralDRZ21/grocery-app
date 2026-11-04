package com.freshcart.ejb;

import com.freshcart.entity.CustomerOrder;
import com.freshcart.entity.Product;
import com.freshcart.model.CartItem;
import java.util.Date;
import java.util.List;
import java.util.Random;
import javax.ejb.Stateless;
import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;

@Stateless
public class OrderBean {

    @PersistenceContext(unitName = "GroceryEnterpriseAppPU")
    private EntityManager em;

    public int placeOrder(int customerId, double totalAmount, List<CartItem> cartItems) {
        try {
            // 1. Cipta rekod order utama
            CustomerOrder order = new CustomerOrder();
            order.setAmount(java.math.BigDecimal.valueOf(totalAmount));
            order.setCustomerId(customerId);
            order.setDateCreated(new Date()); // ← Set tarikh & masa sekarang

            //  nombor resit random 6 digit
            int confirmNum = new Random().nextInt(900000) + 100000;
            order.setConfirmationNumber(confirmNum);

            // Simpan order ke database
            em.persist(order);
            em.flush();

            // 2. Simpan items dan KURANGKAN STOCK secara automatik
            for (CartItem item : cartItems) {
                // Simpan ke ordered_product table
                em.createNativeQuery(
                    "INSERT INTO ORDERED_PRODUCT (CUSTOMER_ORDER_ID, PRODUCT_ID, QUANTITY) VALUES (?, ?, ?)")
                  .setParameter(1, order.getId())
                  .setParameter(2, item.getProduct().getId())
                  .setParameter(3, item.getQuantity())
                  .executeUpdate();

                // Kurangkan stok produk (real-time stock decrease)
                Product p = em.find(Product.class, item.getProduct().getId());
                if (p != null) {
                    int newStock = p.getStockQuantity() - item.getQuantity();
                    p.setStockQuantity(newStock < 0 ? 0 : newStock); // tak boleh jadi negatif
                    em.merge(p);
                }
            }

            return confirmNum;

        } catch (Exception e) {
            e.printStackTrace();
            return 0;
        }
    }

    // Ambil orders untuk SATU customer (User Dashboard)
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

    // Ambil SEMUA orders (Admin Dashboard)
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

    // Ambil jumlah item dalam satu order
    public int getOrderItemCount(int orderId) {
        try {
            Long count = (Long) em.createQuery(
                "SELECT SUM(op.quantity) FROM OrderedProduct op WHERE op.customerOrderId = :orderId")
                .setParameter("orderId", orderId)
                .getSingleResult();
            return count != null ? count.intValue() : 0;
        } catch (Exception e) {
            return 0;
        }
    }
}