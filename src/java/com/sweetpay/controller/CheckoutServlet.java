package com.sweetpay.controller;

import com.sweetpay.model.CartItem;
import com.sweetpay.dao.VoucherDAO;
import com.sweetpay.dao.VoucherDAO.VoucherValidationResult;
import java.io.IOException;
import java.math.BigDecimal;
import java.util.Map;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

@WebServlet(name = "CheckoutServlet", urlPatterns = {"/checkout"})
public class CheckoutServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        if (!com.sweetpay.util.CsrfUtil.isValid(request)) {
            response.sendError(HttpServletResponse.SC_FORBIDDEN);
            return;
        }
        doGet(request, response);
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession();
        Integer userId = getLoggedInUserId(session);
        if (userId == null) {
            response.sendRedirect(request.getContextPath() + "/home?error=login-required");
            return;
        }

        Map<Integer, CartItem> cart = getCart(session);

        if (cart == null || cart.isEmpty()) {
            response.sendRedirect(request.getContextPath() + "/cart");
            return;
        }

        com.sweetpay.dao.ProductDAO products=new com.sweetpay.dao.ProductDAO();
        for(CartItem item:cart.values()) {
            com.sweetpay.model.Product current=products.getProductById(item.getProduct().getProductId());
            if(current==null) { response.sendRedirect(request.getContextPath()+"/cart?error=product-unavailable"); return; }
            item.setProduct(current);
        }
        BigDecimal subtotal = calculateGrandTotal(cart);
        BigDecimal discountAmount = BigDecimal.ZERO;
        BigDecimal totalAfterDiscount = subtotal;

        String voucherCode = request.getParameter("removeVoucher") != null ? null : trimToNull(request.getParameter("voucherCode"));
        if (voucherCode != null) {
            VoucherValidationResult voucherValidation = new VoucherDAO().validateVoucher(voucherCode, subtotal);
            if (voucherValidation.isValid()) {
                voucherCode = voucherValidation.getVoucherCode();
                discountAmount = voucherValidation.getDiscountAmount();
                totalAfterDiscount = subtotal.subtract(discountAmount);
                if (totalAfterDiscount.compareTo(BigDecimal.ZERO) < 0) {
                    totalAfterDiscount = BigDecimal.ZERO;
                }
                request.setAttribute("voucherSuccess", "Đã áp dụng mã " + voucherCode + ".");
            } else {
                request.setAttribute("voucherError", voucherValidation.getMessage());
            }
        }

        request.setAttribute("userId", userId);
        request.setAttribute("subtotal", subtotal);
        request.setAttribute("discountAmount", discountAmount);
        request.setAttribute("grandTotal", totalAfterDiscount);
        request.setAttribute("voucherCode", voucherCode);
        request.getRequestDispatcher("/views/web/checkout.jsp").forward(request, response);
    }

    @SuppressWarnings("unchecked")
    private Map<Integer, CartItem> getCart(HttpSession session) {
        return (Map<Integer, CartItem>) session.getAttribute("cart");
    }

    private BigDecimal calculateGrandTotal(Map<Integer, CartItem> cart) {
        BigDecimal total = BigDecimal.ZERO;
        for (CartItem item : cart.values()) {
            if (item == null || item.getProduct() == null || item.getQuantity() <= 0) {
                continue;
            }
            BigDecimal unitPrice = item.getProduct().getSalePrice() != null
                    ? item.getProduct().getSalePrice()
                    : item.getProduct().getPrice();
            if (unitPrice == null) {
                unitPrice = BigDecimal.ZERO;
            }
            total = total.add(unitPrice.multiply(BigDecimal.valueOf(item.getQuantity())));
        }
        return total;
    }

    private Integer getLoggedInUserId(HttpSession session) {
        Object userObj = session.getAttribute("userId");
        if (userObj instanceof Integer) {
            return (Integer) userObj;
        }
        return null;
    }

    private String trimToNull(String value) {
        if (value == null) {
            return null;
        }
        String trimmed = value.trim();
        return trimmed.isEmpty() ? null : trimmed;
    }
}
