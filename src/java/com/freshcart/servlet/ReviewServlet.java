/*
 * Click nbfs://nbhost/SystemFileSystem/Templates/Licenses/license-default.txt to change this license
 * Click nbfs://nbhost/SystemFileSystem/Templates/Classes/Class.java to edit this template
 */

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
    protected void doPost(HttpServletRequest request,
                          HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");
        HttpSession session = request.getSession(false);

        // Check customer login
        if (session == null ||
            session.getAttribute("currentCustomer") == null) {
            response.sendRedirect("login.jsp");
            return;
        }

        Customer customer =
            (Customer) session.getAttribute("currentCustomer");

        try {
            int orderId = Integer.parseInt(
                request.getParameter("orderId"));

            int rating = Integer.parseInt(
                request.getParameter("rating"));

            String reviewText = request.getParameter("reviewText");

            boolean success = reviewBean.submitReview(
                orderId,
                customer.getId(),
                rating,
                reviewText
            );

            if (success) {
                response.sendRedirect(
                    "user_dashboard.jsp?review=success");
            } else {
                response.sendRedirect(
                    "user_dashboard.jsp?review=failed");
            }

        } catch (Exception e) {
            response.sendRedirect(
                "user_dashboard.jsp?review=failed");
        }
    }
}
