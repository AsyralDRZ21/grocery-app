package com.freshcart.servlet;

import com.freshcart.ejb.ProductBean;
import java.io.IOException;
import javax.ejb.EJB;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

@WebServlet(name = "AdminProductServlet", urlPatterns = {"/AdminProductServlet"})
public class AdminProductServlet extends HttpServlet {

    @EJB
    private ProductBean productBean;

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        String action = request.getParameter("action");
        
        // Semak apa yang Admin nak buat
        if ("add".equals(action)) {
            String name     = request.getParameter("prodName");
            String category = request.getParameter("category");
            double price    = Double.parseDouble(request.getParameter("price"));
            int stock       = Integer.parseInt(request.getParameter("stock"));
            String imgName  = request.getParameter("imageName");
            productBean.addProduct(name, category, price, stock, imgName);
        } 
        else if ("delete".equals(action)) {
            int id = Integer.parseInt(request.getParameter("id"));
            
            // Padam dari database
            productBean.deleteProduct(id);
        }
        
        // Refresh muka surat admin
        response.sendRedirect("admin_products.jsp");
    }
}