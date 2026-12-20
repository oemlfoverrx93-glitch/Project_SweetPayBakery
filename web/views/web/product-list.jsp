<%@page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<% String pageTitle = "Menu bánh"; %>
<%@include file="store-head.jspf"%>
<%
    List<Category> categories = (List<Category>) request.getAttribute("navCategories");
    Map<Integer,String> categoryNames = new LinkedHashMap<>();
    for (Category category : categories) {
        if (!"demo-bao-cao".equals(category.getSlug())) categoryNames.put(category.getCategoryId(),category.getCategoryName());
    }
    List<Product> items = new ArrayList<>((List<Product>)request.getAttribute("products"));
    items.removeIf(item -> "DEMO-TOP-CUSTOMER".equals(item.getSku()));
    boolean onHome = false;
    String sort = (String)request.getAttribute("selectedSort");
    String keyword = (String)request.getAttribute("keyword");
    String category = request.getParameter("categoryId");
    String range = request.getParameter("range");
    String size = request.getParameter("size");
    String flavor = request.getParameter("flavor");
    Set<String> sizes = new TreeSet<>(), flavors = new TreeSet<>();
    for(Product p : (List<Product>)request.getAttribute("navProducts")) {
        if ("DEMO-TOP-CUSTOMER".equals(p.getSku())) continue;
        if(p.getSize()!=null && !p.getSize().isBlank()) sizes.add(p.getSize());
        if(p.getFlavor()!=null && !p.getFlavor().isBlank()) flavors.add(p.getFlavor());
    }
    items.removeIf(p -> {
        long price = StoreView.price(p).longValue();
        return category!=null && category.matches("[0-9]+") && !category.equals(String.valueOf(p.getCategoryId()))
            || size!=null && !size.isEmpty() && !size.equals(p.getSize())
            || flavor!=null && !flavor.isEmpty() && !flavor.equals(p.getFlavor())
            || "low".equals(range) && price>=100000
            || "mid".equals(range) && (price<100000 || price>=300000)
            || "high".equals(range) && price<300000;
    });
%>
<div class="page-head"><h1>Menu bánh</h1><p class="muted"><%=items.size()%> mẫu bánh</p></div>
<div class="split with-filter">
    <form class="panel stack" action="<%=base%>/products">
        <h2>Bộ lọc</h2>
        <label class="field">Từ khóa<input name="q" value="<%=HtmlUtil.escape(keyword)%>"></label>
        <label class="field">Danh mục<select name="categoryId"><option value="">Tất cả</option>
            <% for (Map.Entry<Integer,String> c : categoryNames.entrySet()) { %>
            <option value="<%=c.getKey()%>" <%=c.getKey().toString().equals(category)?"selected":""%>><%=HtmlUtil.escape(c.getValue())%></option>
            <% } %>
        </select></label>
        <label class="field">Mức giá<select name="range"><option value="">Tất cả</option>
            <option value="low" <%="low".equals(range)?"selected":""%>>Dưới 100.000 ₫</option>
            <option value="mid" <%="mid".equals(range)?"selected":""%>>100.000 – dưới 300.000 ₫</option>
            <option value="high" <%="high".equals(range)?"selected":""%>>Từ 300.000 ₫</option>
        </select></label>
        <% for (String key : List.of("size","flavor")) { %>
        <label class="field"><%="size".equals(key)?"Kích cỡ":"Hương vị"%>
            <select name="<%=key%>"><option value="">Tất cả</option>
            <% for (String v : ("size".equals(key)?sizes:flavors)) { %>
                <option <%=v.equals(request.getParameter(key))?"selected":""%>><%=HtmlUtil.escape(v)%></option>
            <% } %>
            </select>
        </label>
        <% } %>
        <label class="field">Sắp xếp<select name="sort">
            <% for(String[] choice : new String[][]{{"default","Mới nhất"},{"price-asc","Giá tăng dần"},{"price-desc","Giá giảm dần"},{"sale","Đang ưu đãi"},{"name-asc","Tên A–Z"}}){ %>
            <option value="<%=choice[0]%>" <%=choice[0].equals(sort)?"selected":""%>><%=choice[1]%></option>
            <% } %>
        </select></label>
        <div class="actions"><button class="button">Áp dụng</button><a href="<%=base%>/products">Bỏ lọc</a></div>
    </form>
    <section>
        <% if(items.isEmpty()){ %>
        <div class="panel empty"><h2>Không tìm thấy bánh phù hợp</h2><p>Thử từ khóa khác hoặc bỏ bớt bộ lọc.</p><a class="button" href="<%=base%>/products">Xem tất cả bánh</a></div>
        <% } else { %>
        <div class="products three"><%@include file="cards.jspf"%></div>
        <% } %>
    </section>
</div>
</main>
<%@include file="store-foot.jspf"%>
</body>
</html>
