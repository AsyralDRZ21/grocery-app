package com.freshcart.servlet;

import com.freshcart.ejb.ReviewBean;
import java.io.IOException;
import javax.ejb.EJB;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

@WebServlet(name = "AdminFeedbackServlet", urlPatterns = {"/AdminFeedbackServlet"})
public class AdminFeedbackServlet extends HttpServlet {

    @EJB
    private ReviewBean reviewBean;

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        processRequest(request, response);
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        processRequest(request, response);
    }

    private void processRequest(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession();
        String adminCheck = (String) session.getAttribute("adminLog");

        if (adminCheck == null || !adminCheck.equals("yes")) {
            response.sendRedirect("login.jsp");
            return;
        }

        String action = request.getParameter("action");

        if ("delete".equalsIgnoreCase(action)) {
            try {
                int reviewId = Integer.parseInt(request.getParameter("id"));
                boolean deleted = reviewBean.deleteReview(reviewId);
                if (deleted) {
                    response.sendRedirect("admin_feedback.jsp?status=deleted");
                } else {
                    response.sendRedirect("admin_feedback.jsp?status=notfound");
                }
                return;
            } catch (Exception e) {
                e.printStackTrace();
                response.sendRedirect("admin_feedback.jsp?status=error");
                return;
            }
        }

        response.sendRedirect("admin_feedback.jsp");
    }
}
