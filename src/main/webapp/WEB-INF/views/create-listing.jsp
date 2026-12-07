<%@ page language="java" contentType="text/html; charset=UTF-8"
         pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport"
          content="width=device-width, initial-scale=1.0">

    <title>Create a Service Listing - Local Services Marketplace</title>

    <link rel="stylesheet"
          href="${pageContext.request.contextPath}/css/common.css">

    <link rel="stylesheet"
          href="${pageContext.request.contextPath}/css/create-listing.css">
</head>

<body>

<jsp:include page="/WEB-INF/views/components/navbar.jsp" />

<main class="container create-listing-main">

    <section class="create-listing-card">

        <p>
            <a href="${pageContext.request.contextPath}/">
                &larr; Back to Services
            </a>
        </p>

        <h1>Create a Service Listing</h1>

        <p>
            Describe the service you offer so customers
            can find you.
        </p>

        <c:if test="${requestScope.listingCreated}">

            <div class="message success" role="status">
                Your service listing was created successfully.
                <a href="${pageContext.request.contextPath}/">
                    Browse services
                </a>
                to find your listing.
            </div>

        </c:if>

        <c:if test="${requestScope.error != null}">

            <div class="message error" role="alert">
                <c:out value="${requestScope.error}"/>
            </div>

        </c:if>

        <form method="post"
              action="${pageContext.request.contextPath}/listings/create">

            <input type="hidden"
                   name="csrfToken"
                   value="${fn:escapeXml(sessionScope.csrfToken)}">

            <label for="title">Service Title</label>

            <input type="text"
                   id="title"
                   name="title"
                   maxlength="150"
                   required
                   value="${fn:escapeXml(param.title)}"
                   placeholder="Example: Lawn mowing in Ottawa">

            <label for="description">Description</label>

            <textarea id="description"
                      name="description"
                      maxlength="10000"
                      required
                      placeholder="Explain what you offer and what is included."
            ><c:out value="${param.description}"/></textarea>

            <label for="category">Category</label>

            <input type="text"
                   id="category"
                   name="category"
                   maxlength="100"
                   required
                   value="${fn:escapeXml(param.category)}"
                   placeholder="Example: Gardening">

            <label for="priceType">Price Type</label>

            <select id="priceType"
                    name="priceType"
                    required>

                <option value="NEGOTIABLE"
                    ${((param.priceType == null ? 'NEGOTIABLE' : param.priceType) eq 'NEGOTIABLE') ? 'selected' : ''}>
                    Negotiable
                </option>

                <option value="FIXED"
                    ${((param.priceType == null ? 'NEGOTIABLE' : param.priceType) eq 'FIXED') ? 'selected' : ''}>
                    Fixed Price
                </option>

                <option value="HOURLY"
                    ${((param.priceType == null ? 'NEGOTIABLE' : param.priceType) eq 'HOURLY') ? 'selected' : ''}>
                    Hourly Rate
                </option>

            </select>

            <label for="price">Price (CAD)</label>

            <input type="number"
                   id="price"
                   name="price"
                   min="0"
                   max="99999999.99"
                   step="0.01"
                   aria-describedby="priceHint"
                   value="${fn:escapeXml(param.price)}">

            <p class="hint" id="priceHint">
                Required for fixed or hourly services.
                You may leave it blank when the price is negotiable.
            </p>

            <button type="submit" class="btn btn-primary">
                Create Listing
            </button>

        </form>

    </section>

</main>

<footer>
    <p>© 2026 Local Services Marketplace</p>
</footer>

</body>
</html>
