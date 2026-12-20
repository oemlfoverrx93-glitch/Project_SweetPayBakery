<%@page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@page import="com.sweetpay.util.AuthSessionUtil"%>
<%
    response.sendRedirect(request.getContextPath() + AuthSessionUtil.home(session));
%>
