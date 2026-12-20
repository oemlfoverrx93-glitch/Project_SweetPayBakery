package com.sweetpay.controller;

import com.sweetpay.util.*;
import java.io.IOException;
import java.sql.Connection;
import java.sql.SQLException;
import java.util.List;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;

@WebServlet({"/review", "/admin/reviews"})
public class ReviewServlet extends HttpServlet {
    private boolean moderation(HttpServletRequest request) {
        return "/admin/reviews".equals(request.getServletPath());
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws IOException, ServletException {
        Integer userId = AuthSessionUtil.getUserId(request.getSession(false));
        if (userId == null) {
            response.sendRedirect(request.getContextPath()+"/login");
            return;
        }
        try (Connection c = DBContext.getConnection()) {
            if (moderation(request)) {
                request.setAttribute("pageTitle","Quản lý đánh giá");
                request.setAttribute("reviews",Sql.rows(c,
                    "SELECT r.*,p.product_name,o.order_code FROM product_reviews r " +
                    "JOIN products p ON r.product_id=p.product_id JOIN orders o ON r.order_id=o.order_id " +
                    "ORDER BY CASE WHEN r.visibility='pending' THEN 0 ELSE 1 END,r.review_id DESC"));
                request.getRequestDispatcher("/WEB-INF/views/operations/reviews.jsp").forward(request,response);
                return;
            }
            int orderId = Forms.integer(request,"id",0);
            var items = Sql.rows(c,
                "SELECT DISTINCT p.product_id,p.product_name,r.rating,r.comment,r.visibility,r.reply FROM orders o " +
                "JOIN order_details d ON d.order_id=o.order_id JOIN products p ON p.product_id=d.product_id " +
                "LEFT JOIN product_reviews r ON r.order_id=o.order_id AND r.product_id=p.product_id " +
                "WHERE o.order_id=? AND o.user_id=? AND o.order_status='completed'",orderId,userId);
            if (items.isEmpty()) {
                response.sendError(404);
                return;
            }
            request.setAttribute("items",items);
            request.setAttribute("orderId",orderId);
            request.getRequestDispatcher("/views/web/review.jsp").forward(request,response);
        } catch (IllegalArgumentException e) {
            response.sendError(400);
        } catch (SQLException | ClassNotFoundException e) {
            throw new ServletException(e);
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws IOException, ServletException {
        Integer userId = AuthSessionUtil.getUserId(request.getSession(false));
        if (userId == null || !CsrfUtil.isValid(request)) {
            response.sendError(403);
            return;
        }
        try (Connection c = DBContext.getConnection()) {
            int id = Forms.integer(request,"id",0);
            if (moderation(request)) {
                String visibility = Forms.text(request,"visibility",12,true);
                if (!List.of("visible","hidden","pending").contains(visibility)) {
                    response.sendError(400);
                    return;
                }
                int changed = Sql.update(c,"UPDATE product_reviews SET visibility=?,reply=? WHERE review_id=?",
                        visibility,Forms.text(request,"reply",1000,false),id);
                if (changed==0) { response.sendError(404); return; }
                Forms.flash(request,"Đã lưu đánh giá.",false);
                response.sendRedirect(request.getContextPath()+"/admin/reviews");
                return;
            }
            int product = Forms.integer(request,"productId",0);
            int rating = Forms.integer(request,"rating",0);
            if (rating < 1 || rating > 5) {
                response.sendError(400);
                return;
            }
            int inserted = Sql.update(c,
                "INSERT INTO product_reviews(order_id,product_id,rating,comment) " +
                "SELECT ?,?,?,? WHERE EXISTS (SELECT 1 FROM orders o JOIN order_details d ON d.order_id=o.order_id " +
                "WHERE o.order_id=? AND o.user_id=? AND o.order_status='completed' AND d.product_id=?) " +
                "AND NOT EXISTS (SELECT 1 FROM product_reviews WITH(UPDLOCK,HOLDLOCK) WHERE order_id=? AND product_id=?)",
                id,product,rating,Forms.text(request,"comment",1000,true),id,userId,product,id,product);
            if (inserted == 0) { response.sendError(409); return; }
            response.sendRedirect(request.getContextPath()+"/review?id="+id);
        } catch (IllegalArgumentException e) {
            response.sendError(400);
        } catch (SQLException | ClassNotFoundException e) {
            throw new ServletException(e);
        }
    }
}
