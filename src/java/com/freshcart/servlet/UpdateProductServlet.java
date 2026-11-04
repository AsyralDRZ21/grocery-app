package com.freshcart.servlet;

import com.freshcart.ejb.ProductBean;
import java.io.IOException;
import javax.ejb.EJB;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

@WebServlet(name = "UpdateProductServlet", urlPatterns = {"/UpdateProductServlet"})
public class UpdateProductServlet extends HttpServlet {

    @EJB
    private ProductBean productBean;

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        int id          = Integer.parseInt(request.getParameter("id"));
        String name     = request.getParameter("name");
        String desc     = request.getParameter("description");
        double price    = Double.parseDouble(request.getParameter("price"));
        int stock       = Integer.parseInt(request.getParameter("stock"));
        String imgName  = request.getParameter("imageName"); // boleh kosong = tak tukar

        productBean.updateProduct(id, name, desc, price, stock, imgName);
        response.sendRedirect("admin_products.jsp");
    }
}