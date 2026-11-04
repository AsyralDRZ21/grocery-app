package com.freshcart.servlet;

import com.freshcart.ejb.OrderBean;
import com.freshcart.entity.Customer;
import com.freshcart.model.CartItem;
import java.io.IOException;
import java.util.List;
import javax.ejb.EJB;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

@WebServlet(name = "CheckoutServlet", urlPatterns = {"/CheckoutServlet"})
public class CheckoutServlet extends HttpServlet {

    @EJB
    private OrderBean orderBean;

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        HttpSession session = request.getSession();
        Customer customer = (Customer) session.getAttribute("currentCustomer");
        List<CartItem> cart = (List<CartItem>) session.getAttribute("cart");
        
        // Halang penceroboh: Kalau belum login, suruh login dulu
        if (customer == null) {
            response.sendRedirect("login.jsp");
            return;
        }
        
        // Kira jumlah harga sekali lagi
        double totalAmount = 0;
        if (cart != null && !cart.isEmpty()) {
            for (CartItem item : cart) {
                totalAmount += (item.getProduct().getPrice().doubleValue() * item.getQuantity());
            }
            
            // Simpan Order ke Database!
            int confirmationNumber = orderBean.placeOrder(customer.getId(), totalAmount, cart);
            
            // Kosongkan Troli selepas selamat dibayar
            session.removeAttribute("cart");
            
            // Lompat ke muka surat resit dan bawa nombor resit bersama
            response.sendRedirect("receipt.jsp?confirm=" + confirmationNumber);
        } else {
            response.sendRedirect("cart.jsp");
        }
    }
}