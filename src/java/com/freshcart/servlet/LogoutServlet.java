package com.freshcart.servlet;

import java.io.IOException;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

@WebServlet(name = "LogoutServlet", urlPatterns = {"/LogoutServlet"})
public class LogoutServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        // Dapatkan sesi (session) pelanggan sekarang
        HttpSession session = request.getSession();
        
        // Padam semua maklumat login dari memori
        session.invalidate();
        
        // Tendang pelanggan balik ke muka depan
        response.sendRedirect("index.jsp");
    }
}