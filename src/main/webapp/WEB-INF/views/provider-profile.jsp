<%@ page contentType="text/html; charset=UTF-8"
         pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport"
          content="width=device-width, initial-scale=1">

    <title>
        <c:out value="${requestScope.providerName}"/>
        - Local Services Marketplace
    </title>

    <link rel="stylesheet"
          href="${pageContext.request.contextPath}/css/common.css">

    <link rel="stylesheet"
          href="${pageContext.request.contextPath}/css/provider-profile.css">
</head>

<body>

<jsp:include page="/WEB-INF/views/components/navbar.jsp" />

<main class="container provider-main">

    <section class="provider-card">

        <p>
            <a href="${pageContext.request.contextPath}/">
                &larr; Back to Services
            </a>
        </p>

        <h1><c:out value="${requestScope.providerName}"/></h1>
        <p class="provider-subtitle">Service Provider</p>

        <h2>About This Provider</h2>

        <c:choose>
            <c:when test="${provider.bio != null and not empty provider.bio and not provider.bio.isBlank()}">

                <p class="provider-bio">
                    <c:out value="${provider.bio}"/>
                </p>

            </c:when>
            <c:otherwise>

                <p class="provider-empty">
                    This provider hasn't added a description yet.
                </p>

            </c:otherwise>
        </c:choose>

        <c:if test="${requestScope.ownProfile}">
            <a href="${pageContext.request.contextPath}/account"
               class="btn btn-outline">
                Edit My Profile
            </a>
        </c:if>

    </section>

    <section class="provider-card">

        <h2>Services Offered</h2>

        <c:choose>
            <c:when test="${empty providerListings}">

                <p class="provider-empty">
                    This provider has no active service listings.
                </p>

            </c:when>
            <c:otherwise>

                <div class="provider-listings">

                    <c:forEach var="listing" items="${providerListings}">

                        <article class="provider-listing">

                            <h3>
                                <c:out value="${listing.serviceName}"/>
                            </h3>

                            <p class="listing-description">
                                <c:out value="${listing.description}"/>
                            </p>

                            <div class="provider-listing-footer">

                                <strong>
                                    <c:choose>
                                        <c:when test="${listing.price != null}">
                                            $<c:out value="${listing.price}"/>
                                        </c:when>
                                        <c:otherwise>
                                            Contact for pricing
                                        </c:otherwise>
                                    </c:choose>
                                </strong>

                                <a class="btn btn-primary"
                                   href="${pageContext.request.contextPath}/listing?id=${listing.listingId}">
                                    View Details
                                </a>

                            </div>

                        </article>

                    </c:forEach>

                </div>

            </c:otherwise>
        </c:choose>

    </section>

</main>

<footer>
    <p>© 2026 Local Services Marketplace</p>
</footer>

</body>
</html>
