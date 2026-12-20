<%@page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<% String pageTitle = "Trang chủ"; %>
<%@include file="store-head.jspf"%>
<%
    List<Category> categories = (List<Category>) request.getAttribute("navCategories");
    Map<Integer,String> categoryNames = new LinkedHashMap<>();
    for (Category category : categories) {
        if (!"demo-bao-cao".equals(category.getSlug())) categoryNames.put(category.getCategoryId(),category.getCategoryName());
    }
    List<Product> items = new ArrayList<>((List<Product>)request.getAttribute("products"));
    items.removeIf(item -> "DEMO-TOP-CUSTOMER".equals(item.getSku()));
    boolean onHome = true;
    items.removeIf(item -> item.getQuantityInStock()==null || item.getQuantityInStock()<1);
    items = items.subList(0,Math.min(items.size(),4));
%>
<section class="hero">
    <div class="hero-copy">
        <span class="eyebrow">Bánh sinh nhật làm theo yêu cầu</span>
        <h1>Bánh kem dâu tươi</h1>
        <p class="muted">Chọn bánh, ghi lời chúc và hẹn giờ nhận bánh.</p>
        <a class="button" href="<%=base%>/products">Xem menu bánh</a>
    </div>
    <img src="<%=base%>/assets/buoi4/dau.webp" alt="Bánh kem phủ dâu tươi">
</section>
<div class="row">
    <a class="button alt" href="<%=base%>/products">Tất cả bánh</a>
    <% for (Map.Entry<Integer,String> c : categoryNames.entrySet()) { %>
    <a class="button alt" href="<%=base%>/products?categoryId=<%=c.getKey()%>"><%=HtmlUtil.escape(c.getValue())%></a>
    <% } %>
</div>
<h2 class="section-title">Bánh nổi bật</h2>
<div class="products"><%@include file="cards.jspf"%></div>
<details class="newsletter">
    <summary>Đăng ký nhận tin từ tiệm</summary>
    <form class="actions" action="<%=base%>/home"><input name="newsletterEmail" type="email" required placeholder="Email của bạn"><button class="button">Đăng ký</button></form>
</details>
<% if(request.getAttribute("newsletterMessage")!=null){ %><p class="note"><%=HtmlUtil.escape(request.getAttribute("newsletterMessage"))%></p><% } %>
</main>
<%@include file="store-foot.jspf"%>
</body>
</html>
