<%@ page contentType="text/html; charset=UTF-8"
         pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport"
          content="width=device-width, initial-scale=1">

    <title>Log In - Local Services Marketplace</title>

    <link rel="stylesheet"
          href="${pageContext.request.contextPath}/css/common.css">

    <link rel="stylesheet"
          href="${pageContext.request.contextPath}/css/auth.css">
</head>

<body>

<jsp:include page="/WEB-INF/views/components/navbar.jsp">
    <jsp:param name="navHideLogin" value="true" />
</jsp:include>

<main class="container auth-main">

    <section class="auth-card">

        <h1>Welcome back</h1>
        <p>Log in to your Local Services Marketplace account.</p>

        <c:if test="${(param.registered eq '1')}">
            <p class="message success" role="status">
                Your account has been created. You can now log in.
            </p>
        </c:if>

        <c:if test="${(param.loggedOut eq '1')}">
            <p class="message success" role="status">
                You have been logged out.
            </p>
        </c:if>

        <c:if test="${(param.reset eq '1')}">
            <p class="message success" role="status">
                Your password has been reset. You can now log in.
            </p>
        </c:if>

        <c:if test="${requestScope.error != null}">
            <p class="message error" role="alert">
                <c:out value="${requestScope.error}"/>
            </p>
        </c:if>

        <form method="post"
              action="${pageContext.request.contextPath}/login">

            <input type="hidden"
                   name="csrfToken"
                   value="${fn:escapeXml(sessionScope.csrfToken)}">

            <label for="username">Username</label>
            <input type="text"
                   id="username"
                   name="username"
                   autocomplete="username"
                   maxlength="50"
                   value="${fn:escapeXml(param.username)}"
                   required>

            <label for="password">Password</label>
            <input type="password"
                   id="password"
                   name="password"
                   autocomplete="current-password"
                   maxlength="128"
                   required>

            <div class="auth-help">
                <a href="${pageContext.request.contextPath}/forgot-password">
                    Forgot Password?
                </a>
            </div>

            <button type="submit" class="btn btn-primary">
                Log In
            </button>

        </form>

        <p class="auth-footer">
            New here?
            <a href="${pageContext.request.contextPath}/register">
                Create an account
            </a>
        </p>

    </section>

</main>

<footer>
    <p>© 2026 Local Services Marketplace</p>
</footer>

</body>
</html>
