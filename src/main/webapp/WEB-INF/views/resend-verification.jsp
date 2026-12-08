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

    <title>Verify Your Email - Local Services Marketplace</title>

    <link rel="stylesheet"
          href="${pageContext.request.contextPath}/css/common.css">
    <link rel="stylesheet"
          href="${pageContext.request.contextPath}/css/auth.css">
</head>

<body>

<jsp:include page="/WEB-INF/views/components/navbar.jsp" />

<main class="container auth-main">
    <section class="auth-card">

        <h1>Verify your email</h1>

        <p>
            Enter your account's email address to request
            a new verification link.
        </p>

        <c:if test="${param.sent eq '1'}">
            <p class="message success" role="status">
                If an unverified account matches that email address,
                a verification link has been sent.
                Check your inbox and use the latest link within
                30 minutes.
            </p>
        </c:if>

        <c:if test="${requestScope.error != null}">
            <p class="message error" role="alert">
                <c:out value="${requestScope.error}" />
            </p>
        </c:if>

        <form method="post"
              action="${pageContext.request.contextPath}/resend-verification">

            <input type="hidden"
                   name="csrfToken"
                   value="${fn:escapeXml(sessionScope.csrfToken)}">

            <label for="email">Email address</label>
            <input type="email"
                   id="email"
                   name="email"
                   autocomplete="email"
                   maxlength="255"
                   value="${fn:escapeXml(param.email)}"
                   required>

            <button type="submit" class="btn btn-primary">
                Send verification email
            </button>
        </form>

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