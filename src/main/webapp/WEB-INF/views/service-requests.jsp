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

    <title>Service Requests - Local Services Marketplace</title>

    <link rel="stylesheet"
          href="${pageContext.request.contextPath}/css/common.css">

    <link rel="stylesheet"
          href="${pageContext.request.contextPath}/css/service-requests.css">
</head>
<body>

<jsp:include page="/WEB-INF/views/components/navbar.jsp" />

<main class="container requests-main">

    <p>
        <a href="${pageContext.request.contextPath}/account">
            &larr; Back to My Account
        </a>
    </p>

    <h1>Service Requests</h1>

    <c:choose>
        <c:when test="${(param.result eq 'created')}">
            <p class="request-message success" role="status">
                Your service request was submitted successfully.
            </p>
        </c:when>
        <c:when test="${(param.result eq 'updated')}">
            <p class="request-message success" role="status">
                The request has been updated.
            </p>
        </c:when>
        <c:when test="${(param.result eq 'notallowed')}">
            <p class="request-message error" role="alert">
                This request cannot be changed. It may have already
                been updated or you may not have permission.
            </p>
        </c:when>
        <c:when test="${(param.result eq 'invalid')}">
            <p class="request-message error" role="alert">
                Invalid request information.
            </p>
        </c:when>
    </c:choose>

    <section class="request-section">

        <h2>Requests I've Sent</h2>

        <c:choose>
            <c:when test="${empty requestScope.sentRequests}">

                <p>You haven't requested any services yet.</p>

            </c:when>
            <c:otherwise>

                <c:forEach var="item" items="${requestScope.sentRequests}">

                    <article class="request-card">

                        <div class="request-header">
                            <h3><c:out value="${item.listingTitle}"/></h3>

                            <span class="request-status">
                                <c:out value="${item.status}"/>
                            </span>
                        </div>

                        <p>
                            <strong>Provider:</strong>
                            <c:out value="${item.providerName}"/>
                        </p>

                        <p>
                            <strong>Request #:</strong>
                            ${item.requestId}
                        </p>

                        <p>
                            <strong>Submitted:</strong>
                            <c:out value="${item.requestedAt}"/>
                        </p>

                        <p class="request-text">
                            <strong>My Message:</strong>
                            <c:out value="${item.message}"/>
                        </p>

                        <c:if test="${item.providerResponse != null and not empty item.providerResponse and not item.providerResponse.isBlank()}">

                            <p class="request-text">
                                <strong>Provider Response:</strong>
                                <c:out value="${item.providerResponse}"/>
                            </p>
                        </c:if>

                        <div class="request-actions">

                            <c:if test="${(item.status eq 'PENDING')}">

                                <form method="post"
                                      action="${pageContext.request.contextPath}/requests"
                                      onsubmit="return confirm('Cancel this request?');">

                                    <input type="hidden"
                                           name="csrfToken"
                                           value="${fn:escapeXml(sessionScope.csrfToken)}">

                                    <input type="hidden"
                                           name="requestId"
                                           value="${item.requestId}">

                                    <input type="hidden"
                                           name="action" value="cancel">

                                    <button type="submit"
                                            class="btn btn-outline">
                                        Cancel Request
                                    </button>
                                </form>

                            </c:if>

                            <c:choose>
                                <c:when test="${(item.status eq 'COMPLETED') and not item.reviewed}">

                                    <a class="btn btn-primary"
                                       href="${pageContext.request.contextPath}/listing?id=${item.listingId}&requestId=${item.requestId}#review-form">
                                        Write a Review
                                    </a>

                                </c:when>
                                <c:when test="${item.reviewed}">

                                    <span class="reviewed-label">
                                        Reviewed
                                    </span>

                                </c:when>
                            </c:choose>

                        </div>
                    </article>

                </c:forEach>

            </c:otherwise>
        </c:choose>
    </section>

    <section class="request-section">

        <h2>Requests I've Received</h2>

        <c:choose>
            <c:when test="${empty requestScope.receivedRequests}">

                <p>No customers have requested your services yet.</p>

            </c:when>
            <c:otherwise>

                <c:forEach var="item" items="${requestScope.receivedRequests}">

                    <article class="request-card">

                        <div class="request-header">
                            <h3><c:out value="${item.listingTitle}"/></h3>

                            <span class="request-status">
                                <c:out value="${item.status}"/>
                            </span>
                        </div>

                        <p>
                            <strong>Customer:</strong>
                            <c:out value="${item.customerName}"/>
                        </p>

                        <p>
                            <strong>Email:</strong>
                            <c:choose>
                                <c:when test="${item.customerEmail != null and not empty item.customerEmail and not item.customerEmail.isBlank()}">
                                    <a href="mailto:${fn:escapeXml(item.customerEmail)}"><c:out value="${item.customerEmail}"/></a>
                                </c:when>
                                <c:otherwise>
                                    Not provided
                                </c:otherwise>
                            </c:choose>
                        </p>

                        <p>
                            <strong>Phone:</strong>
                            <c:choose>
                                <c:when test="${item.customerPhone != null and not empty item.customerPhone and not item.customerPhone.isBlank()}">
                                    <a href="tel:${fn:escapeXml(item.customerPhone)}"><c:out value="${item.customerPhone}"/></a>
                                </c:when>
                                <c:otherwise>
                                    Not provided
                                </c:otherwise>
                            </c:choose>
                        </p>

                        <p>
                            <strong>Request #:</strong>
                            ${item.requestId}
                        </p>

                        <p>
                            <strong>Submitted:</strong>
                            <c:out value="${item.requestedAt}"/>
                        </p>

                        <p class="request-text">
                            <strong>Customer Message:</strong>
                            <c:out value="${item.message}"/>
                        </p>

                        <c:if test="${item.providerResponse != null and not empty item.providerResponse and not item.providerResponse.isBlank()}">

                            <p class="request-text">
                                <strong>My Response:</strong>
                                <c:out value="${item.providerResponse}"/>
                            </p>

                        </c:if>

                        <c:choose>
                            <c:when test="${(item.status eq 'PENDING')}">

                                <form class="response-form"
                                      method="post"
                                      action="${pageContext.request.contextPath}/requests">

                                    <input type="hidden"
                                           name="csrfToken" value="${fn:escapeXml(sessionScope.csrfToken)}">

                                    <input type="hidden"
                                           name="requestId"
                                           value="${item.requestId}">

                                    <label for="response-${item.requestId}">
                                        Response (optional)
                                    </label>

                                    <textarea id="response-${item.requestId}"
                                              name="providerResponse"
                                              rows="3"
                                              maxlength="2000"
                                              placeholder="Add a message for the customer"></textarea>

                                    <div class="request-actions">
                                        <button type="submit"
                                                name="action"
                                                value="accept"
                                                class="btn btn-primary">
                                            Accept
                                        </button>

                                        <button type="submit"
                                                name="action"
                                                value="decline"
                                                class="btn btn-outline">
                                            Decline
                                        </button>
                                    </div>
                                </form>

                            </c:when>
                            <c:when test="${(item.status eq 'ACCEPTED')}">

                                <form method="post"
                                      action="${pageContext.request.contextPath}/requests"
                                      onsubmit="return confirm('Mark this service as completed?');">

                                    <input type="hidden"
                                           name="csrfToken"
                                           value="${fn:escapeXml(sessionScope.csrfToken)}">

                                    <input type="hidden"
                                           name="requestId"
                                           value="${item.requestId}">

                                    <input type="hidden"
                                           name="action"
                                           value="complete">

                                    <button type="submit" class="btn btn-primary">
                                        Mark Completed
                                    </button>
                                </form>

                            </c:when>
                        </c:choose>

                    </article>

                </c:forEach>

            </c:otherwise>
        </c:choose>
    </section>
</main>

<footer>
    <p>© 2026 Local Services Marketplace</p>
</footer>

</body>
</html>
