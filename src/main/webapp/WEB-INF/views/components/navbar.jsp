<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>

<header class="navbar">
    <div class="container nav-content">
        <a class="brand" href="${pageContext.request.contextPath}/">Local Services</a>
        <nav aria-label="Main navigation">
            <c:choose>
                <c:when test="${(not empty sessionScope.user)}">
                    <a href="${pageContext.request.contextPath}/account">My Account</a>
                    <form method="post" action="${pageContext.request.contextPath}/logout">
                        <input type="hidden" name="csrfToken"
                               value="${fn:escapeXml(sessionScope.csrfToken)}">
                        <button type="submit" class="btn btn-outline">Log Out</button>
                    </form>
                </c:when>
                <c:otherwise>
                    <c:if test="${not ((param.navHideLogin eq 'true'))}">
                        <a href="${pageContext.request.contextPath}/login">Log In</a>
                    </c:if>
                    <c:if test="${not ((param.navHideSignup eq 'true'))}">
                        <a href="${pageContext.request.contextPath}/register"
                           class="btn btn-outline">Sign Up</a>
                    </c:if>
                </c:otherwise>
            </c:choose>
        </nav>
    </div>
</header>
