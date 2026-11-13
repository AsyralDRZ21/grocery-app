package com.freshcart.servlet;

import com.freshcart.ejb.ReviewBean;
import com.freshcart.entity.Customer;
import java.io.IOException;
import javax.ejb.EJB;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

@WebServlet(name = "ReviewServlet", urlPatterns = {"/ReviewServlet"})
public class ReviewServlet extends HttpServlet {

    @EJB
    private ReviewBean reviewBean;

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");
        HttpSession session = request.getSession();
        Customer customer = (Customer) session.getAttribute("currentCustomer");

        String productIdStr = request.getParameter("productId");
        int productId = 0;
        try {
            productId = Integer.parseInt(productIdStr);
        } catch (Exception e) {
            response.sendRedirect("index.jsp");
            return;
        }

        // Customer must be logged in to leave a review
        if (customer == null) {
            response.sendRedirect("login.jsp?redirect=product_detail.jsp?id=" + productId);
            return;
        }

        try {
            int rating = Integer.parseInt(request.getParameter("rating"));
            String comments = request.getParameter("comments");

            reviewBean.addReview(productId, customer.getId(), customer.getName(), rating, comments);

            response.sendRedirect("product_detail.jsp?id=" + productId + "&review=success");
        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect("product_detail.jsp?id=" + productId + "&review=error");
        }
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        response.sendRedirect("index.jsp");
    }
}
