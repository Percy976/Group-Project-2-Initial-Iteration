<%@ page contentType="text/html; charset=UTF-8"
         pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport"
          content="width=device-width, initial-scale=1.0">

    <title>Forgot Password - Local Services Marketplace</title>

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

        <h1>Forgot Password?</h1>

        <p>
            Enter your registered email address to request
            a password reset link.
        </p>

        <c:choose>
            <c:when test="${(requestScope.submitted eq true)}">

                <p class="message success" role="status">
                    If an account exists with that email address,
                    a password reset link will be sent.
                </p>

            </c:when>
            <c:otherwise>

                <c:if test="${requestScope.error != null}">

                    <p class="message error" role="alert">
                        <c:out value="${requestScope.error}"/>
                    </p>

                </c:if>

                <form method="post"
                      action="${pageContext.request.contextPath}/forgot-password">

                    <input type="hidden"
                           name="csrfToken"
                           value="${fn:escapeXml(sessionScope.csrfToken)}">

                    <label for="email">Email Address</label>

                    <input type="email"
                           id="email"
                           name="email"
                           maxlength="255"
                           autocomplete="email"
                           required>

                    <button type="submit" class="btn btn-primary">
                        Request Password Reset
                    </button>

                </form>

            </c:otherwise>
        </c:choose>

        <p class="auth-footer">
            <a href="${pageContext.request.contextPath}/login">
                Back to Log In
            </a>
        </p>

    </section>

</main>

<footer>
    <p>© 2026 Local Services Marketplace</p>
</footer>

</body>
</html>
