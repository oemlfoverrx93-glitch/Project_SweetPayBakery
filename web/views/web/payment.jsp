<%@page import="com.sweetpay.model.StoreBankAccount"%>
<%@page import="java.net.URLEncoder"%>
<%@page import="com.sweetpay.util.CsrfUtil"%>
<%@page import="com.sweetpay.util.HtmlUtil"%>
<%@page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Thanh toán chuyển khoản - SweetPay Bakery</title>
    <link rel="stylesheet" href="<%=request.getContextPath()%>/assets/buoi4/bakery.css">
    <link rel="stylesheet" href="<%=request.getContextPath()%>/assets/css/checkout.css">
    <link rel="stylesheet" href="<%=request.getContextPath()%>/assets/css/store.css">
</head>
<body>
<%
    String qrText = (String) request.getAttribute("qrText");
    String amount = (String) request.getAttribute("amount");
    String orderCode = (String) request.getAttribute("orderCode");
    Integer orderId = (Integer) request.getAttribute("orderId");
    StoreBankAccount account = (StoreBankAccount) request.getAttribute("account");
    String csrfToken = CsrfUtil.getToken(session);

    if (qrText == null) {
        response.sendRedirect(request.getContextPath() + "/home");
        return;
    }

    String bankName = account.getBankName();
    String accountNumber = account.getAccountNumber();
    String accountHolder = account.getAccountHolder();
    String base = request.getContextPath();
    int cartCount = 0;
    String encodedQR = URLEncoder.encode(qrText, "UTF-8");
    String formattedAmount = java.text.NumberFormat.getIntegerInstance(java.util.Locale.forLanguageTag("vi-VN")).format(new java.math.BigDecimal(amount));
%>
<%@include file="checkout-header.jspf"%>
<main class="wrap main">
    <div class="page-head">
        <h1>Thanh toán bằng VietQR</h1>
        <p class="muted">Đơn hàng <strong><%=HtmlUtil.escape(orderCode)%></strong> · Chờ thanh toán</p>
    </div>
    <div class="split equal transfer">
        <section class="panel qr">
            <h2>Quét mã bằng ứng dụng ngân hàng</h2>
            <img src="<%=base%>/generateQR?text=<%=encodedQR%>" alt="VietQR cho đơn <%=HtmlUtil.escape(orderCode)%>" width="300" height="300">
            <strong><%=formattedAmount%> ₫</strong>
        </section>
        <section class="panel stack">
            <h2>Thông tin chuyển khoản</h2>
            <div class="summary">
                <div>Ngân hàng<strong><%=HtmlUtil.escape(bankName)%></strong></div>
                <div>Chủ tài khoản<strong><%=HtmlUtil.escape(accountHolder)%></strong></div>
                <div>Số tài khoản<strong id="stk"><%=HtmlUtil.escape(accountNumber)%></strong></div>
                <button type="button" class="button alt slim" onclick="copyText('stk',this)">Sao chép số tài khoản</button>
                <div>Nội dung<strong id="content"><%=HtmlUtil.escape(orderCode)%></strong></div>
                <button type="button" class="button alt slim" onclick="copyText('content',this)">Sao chép nội dung</button>
                <div class="total">Tổng thanh toán<strong><%=formattedAmount%> ₫</strong></div>
            </div>
            <p class="muted">Kiểm tra người nhận trước khi chuyển. Cửa hàng sẽ xác nhận sau khi đối chiếu giao dịch.</p>
            <form class="stack" action="<%=base%>/payment" method="post">
                <input type="hidden" name="csrfToken" value="<%=csrfToken%>">
                <input type="hidden" name="orderId" value="<%=orderId%>">
                <button class="button">Thông báo đã chuyển khoản</button>
                <a class="button alt" href="<%=base%>/order-detail?id=<%=orderId%>">Xem đơn hàng</a>
            </form>
        </section>
    </div>
</main>
<script>
function copyText(elementId, btn) {
    var text = document.getElementById(elementId).innerText;
    if (navigator.clipboard && window.isSecureContext) {
        navigator.clipboard.writeText(text).then(function() {
            btn.innerText = 'Đã sao chép';
            setTimeout(function() { btn.innerText = 'Sao chép'; }, 1500);
        });
    } else {
        var el = document.createElement('textarea');
        el.value = text;
        el.style.position = 'absolute';
        el.style.left = '-9999px';
        document.body.appendChild(el);
        el.select();
        document.execCommand('copy');
        document.body.removeChild(el);
        btn.innerText = 'Đã sao chép';
        setTimeout(function() { btn.innerText = 'Sao chép'; }, 1500);
    }
}
</script>
<%@include file="store-foot.jspf"%>
</body>
</html>
