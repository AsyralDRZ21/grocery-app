package com.freshcart.servlet;

import com.freshcart.ejb.CustomerBean;
import com.freshcart.entity.Customer;
import java.io.IOException;
import javax.ejb.EJB;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

@WebServlet(name = "LoginServlet", urlPatterns = {"/LoginServlet"})
public class LoginServlet extends HttpServlet {

    @EJB
    private CustomerBean customerBean;

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        // 1. Tangkap emel dan password dari borang login.jsp
        String email = request.getParameter("email");
        String password = request.getParameter("password");
        
        // --- TAMBAHAN: KOD LOGIN KHAS UNTUK ADMIN ---
        if ("admin@martify.com".equals(email) && "admin123".equals(password)) {
            HttpSession session = request.getSession();
            session.setAttribute("adminLog", "yes"); // Tanda/cop sebagai Admin
            response.sendRedirect("admin_dashboard.jsp"); // Bawa terus ke dashboard admin
            return; // Berhenti di sini, jangan baca kod bawah lagi
        }
        // --- TAMAT KOD ADMIN ---
        
        // 2. Suruh EJB tolong semak dalam database untuk pelanggan biasa
        Customer loggedInCustomer = customerBean.loginCustomer(email, password);
        
        // 3. Buat keputusan berdasarkan hasil carian
        if (loggedInCustomer != null) {
            // JIKA BERJAYA: Kita simpan maklumat pelanggan ni dalam 'Session'
            HttpSession session = request.getSession();
            session.setAttribute("currentCustomer", loggedInCustomer);
            
            // Bawa pelanggan masuk ke kedai (index.jsp)
            response.sendRedirect("index.jsp");
        } else {
            // JIKA GAGAL: Tendang balik ke page login
            response.sendRedirect("login.jsp?error=invalid");
        }
    }
}