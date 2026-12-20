<%@page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<% String pageTitle = "Đăng nhập"; %>
<%@include file="store-head.jspf"%>
<%
    boolean staff = "1".equals(request.getParameter("staff"));
    String error = request.getParameter("error");
%>
<div class="split equal auth <%=staff?"staff-auth":""%>">
    <% if(staff){ %><aside class="sidebar"><span class="brand">SweetBakery</span><p class="muted">Khu vực nhân viên</p></aside>
    <% } else { %><img class="auth-photo" src="<%=base%>/assets/buoi4/tiramisu.webp" alt="Tiramisu cacao"><% } %>
    <section class="panel stack">
        <h1><%=staff?"Đăng nhập nội bộ":"Đăng nhập"%></h1>
        <% if(error!=null){ %><p role="alert" class="note"><%="missing".equals(error)?"Vui lòng nhập email và mật khẩu.":"Email hoặc mật khẩu chưa đúng."%></p><% } %>
        <% if("success".equals(request.getParameter("register"))){ %><p class="note good">Đăng ký thành công. Hãy đăng nhập bằng tài khoản vừa tạo.</p><% } %>
        <form class="stack" method="post" action="<%=base%>/login">
            <input type="hidden" name="redirect" value="<%=HtmlUtil.escape(request.getAttribute("redirect"))%>">
            <label class="field">Email *<input type="email" name="email" autocomplete="username" required></label>
            <label class="field">Mật khẩu *<input type="password" name="password" autocomplete="current-password" required></label>
            <div class="actions"><button class="button">Đăng nhập</button></div>
        </form>
        <% if(!staff){ %><a href="<%=base%>/register">Chưa có tài khoản? Đăng ký</a><% } else { %><a href="<%=base%>/login">Đăng nhập khách hàng</a><% } %>
    </section>
</div>
</main>
<%@include file="store-foot.jspf"%>
</body>
</html>
