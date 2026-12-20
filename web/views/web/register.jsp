<%@page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<% String pageTitle = "Đăng ký tài khoản"; %>
<%@include file="store-head.jspf"%>
<div class="split equal auth">
    <img class="auth-photo" src="<%=base%>/assets/buoi4/dau.webp" alt="Bánh kem dâu tươi">
    <section class="panel stack">
        <h1>Đăng ký tài khoản</h1>
        <% if(request.getAttribute("error")!=null){ %><p role="alert" class="note"><%=HtmlUtil.escape(request.getAttribute("error"))%></p><% } %>
        <form class="grid2" method="post" action="<%=base%>/register">
            <label class="field full">Họ và tên *<input name="fullName" autocomplete="name" maxlength="100" required value="<%=HtmlUtil.escape(request.getParameter("fullName"))%>"></label>
            <label class="field">Email *<input type="email" name="email" autocomplete="email" maxlength="100" required value="<%=HtmlUtil.escape(request.getParameter("email"))%>"></label>
            <label class="field">Số điện thoại<input type="tel" name="phone" autocomplete="tel" pattern="[0-9]{10,11}" value="<%=HtmlUtil.escape(request.getParameter("phone"))%>"></label>
            <label class="field">Mật khẩu *<input type="password" name="password" autocomplete="new-password" required minlength="6" placeholder="Ít nhất 6 ký tự"></label>
            <label class="field">Xác nhận mật khẩu *<input type="password" name="confirmPassword" autocomplete="new-password" required minlength="6"></label>
            <div class="actions full"><button class="button">Đăng ký</button></div>
        </form>
        <a href="<%=base%>/login">Đã có tài khoản? Đăng nhập</a>
    </section>
</div>
</main>
<%@include file="store-foot.jspf"%>
</body>
</html>
