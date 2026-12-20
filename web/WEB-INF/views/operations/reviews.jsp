<%@page pageEncoding="UTF-8"%>
<%@ include file="_header.jspf" %>
<% List<Map<String,Object>> reviews=(List<Map<String,Object>>)request.getAttribute("reviews"); %>
<% if(reviews.isEmpty()){ %><section class="ops-card">Chưa có đánh giá.</section><% } %>
<% for(Map<String,Object> review:reviews){ %>
<section class="ops-card">
    <h2><%=OpsView.text(review,"product_name")%> · <%=review.get("rating")%>/5 ★</h2>
    <small><%=OpsView.text(review,"order_code")%> · <%=OpsView.text(review,"created_at")%></small>
    <p><%=OpsView.text(review,"comment")%></p>
    <form method="post" class="ops-filter" action="<%=opsContext%>/admin/reviews">
        <input type="hidden" name="csrfToken" value="<%=CsrfUtil.getToken(session)%>">
        <input type="hidden" name="id" value="<%=review.get("review_id")%>">
        <label>Phản hồi<textarea name="reply" maxlength="1000"><%=OpsView.text(review,"reply")%></textarea></label>
        <label>Hiển thị<select name="visibility">
            <% for(String[] option:new String[][]{{"pending","Chờ duyệt"},{"visible","Công khai"},{"hidden","Ẩn"}}){ %>
            <option value="<%=option[0]%>" <%=option[0].equals(review.get("visibility"))?"selected":""%>><%=option[1]%></option>
            <% } %>
        </select></label>
        <button>Lưu thay đổi</button>
    </form>
</section>
<% } %>
<%@ include file="_footer.jspf" %>
