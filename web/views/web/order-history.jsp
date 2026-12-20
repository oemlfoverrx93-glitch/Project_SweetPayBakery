<%@page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<% String pageTitle = "Lịch sử đơn hàng"; %>
<%@include file="store-head.jspf"%>
<%!
    private String viStatus(String status) {
        if (status == null) return "-";
        if ("pending".equals(status)) return "Chờ xác nhận";
        if ("confirmed".equals(status)) return "Đã xác nhận";
        if ("preparing".equals(status)) return "Đang chuẩn bị";
        if ("ready_for_delivery".equals(status)) return "Sẵn sàng giao";
        if ("delivery_failed".equals(status)) return "Giao chưa thành công";
        if ("VNPAY".equals(status)) return "VNPAY Sandbox";
        if ("shipping".equals(status)) return "Đang giao";
        if ("ready_for_pickup".equals(status)) return "Chờ nhận tại tiệm";
        if ("completed".equals(status)) return "Hoàn tất";
        if ("cancelled".equals(status)) return "Đã hủy";
        if ("unpaid".equals(status)) return "Chưa thanh toán";
        if ("paid".equals(status)) return "Đã thanh toán";
        if ("failed".equals(status)) return "Thất bại";
        if ("refunded".equals(status)) return "Đã hoàn tiền";
        return status;
    }
%>

    <div class="sweet-page-heading">
        <div>
            <span class="sweet-eyebrow">Đơn hàng</span>
            <h1 class="sweet-page-title">Lịch sử đơn hàng</h1>
            <p class="sweet-page-subtitle">Theo dõi lại các đơn bánh đã đặt và trạng thái xử lý hiện tại.</p>
        </div>
        <a href="<%=request.getContextPath()%>/home" class="btn btn-outline-dark">Về trang chủ</a>
    </div>

    <% if ("forbidden".equals(request.getParameter("error"))) { %>
    <div class="alert alert-warning">Bạn không có quyền xem đơn hàng đó.</div>
    <% } %>

    <%
        List<Order> orders = (List<Order>) request.getAttribute("orders");
    %>

    <% if (orders == null || orders.isEmpty()) { %>
    <div class="home-empty">
        <p class="h5 mb-2">Bạn chưa có đơn hàng nào</p>
        <a href="<%=request.getContextPath()%>/products" class="btn sweet-btn-primary mt-2">Khám phá thực đơn</a>
    </div>
    <% } else { %>
    <div class="actions filters">
        <% for(String[] tab:new String[][]{{"","Tất cả"},{"pending","Chờ xác nhận"},{"preparing","Đang chuẩn bị"},{"shipping","Đang giao"},{"completed","Đã giao"},{"cancelled","Đã hủy"}}){ %>
        <button type="button" class="button slim alt" data-filter="<%=tab[0]%>"><%=tab[1]%></button>
        <% } %>
    </div>
    <script>
    document.addEventListener('DOMContentLoaded', () => {
        const filters = document.querySelectorAll('[data-filter]');
        filters.forEach(button => button.onclick = () => {
            filters.forEach(item => item.classList.toggle('alt', item !== button));
            const rows = document.querySelectorAll('[data-state]');
            rows.forEach(row => row.hidden = !!button.dataset.filter && row.dataset.state !== button.dataset.filter);
            document.getElementById('emptyTab').hidden = [...rows].some(row => !row.hidden);
        });
        filters[0].click();
    });
    </script>
    <div class="card">
        <div class="card-body p-0">
            <div class="table-responsive">
                <table class="table table-hover align-middle">
                    <thead>
                    <tr>
                        <th>Mã đơn</th>
                        <th>Ngày đặt</th>
                        <th>Tổng tiền</th>
                        <th>Trạng thái đơn</th>
                        <th>Thanh toán</th>
                        <th></th>
                    </tr>
                    </thead>
                    <tbody>
                    <% for (Order order : orders) { %>
                    <tr data-state="<%=HtmlUtil.escape(order.getOrderStatus())%>">
                        <td><strong><%=HtmlUtil.escape(order.getOrderCode())%></strong></td>
                        <td><%=order.getOrderDate()%></td>
                        <td><%=String.format("%,.0f", order.getTotalAmount())%> VNĐ</td>
                        <td><span class="badge bg-secondary"><%=viStatus(order.getOrderStatus())%></span></td>
                        <td><span class="badge bg-dark"><%=viStatus(order.getPaymentStatus())%></span></td>
                        <td class="text-end">
                            <a class="btn btn-sm btn-primary"
                               href="<%=request.getContextPath()%>/order-detail?id=<%=order.getOrderId()%>">
                                Chi tiết
                            </a>
                            <% if("completed".equals(order.getOrderStatus())){ %>
                            <a class="button slim" href="<%=base%>/review?id=<%=order.getOrderId()%>">Đánh giá</a>
                            <% } %>
                        </td>
                    </tr>
                    <% } %>
                    <tr hidden id="emptyTab"><td colspan="6">Chưa có đơn hàng ở trạng thái này.</td></tr></tbody>
                </table>
            </div>
        </div>
    </div>
    <% } %>

</main>
<%@include file="store-foot.jspf"%>
</body>
</html>
