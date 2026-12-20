package com.sweetpay.controller;

import com.sweetpay.util.*;
import java.io.IOException;
import java.sql.Connection;
import java.sql.SQLException;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;

@WebServlet("/profile")
public class ProfileServlet extends HttpServlet {
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws IOException, ServletException {
        if (AuthSessionUtil.getUserId(request.getSession(false)) == null) {
            response.sendRedirect(request.getContextPath() + "/login?redirect=/profile");
            return;
        }
        request.getRequestDispatcher("/views/web/profile.jsp").forward(request, response);
    }

    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws IOException, ServletException {
        Integer id = AuthSessionUtil.getUserId(request.getSession(false));
        if (id == null || !CsrfUtil.isValid(request)) {
            response.sendError(403);
            return;
        }
        String name = java.util.Objects.toString(request.getParameter("name"), "").trim();
        String phone = java.util.Objects.toString(request.getParameter("phone"), "").trim();
        String address = java.util.Objects.toString(request.getParameter("address"), "").trim();
        if (name.isEmpty() || name.length()>100 || !phone.matches("([0-9]{10,11})?") || address.length()>255) {
            request.setAttribute("error","Kiểm tra lại họ tên, địa chỉ và số điện thoại (10–11 chữ số).");
            doGet(request,response);
            return;
        }
        try (Connection c = DBContext.getConnection()) {
            Sql.update(c,"UPDATE users SET full_name=?, phone=?, address=? WHERE user_id=?",name,phone,address,id);
        } catch (SQLException | ClassNotFoundException ex) {
            throw new ServletException(ex);
        }
        response.sendRedirect(request.getContextPath()+"/profile?saved=1");
    }
}
