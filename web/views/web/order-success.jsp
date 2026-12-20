<%@page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<% String pageTitle = "Kết quả thanh toán"; %>
<%@include file="store-head.jspf"%>

    <%
        Order order = (Order) request.getAttribute("order");
    %>

    <% if (order == null) { %>
    <div class="alert alert-warning">
        Không tìm thấy đơn hàng. <a href="<%=request.getContextPath()%>/order-history">Về lịch sử đơn</a>
    </div>
    <% } else { %>


    <div class="card border-0">
        <div class="card-body p-4 p-md-5 text-center">
            <span class="sweet-eyebrow justify-content-center">Hoàn tất</span>
            <h1 class="sweet-page-title mb-3">Đặt hàng thành công</h1>
            <p class="mb-1 text-muted">Mã đơn hàng của bạn</p>
            <div class="fs-3 fw-bold mb-3"><%=HtmlUtil.escape(order.getOrderCode())%></div>
            <p class="text-muted mb-4">
                Chúng tôi đã ghi nhận đơn hàng và sẽ xử lý sớm nhất. Bạn có thể theo dõi trạng thái trong lịch sử đơn hàng.
            </p>

            <div class="d-flex flex-column flex-md-row justify-content-center gap-2">
                <a href="<%=request.getContextPath()%>/order-detail?id=<%=order.getOrderId()%>" class="btn sweet-btn-primary">
                    Xem chi tiết đơn
                </a>
                <a href="<%=request.getContextPath()%>/order-history" class="btn btn-outline-secondary">
                    Lịch sử đơn hàng
                </a>
                <a href="<%=request.getContextPath()%>/products" class="btn btn-outline-dark">
                    Tiếp tục mua sắm
                </a>
            </div>
        </div>
    </div>
    <% } %>

</main>
<%@include file="store-foot.jspf"%>
</body>
</html>
