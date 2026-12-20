<%@page import="com.sweetpay.model.CartItem"%>
<%@page import="java.math.BigDecimal"%>
<%@page import="java.util.Map"%>
<%@page import="com.sweetpay.util.CsrfUtil"%>
<%@page import="com.sweetpay.util.HtmlUtil"%>
<%@page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Thanh toán - SweetPay Bakery</title>
    <link rel="stylesheet" href="<%=request.getContextPath()%>/assets/buoi4/bakery.css">
    <link rel="stylesheet" href="<%=request.getContextPath()%>/assets/css/checkout.css">
    <link rel="stylesheet" href="<%=request.getContextPath()%>/assets/css/store.css">
</head>
<body>
<%
    Map<Integer, CartItem> cart = (Map<Integer, CartItem>) session.getAttribute("cart");
    String csrfToken = CsrfUtil.getToken(session);
    BigDecimal subtotal = (BigDecimal) request.getAttribute("subtotal");
    BigDecimal discountAmount = (BigDecimal) request.getAttribute("discountAmount");
    BigDecimal grandTotal = (BigDecimal) request.getAttribute("grandTotal");
    if (grandTotal == null) {
        grandTotal = BigDecimal.ZERO;
    }
    if (subtotal == null) {
        subtotal = grandTotal;
    }
    if (discountAmount == null) {
        discountAmount = BigDecimal.ZERO;
    }
    String error = (String) request.getAttribute("error");
    String voucherCode = (String) request.getAttribute("voucherCode");
    if (voucherCode == null && request.getParameter("removeVoucher") == null) {
        voucherCode = request.getParameter("voucherCode");
    }
    String voucherSuccess = (String) request.getAttribute("voucherSuccess");
    String voucherError = (String) request.getAttribute("voucherError");
    String base = request.getContextPath();
    int cartCount = cart == null ? 0 : cart.values().stream().mapToInt(CartItem::getQuantity).sum();
    com.sweetpay.model.User customer = (com.sweetpay.model.User) session.getAttribute("user");
    boolean pickup = "pickup".equals(request.getParameter("receiveMethod"));
    String method = request.getParameter("paymentMethod");
    boolean bank = method == null || "BANK_TRANSFER".equals(method);
    java.text.NumberFormat money = java.text.NumberFormat.getIntegerInstance(java.util.Locale.forLanguageTag("vi-VN"));
    java.util.function.BiFunction<String,String,String> value = (key, fallback) ->
        HtmlUtil.escape(request.getParameter(key) == null ? fallback : request.getParameter(key));
