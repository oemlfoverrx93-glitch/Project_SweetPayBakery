<%@page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<% String pageTitle = "Chi tiết bánh"; %>
<%@include file="store-head.jspf"%>
<%
    Product p = (Product)request.getAttribute("product");
    int stock = p.getQuantityInStock()==null ? 0 : p.getQuantityInStock();
    String status = request.getParameter("status");
%>
<p class="breadcrumb"><a href="<%=base%>/products">Menu bánh</a> › <%=HtmlUtil.escape(p.getProductName())%></p>
<div class="split equal">
    <img class="detail-image" src="<%=base%>/<%=HtmlUtil.escape(StoreView.image(p))%>" alt="<%=HtmlUtil.escape(p.getProductName())%>">
    <section class="panel stack">
        <h1><%=HtmlUtil.escape(p.getProductName())%></h1>
        <div class="row"><strong class="price major-price"><%=money.format(StoreView.price(p))%> ₫</strong>
            <% if(p.getSalePrice()!=null){ %><del class="muted"><%=money.format(p.getPrice())%> ₫</del><% } %>
        </div>
        <div class="grid2">
            <div><h3>Kích cỡ</h3><%=HtmlUtil.escapeOr(p.getSize(),"Tiêu chuẩn")%></div>
            <div><h3>Hương vị</h3><%=HtmlUtil.escapeOr(p.getFlavor(),"Nguyên bản")%></div>
        </div>
        <% if("success".equals(status)){ %><p class="note good" role="status">Đã thêm bánh vào giỏ. <a href="<%=base%>/cart">Xem giỏ hàng</a></p>
        <% } else if("stock-limit".equals(status)||"out-of-stock".equals(status)){ %><p class="note">Số lượng đã chọn vượt quá tồn kho.</p><% } %>
        <form class="stack" action="<%=base%>/add-to-cart" method="post">
            <input type="hidden" name="csrfToken" value="<%=csrfToken%>">
            <input type="hidden" name="id" value="<%=p.getProductId()%>">
            <% if(stock>0){ %>
            <label class="field">Số lượng<input type="number" name="quantity" min="1" max="<%=stock%>" value="1" required></label>
            <p class="note">Còn <%=stock%> bánh. Bạn có thể ghi lời chúc ở bước đặt hàng.</p>
            <div class="actions"><button class="button">Thêm vào giỏ</button><button class="button alt" name="buyNow" value="1">Mua ngay</button></div>
            <% } else { %><p class="note">Tạm hết hàng. <a href="<%=base%>/products">Chọn bánh khác</a></p><% } %>
        </form>
    </section>
</div>
<section class="panel section-title">
    <h2>Mô tả</h2><p><%=HtmlUtil.escape(p.getDescription())%></p>
    <p class="muted">Ưu tiên dùng trong ngày. Báo trước cho tiệm nếu bạn dị ứng sữa, trứng hoặc gluten.</p>
</section>
<section class="panel">
    <% List<Map<String,Object>> reviews = (List<Map<String,Object>>)request.getAttribute("reviews"); %>
    <h2>Đánh giá (<%=reviews.size()%>)</h2>
    <% if(reviews.isEmpty()){ %><p class="muted">Chưa có đánh giá cho bánh này.</p><% } %>
    <% for(Map<String,Object> review:reviews){ %>
    <article class="section-title">
        <strong><%=review.get("rating")%> / 5 ★</strong>
        <p><%=OpsView.text(review,"comment")%></p>
        <% if(!Sql.string(review,"reply").isBlank()){ %><p class="note good">SweetBakery: <%=OpsView.text(review,"reply")%></p><% } %>
    </article>
    <% } %>
</section>
</main>
<%@include file="store-foot.jspf"%>
</body>
</html>
