package com.freshcart.servlet;

import com.freshcart.ejb.CustomerBean;
import java.io.IOException;
import javax.ejb.EJB;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

@WebServlet(name = "RegisterServlet", urlPatterns = {"/RegisterServlet"})
public class RegisterServlet extends HttpServlet {

    // Memanggil EJB (Reusable Asset) yang kita buat tadi
    @EJB
    private CustomerBean customerBean;

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        // 1. Tangkap data dari borang HTML (register.jsp)
        String name = request.getParameter("fullName");
        String email = request.getParameter("email");
        String phone = request.getParameter("phone");
        String password = request.getParameter("password");
        
        // 2. Hantar data ke EJB untuk disimpan ke Database
        boolean isSuccess = customerBean.registerCustomer(name, email, phone, password);
        
        // 3. Tentukan ke mana user akan pergi lepas daftar
        if (isSuccess) {
            // Kalau berjaya daftar, bawa user pergi login page
            response.sendRedirect("login.jsp?status=success");
        } else {
            // Kalau gagal, patah balik ke page register
            response.sendRedirect("register.jsp?error=true");
        }
    }
}