%>
<%@include file="checkout-header.jspf"%>
<main class="wrap main">
    <div class="page-head">
        <h1>Đặt hàng và thanh toán</h1>
        <p class="muted"><a href="<%=base%>/cart">Giỏ hàng</a> › Thông tin nhận bánh › Thanh toán</p>
    </div>
    <% if (error != null) { %><p class="panel" role="alert"><%=HtmlUtil.escape(error)%></p><% } %>
    <% if (cartCount == 0) { %>
        <p>Giỏ hàng đang trống. <a href="<%=base%>/products">Chọn bánh</a></p>
    <% } else { %>
    <form class="split" id="checkoutForm" action="<%=base%>/place-order" method="post">
        <input type="hidden" name="csrfToken" value="<%=csrfToken%>">
        <section class="panel">
            <h2>Thông tin nhận bánh</h2>
            <div class="stack">
                <div class="grid2">
                    <label class="field">Người nhận *
                        <input name="recipientName" autocomplete="name" maxlength="100" required value="<%=value.apply("recipientName",customer.getFullName())%>">
                    </label>
                    <label class="field">Số điện thoại *
                        <input name="recipientPhone" type="tel" autocomplete="tel" required maxlength="19" value="<%=value.apply("recipientPhone",customer.getPhone())%>">
                    </label>
                </div>
                <div class="payment-choices">
                    <label class="check"><input type="radio" name="receiveMethod" value="delivery" <%=pickup?"":"checked"%>>Giao tận nơi</label>
                    <label class="check"><input type="radio" name="receiveMethod" value="pickup" <%=pickup?"checked":""%>>Nhận tại cửa hàng</label>
                </div>
                <label class="field" id="address">Địa chỉ giao *
                    <input name="shippingAddress" maxlength="255" autocomplete="street-address" value="<%=value.apply("shippingAddress",customer.getAddress())%>">
                </label>
                <div class="grid2">
                    <label class="field">Ngày nhận *
                        <input name="receiveDate" type="date" required min="<%=java.time.LocalDate.now(java.time.ZoneId.of("Asia/Ho_Chi_Minh"))%>" value="<%=value.apply("receiveDate","")%>">
                    </label>
                    <label class="field">Khung giờ *
                        <select name="receiveSlot" required>
                            <option value="">Chọn khung giờ</option>
                            <% for (int hour = 8; hour <= 18; hour += 2) { %>
                            <option value="<%=hour%>" <%=String.valueOf(hour).equals(request.getParameter("receiveSlot"))?"selected":""%>><%=String.format("%02d:00 – %02d:00",hour,hour+2)%></option>
                            <% } %>
                        </select>
                    </label>
                </div>
                <label class="field">Ghi chú giao bánh
                    <input name="note" maxlength="255" placeholder="Ví dụ: Gọi trước khi giao" value="<%=value.apply("note","")%>">
                </label>
                <h3>Phương thức thanh toán</h3>
                <div class="payment-choices">
                    <label class="check"><input type="radio" name="paymentMethod" value="BANK_TRANSFER" <%=bank?"checked":""%>>Chuyển khoản VietQR</label>
                    <label class="check"><input type="radio" name="paymentMethod" value="COD" <%="COD".equals(method)?"checked":""%>>Thanh toán khi nhận bánh</label>
                    <% if (com.sweetpay.util.VnpayConfig.configured()) { %>
                    <label class="check"><input type="radio" name="paymentMethod" value="VNPAY" <%="VNPAY".equals(method)?"checked":""%>>VNPAY Sandbox (thử nghiệm)</label>
                    <% } %>
                </div>
                <p class="muted" id="qrHint">Sau khi đặt hàng, quét mã VietQR có sẵn số tiền và mã đơn.</p>
                <div class="actions">
                    <button class="button" id="placeOrder">Tiếp tục thanh toán</button>
                    <a class="button alt" href="<%=base%>/cart">Về giỏ hàng</a>
                </div>
            </div>
        </section>
        <aside class="stack">
            <section class="panel">
                <h2>Tóm tắt đơn hàng</h2>
                <div class="summary">
                    <div><span>Tạm tính</span><strong><%=money.format(subtotal)%> ₫</strong></div>
                    <div><span>Phí giao hàng</span><span>0 ₫</span></div>
                    <div><span>Giảm giá</span><strong><%=money.format(discountAmount)%> ₫</strong></div>
                    <div class="total"><strong>Tổng thanh toán</strong><strong><%=money.format(grandTotal)%> ₫</strong></div>
                </div>
                <details>
                    <summary>Chi tiết giỏ hàng (<%=cartCount%>)</summary>
                    <% for (CartItem item : cart.values()) { %>
                    <p><%=item.getQuantity()%> × <%=HtmlUtil.escape(item.getProduct().getProductName())%></p>
                    <% } %>
                </details>
            </section>
            <section class="panel">
                <h2>Mã giảm giá</h2>
                <div class="stack">
                    <label class="field">Mã ưu đãi<input name="voucherCode" placeholder="Nhập mã giảm giá" value="<%=HtmlUtil.escape(voucherCode)%>"></label>
                    <button class="button" formaction="<%=base%>/checkout" formnovalidate>Áp dụng mã</button>
                    <% if (voucherSuccess != null) { %>
                    <div class="actions"><span class="tag green"><%=HtmlUtil.escape(voucherCode)%></span>
                        <button class="button alt slim" formaction="<%=base%>/checkout" formnovalidate name="removeVoucher" value="1">Bỏ mã</button>
                    </div>
                    <% } else if (voucherError != null) { %>
                    <p role="alert"><%=HtmlUtil.escape(voucherError)%></p>
                    <% } %>
                </div>
            </section>
        </aside>
    </form>
    <script>
        const checkout = document.getElementById('checkoutForm');
        function updateChoices() {
            const pickup = checkout.elements.receiveMethod.value === 'pickup';
            document.getElementById('address').hidden = pickup;
            checkout.elements.shippingAddress.required = !pickup;
            const method = checkout.elements.paymentMethod.value;
            document.getElementById('qrHint').hidden = method !== 'BANK_TRANSFER';
            document.getElementById('placeOrder').textContent = method === 'COD' ? 'Đặt hàng' : 'Tiếp tục thanh toán';
        }
        checkout.addEventListener('change', updateChoices);
        window.addEventListener('pageshow', updateChoices);
        updateChoices();
    </script>
    <% } %>
</main>

<%@include file="store-foot.jspf"%>
</body>
</html>
