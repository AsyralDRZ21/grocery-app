package com.freshcart.ejb;

import com.freshcart.entity.Product;
import java.util.List;
import javax.ejb.Stateless;
import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;

@Stateless
public class ProductBean {

    @PersistenceContext(unitName = "GroceryEnterpriseAppPU")
    private EntityManager em;

    // 1. CREATE: Tambah produk baru (dengan stock dan gambar)
    public void addProduct(String name, String description, double price, int stock, String imageName) {
        Product newProduct = new Product();
        newProduct.setName(name);
        newProduct.setDescription(description);
        newProduct.setPrice(java.math.BigDecimal.valueOf(price));
        newProduct.setStockQuantity(stock);
        newProduct.setImageName(imageName != null ? imageName : "");
        em.persist(newProduct);
    }

    // Overload: tanpa gambar
    public void addProduct(String name, String description, double price, int stock) {
        addProduct(name, description, price, stock, "");
    }

    // Overload: backward compatible
    public void addProduct(String name, String description, double price) {
        addProduct(name, description, price, 99, "");
    }

    // 2. READ: Ambil semua senarai produk (untuk Admin - termasuk out of stock)
    public List<Product> getAllProducts() {
        return em.createQuery("SELECT p FROM Product p ORDER BY p.description, p.name", Product.class)
                 .getResultList();
    }

    // 3. READ: Ambil produk yang ada stok sahaja (untuk Homepage)
    public List<Product> getInStockProducts() {
        return em.createQuery(
            "SELECT p FROM Product p WHERE p.stockQuantity > 0 ORDER BY p.description, p.name",
            Product.class).getResultList();
    }

    // 4. DELETE: Padam produk
    public void deleteProduct(int id) {
        Product p = em.find(Product.class, id);
        if (p != null) { em.remove(p); }
    }

    // 5. READ: Ambil SATU produk berdasarkan ID
    public Product getProductById(int id) {
        return em.find(Product.class, id);
    }

    // 6. UPDATE: Kemaskini produk termasuk stock dan gambar
    public void updateProduct(int id, String name, String description, double price, int stock, String imageName) {
        Product p = em.find(Product.class, id);
        if (p != null) {
            p.setName(name);
            p.setDescription(description);
            p.setPrice(java.math.BigDecimal.valueOf(price));
            p.setStockQuantity(stock);
            if (imageName != null && !imageName.isEmpty()) {
                p.setImageName(imageName);
            }
            em.merge(p);
        }
    }

    // Overload: tanpa gambar
    public void updateProduct(int id, String name, String description, double price, int stock) {
        updateProduct(id, name, description, price, stock, null);
    }

    // Overload: backward compatible
    public void updateProduct(int id, String name, String description, double price) {
        updateProduct(id, name, description, price, 99, null);
    }

    // 7. Tolak stok bila customer beli
    public void reduceStock(int productId, int quantity) {
        Product p = em.find(Product.class, productId);
        if (p != null && p.getStockQuantity() >= quantity) {
            p.setStockQuantity(p.getStockQuantity() - quantity);
            em.merge(p);
        }
    }
}