package com.freshcart.servlet;

import com.freshcart.ejb.ReviewBean;
import java.io.IOException;
import java.io.UnsupportedEncodingException;
import java.net.URLEncoder;
import java.util.ArrayList;
import java.util.List;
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

        request.setCharacterEncoding("UTF-8");

        HttpSession session = request.getSession(false);
        String adminCheck = (session != null) ? (String) session.getAttribute("adminLog") : null;

        if (adminCheck == null || !"yes".equals(adminCheck)) {
            response.sendRedirect("login.jsp");
            return;
        }

        String action = request.getParameter("action");

        if ("delete".equalsIgnoreCase(action)) {
            try {
                int reviewId = Integer.parseInt(request.getParameter("id"));
                boolean deleted = reviewBean.deleteReview(reviewId);
                redirectWithStatus(request, response, deleted ? "deleted" : "notfound", null);
                return;
            } catch (Exception e) {
                e.printStackTrace();
                redirectWithStatus(request, response, "error", null);
                return;
            }
        } else if ("bulkDelete".equalsIgnoreCase(action)) {
            try {
                String[] rawIds = request.getParameterValues("selectedIds");
                List<Integer> ids = new ArrayList<>();
                if (rawIds != null) {
                    for (String rawId : rawIds) {
                        if (rawId != null && !rawId.trim().isEmpty()) {
                            ids.add(Integer.parseInt(rawId.trim()));
                        }
                    }
                }
                if (ids.isEmpty()) {
                    redirectWithStatus(request, response, "none_selected", null);
                    return;
                }
                int count = reviewBean.deleteReviews(ids);
                if (count > 0) {
                    redirectWithStatus(request, response, "bulk_deleted", "count=" + count);
                } else {
                    redirectWithStatus(request, response, "notfound", null);
                }
                return;
            } catch (Exception e) {
                e.printStackTrace();
                redirectWithStatus(request, response, "error", null);
                return;
            }
        } else if ("reply".equalsIgnoreCase(action)) {
            try {
                int reviewId = Integer.parseInt(request.getParameter("id"));
                String adminReply = request.getParameter("adminReply");
                if (adminReply == null || adminReply.trim().isEmpty()) {
                    redirectWithStatus(request, response, "invalid_reply", null);
                    return;
                }
                boolean saved = reviewBean.replyToReview(reviewId, adminReply);
                redirectWithStatus(request, response, saved ? "replied" : "notfound", null);
                return;
            } catch (Exception e) {
                e.printStackTrace();
                redirectWithStatus(request, response, "error", null);
                return;
            }
        } else if ("deleteReply".equalsIgnoreCase(action)) {
            try {
                int reviewId = Integer.parseInt(request.getParameter("id"));
                boolean cleared = reviewBean.clearAdminReply(reviewId);
                redirectWithStatus(request, response, cleared ? "reply_deleted" : "notfound", null);
                return;
            } catch (Exception e) {
                e.printStackTrace();
                redirectWithStatus(request, response, "error", null);
                return;
            }
        }

        response.sendRedirect("admin_feedback.jsp");
    }

    private void redirectWithStatus(HttpServletRequest request, HttpServletResponse response,
                                    String status, String extraParam)
            throws IOException {
        StringBuilder url = new StringBuilder("admin_feedback.jsp?status=");
        url.append(encodeParam(status));
        if (extraParam != null && !extraParam.isEmpty()) {
            url.append("&").append(extraParam);
        }
        appendFilterParam(url, "rating", request.getParameter("rating"));
        appendFilterParam(url, "replyStatus", request.getParameter("replyStatus"));
        appendFilterParam(url, "q", request.getParameter("q"));
        response.sendRedirect(url.toString());
    }

    private void appendFilterParam(StringBuilder url, String key, String value)
            throws UnsupportedEncodingException {
        if (value != null && !value.trim().isEmpty()) {
            url.append("&").append(key).append("=").append(encodeParam(value.trim()));
        }
    }

    private String encodeParam(String value) throws UnsupportedEncodingException {
        return URLEncoder.encode(value, "UTF-8");
    }
}
