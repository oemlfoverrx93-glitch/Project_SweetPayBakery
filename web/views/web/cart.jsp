<%@page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<% String pageTitle = "Giỏ hàng"; %>
<%@include file="store-head.jspf"%>
<div class="page-head"><h1>Giỏ hàng</h1><p class="muted"><%=cartCount%> sản phẩm</p></div>
<% if(request.getParameter("status")!=null || request.getParameter("error")!=null){ %>
<p class="note">Vui lòng kiểm tra lại số lượng và tình trạng sản phẩm trong giỏ hàng.</p>
<% } %>
<% if(cart.isEmpty()){ %>
<section class="panel empty"><h2>Giỏ hàng đang trống</h2><a class="button" href="<%=base%>/products">Chọn bánh</a></section>
<% } else { %>
<div class="split">
    <section class="panel"><h2>Sản phẩm</h2>
    <% BigDecimal total = BigDecimal.ZERO;
       for(CartItem item:cart.values()){
           Product p=item.getProduct();
           BigDecimal line=StoreView.price(p).multiply(BigDecimal.valueOf(item.getQuantity()));
           total=total.add(line);
    %>
        <div class="cart-line">
            <img src="<%=base%>/<%=HtmlUtil.escape(StoreView.image(p))%>" alt="">
            <div><h3><a href="<%=base%>/product-detail?id=<%=p.getProductId()%>"><%=HtmlUtil.escape(p.getProductName())%></a></h3>
                <small><%=HtmlUtil.escape(p.getSize())%> <%=HtmlUtil.escape(p.getFlavor())%></small></div>
            <form class="qty" action="<%=base%>/update-cart-quantity" method="post">
                <input type="hidden" name="csrfToken" value="<%=csrfToken%>">
                <input type="hidden" name="id" value="<%=p.getProductId()%>">
                <button class="button alt slim" name="action" value="decrease" aria-label="Giảm số lượng">−</button>
                <input type="number" min="1" name="quantity" aria-label="Số lượng" value="<%=item.getQuantity()%>" onchange="this.form.submit()">
                <button class="button alt slim" name="action" value="increase" aria-label="Tăng số lượng">+</button>
            </form>
            <form method="post" action="<%=base%>/remove-from-cart" onsubmit="return confirm('Xóa bánh này khỏi giỏ hàng?')">
                <input type="hidden" name="csrfToken" value="<%=csrfToken%>">
                <input type="hidden" name="id" value="<%=p.getProductId()%>">
                <strong class="price"><%=money.format(line)%> ₫</strong><br><button class="link-btn">Xóa</button>
            </form>
        </div>
    <% } %>
    </section>
    <aside class="panel"><h2>Tóm tắt đơn hàng</h2>
        <div class="summary">
            <div>Tạm tính<strong><%=money.format(total)%> ₫</strong></div>
            <div>Phí giao hàng<span>Tính khi đặt hàng</span></div>
            <a class="button" href="<%=base%><%=session.getAttribute("userId")==null?"/login?redirect=/checkout":"/checkout"%>">Tiến hành đặt hàng</a>
        </div>
    </aside>
</div>
<p class="section-title"><a href="<%=base%>/products">Tiếp tục chọn bánh</a></p>
<% } %>
</main>
<%@include file="store-foot.jspf"%>
</body>
</html>
