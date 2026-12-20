<%@page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<% String pageTitle = "Tài khoản của tôi"; %>
<%@include file="store-head.jspf"%>
<% User member = (User) session.getAttribute("user"); %>
<div class="page-head"><h1>Tài khoản của tôi</h1></div>
<div class="split with-filter">
    <nav class="panel stack"><strong>Thông tin cá nhân</strong><a href="<%=base%>/order-history">Lịch sử đơn hàng</a><a href="<%=base%>/logout">Đăng xuất</a></nav>
    <form class="panel stack" method="post" action="<%=base%>/profile">
        <input type="hidden" name="csrfToken" value="<%=csrfToken%>">
        <h2>Thông tin cá nhân</h2>
        <% if(request.getAttribute("error")!=null){ %><p class="note"><%=HtmlUtil.escape(request.getAttribute("error"))%></p>
        <% } else if("1".equals(request.getParameter("saved"))){ %><p class="note good">Đã lưu thông tin.</p><% } %>
        <div class="grid2">
            <label class="field">Họ và tên<input name="name" maxlength="100" required value="<%=HtmlUtil.escape(member.getFullName())%>"></label>
            <label class="field">Email<input readonly value="<%=HtmlUtil.escape(member.getEmail())%>"></label>
            <label class="field">Số điện thoại<input name="phone" type="tel" pattern="[0-9]{10,11}" value="<%=HtmlUtil.escape(member.getPhone())%>"></label>
            <label class="field full">Địa chỉ nhận bánh<input name="address" maxlength="255" value="<%=HtmlUtil.escape(member.getAddress())%>"></label>
        </div>
        <button class="button">Lưu thay đổi</button>
    </form>
</div>
</main>
<%@include file="store-foot.jspf"%>
</body>
</html>
