package com.freshcart.servlet;

import com.freshcart.ejb.ProductBean;
import com.freshcart.entity.Product;
import com.freshcart.model.CartItem;
import java.io.IOException;
import java.util.ArrayList;
import java.util.List;
import javax.ejb.EJB;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

@WebServlet(name = "CartServlet", urlPatterns = {"/CartServlet"})
public class CartServlet extends HttpServlet {

    @EJB
    private ProductBean productBean;

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        String action = request.getParameter("action");
        HttpSession session = request.getSession();
        
        // 1. Ambil troli dari memori
        List<CartItem> cart = (List<CartItem>) session.getAttribute("cart");
        if (cart == null) {
            cart = new ArrayList<>();
        }

        // 2. JIKA ACTION = ADD (Tambah Barang)
        if ("add".equals(action)) {
            int productId = Integer.parseInt(request.getParameter("productId"));
            Product p = productBean.getProductById(productId);

            if (p != null) {
                boolean itemExists = false;
                for (CartItem item : cart) {
                    if (item.getProduct().getId().equals(p.getId())) {
                        item.setQuantity(item.getQuantity() + 1);
                        itemExists = true;
                        break;
                    }
                }
                if (!itemExists) {
                    cart.add(new CartItem(p, 1));
                }
            }
            session.setAttribute("cart", cart);
            
            // PENTING: Lepas tambah barang, kekal di muka depan!
            response.sendRedirect("index.jsp");
        } 
        
        // 3. JIKA ACTION = REMOVE (Buang Barang dari Troli)
        else if ("remove".equals(action)) {
            int productId = Integer.parseInt(request.getParameter("productId"));
            
            // Cari barang tu dalam troli dan buang
            cart.removeIf(item -> item.getProduct().getId().equals(productId));
            session.setAttribute("cart", cart);
            
            // PENTING: Lepas buang barang, kekal di halaman troli (cart.jsp)
            response.sendRedirect("cart.jsp");
        }
    }
}