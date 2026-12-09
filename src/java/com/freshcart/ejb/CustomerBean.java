package com.freshcart.ejb;

import com.freshcart.entity.Customer;
import javax.ejb.Stateless;
import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;

@Stateless
public class CustomerBean {

    // Ini cara EJB panggil JPA untuk bersembang dengan Database
    @PersistenceContext(unitName = "GroceryEnterpriseAppPU") 
    private EntityManager em;

    // Method untuk daftar pelanggan baru (Boleh diguna semula)
    public boolean registerCustomer(String name, String email, String phone, String password) {
        try {
            if (email == null || email.trim().isEmpty()) {
                return false;
            }
            String cleanEmail = email.trim();
            Long existingCount = em.createQuery(
                "SELECT COUNT(c) FROM Customer c WHERE LOWER(c.email) = LOWER(:email)",
                Long.class)
                .setParameter("email", cleanEmail)
                .getSingleResult();
            if (existingCount != null && existingCount > 0) {
                return false;
            }

            Customer newCustomer = new Customer();
            newCustomer.setName(name != null ? name.trim() : "");
            newCustomer.setEmail(cleanEmail);
            newCustomer.setPhone(phone != null ? phone.trim() : "");
            newCustomer.setPassword(password);
            
            // Simpan ke dalam database
            em.persist(newCustomer);
            return true;
        } catch (Exception e) {
            e.printStackTrace();
            return false;
        }
    }
    // Method untuk semak login pelanggan
    public Customer loginCustomer(String email, String password) {
        try {
            // Kita guna JPQL (Java Persistence Query Language) untuk cari padanan emel & password
            Customer cust = (Customer) em.createQuery("SELECT c FROM Customer c WHERE c.email = :email AND c.password = :password")
                                         .setParameter("email", email)
                                         .setParameter("password", password)
                                         .getSingleResult();
            return cust;
        } catch (Exception e) {
            // Kalau tak jumpa (mungkin salah emel atau password), ia akan return null
            return null;
        }
    }
}