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

    <title>Reset Password - Local Services Marketplace</title>

    <link rel="stylesheet"
          href="${pageContext.request.contextPath}/css/common.css">

    <link rel="stylesheet"
          href="${pageContext.request.contextPath}/css/auth.css">
</head>

<body>

<jsp:include page="/WEB-INF/views/components/navbar.jsp" />

<main class="container auth-main">

    <section class="auth-card">

        <h1>Reset Password</h1>

        <c:choose>
            <c:when test="${(requestScope.invalidToken eq true)}">

                <p class="message error" role="alert">
                    This password reset link is invalid, expired,
                    or has already been used.
                </p>

                <p>
                    You can request a new password reset link.
                </p>

                <p class="auth-footer">
                    <a href="${pageContext.request.contextPath}/forgot-password">
                        Request New Link
                    </a>
                </p>

            </c:when>
            <c:otherwise>

                <p>
                    Enter a new password for your account.
                </p>

                <c:if test="${requestScope.error != null}">
                    <p class="message error" role="alert">
                        <c:out value="${requestScope.error}"/>
                    </p>
                </c:if>

                <form method="post"
                      action="${pageContext.request.contextPath}/reset-password">

                    <input type="hidden"
                           name="csrfToken"
                           value="${fn:escapeXml(sessionScope.csrfToken)}">

                    <input type="hidden"
                           name="token"
                           value="${fn:escapeXml(requestScope.token)}">

                    <label for="password">New Password</label>

                    <input type="password"
                           id="password"
                           name="password"
                           autocomplete="new-password"
                           minlength="8"
                           maxlength="128"
                           required>

                    <p class="hint">
                        Use 8–128 characters.
                    </p>

                    <label for="confirmPassword">
                        Confirm New Password
                    </label>

                    <input type="password"
                           id="confirmPassword"
                           name="confirmPassword"
                           autocomplete="new-password"
                           minlength="8"
                           maxlength="128"
                           required>

                    <button type="submit" class="btn btn-primary">
                        Reset Password
                    </button>

                </form>

            </c:otherwise>
        </c:choose>

    </section>

</main>

<footer>
    <p>© 2026 Local Services Marketplace</p>
</footer>

</body>
</html>
