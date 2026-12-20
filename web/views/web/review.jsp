<%@page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<% String pageTitle="Đánh giá sản phẩm"; %>
<%@include file="store-head.jspf"%>
<div class="stack review">
    <h1>Đánh giá sản phẩm</h1>
    <% for(Map<String,Object> item:(List<Map<String,Object>>)request.getAttribute("items")) { %>
    <section class="panel">
        <h2><%=OpsView.text(item,"product_name")%></h2>
        <% if(item.get("rating")==null){ %>
        <form class="stack" method="post" action="<%=base%>/review">
            <input type="hidden" name="csrfToken" value="<%=csrfToken%>">
            <input type="hidden" name="id" value="<%=request.getAttribute("orderId")%>">
            <input type="hidden" name="productId" value="<%=item.get("product_id")%>">
            <div class="stars" role="radiogroup" aria-label="Số sao">
                <% for(int i=1;i<=5;i++){ %>
                <label><input type="radio" name="rating" value="<%=i%>" aria-label="<%=i%> sao" required>★</label>
                <% } %>
            </div>
            <label class="field">Nhận xét<textarea name="comment" maxlength="1000" required placeholder="Bạn thấy hương vị và cách đóng gói thế nào?"></textarea></label>
            <div><button class="button">Gửi đánh giá</button></div>
        </form>
        <% } else { %>
        <p><strong><%=item.get("rating")%> / 5 ★</strong> · <%="pending".equals(item.get("visibility"))?"Chờ duyệt":"Đã gửi"%></p>
        <p><%=OpsView.text(item,"comment")%></p>
        <% if(!Sql.string(item,"reply").isBlank()){ %><p class="note good">Phản hồi của tiệm: <%=OpsView.text(item,"reply")%></p><% } %>
        <% } %>
    </section>
    <% } %>
    <a href="<%=base%>/order-history">Về lịch sử đơn hàng</a>
</div>
</main>
<%@include file="store-foot.jspf"%>
</body></html>
