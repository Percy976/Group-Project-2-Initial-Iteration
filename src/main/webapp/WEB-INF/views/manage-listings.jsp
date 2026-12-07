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

    <title>My Listings - Local Services Marketplace</title>

    <link rel="stylesheet"
          href="${pageContext.request.contextPath}/css/common.css">

    <link rel="stylesheet"
          href="${pageContext.request.contextPath}/css/manage-listings.css">
</head>

<body>

<jsp:include page="/WEB-INF/views/components/navbar.jsp" />

<main class="container manage-main">
    <section class="manage-card">

        <p>
            <a href="${pageContext.request.contextPath}/account">
                &larr; Back to My Account
            </a>
        </p>

        <c:choose>
            <c:when test="${editing != null}">

                <h1>Edit Listing</h1>

                <c:if test="${requestScope.error != null}">
                    <p class="message error" role="alert">
                        <c:out value="${requestScope.error}"/>
                    </p>
                </c:if>

                <form method="post"
                      class="listing-edit-form"
                      action="${pageContext.request.contextPath}/account/listings">

                    <input type="hidden" name="csrfToken"
                           value="${fn:escapeXml(sessionScope.csrfToken)}">

                    <input type="hidden" name="listingId"
                           value="${editing.id}">

                    <input type="hidden" name="action" value="update">

                    <label for="title">Service Title</label>
                    <input type="text" id="title" name="title"
                           maxlength="150" required
                           value="${fn:escapeXml(editing.title)}">

                    <label for="description">Description</label>
                    <textarea id="description" name="description"
                              rows="6" maxlength="10000"
                              required><c:out value="${editing.description}"/></textarea>

                    <label for="category">Category</label>
                    <input type="text" id="category" name="category"
                           maxlength="100" required
                           value="${fn:escapeXml(editing.category)}">

                    <label for="priceType">Price Type</label>
                    <select id="priceType" name="priceType" required>
                        <option value="NEGOTIABLE"
                            ${(editing.priceType eq 'NEGOTIABLE') ? 'selected' : ''}>
                            Negotiable
                        </option>
                        <option value="FIXED"
                            ${(editing.priceType eq 'FIXED') ? 'selected' : ''}>
                            Fixed Price
                        </option>
                        <option value="HOURLY"
                            ${(editing.priceType eq 'HOURLY') ? 'selected' : ''}>
                            Hourly Rate
                        </option>
                    </select>

                    <label for="price">Price (CAD)</label>
                    <input type="number" id="price" name="price"
                           min="0" max="99999999.99" step="0.01"
                           value="${fn:escapeXml(editing.price)}">

                    <p class="hint">
                        Required for fixed and hourly services.
                        Optional for negotiable pricing.
                    </p>

                    <div class="listing-actions">
                        <button type="submit" class="btn btn-primary">
                            Save Changes
                        </button>
                        <a href="${pageContext.request.contextPath}/account/listings"
                           class="btn btn-outline">
                            Cancel
                        </a>
                    </div>
                </form>

            </c:when>
            <c:otherwise>

                <div class="manage-heading">
                    <h1>My Listings</h1>
                    <a href="${pageContext.request.contextPath}/listings/create"
                       class="btn btn-primary">
                        Create Listing
                    </a>
                </div>

                <c:choose>
                    <c:when test="${(param.result eq 'updated')}">
                        <p class="message success" role="status">
                            Your listing was updated successfully.
                        </p>
                    </c:when>
                    <c:when test="${(param.result eq 'removed')}">
                        <p class="message success" role="status">
                            Your listing has been removed from public browsing.
                        </p>
                    </c:when>
                    <c:when test="${(param.result eq 'activated')}">
                        <p class="message success" role="status">
                            Your listing is active again.
                        </p>
                    </c:when>
                </c:choose>

                <c:choose>
                    <c:when test="${empty listings}">

                        <p>
                            You haven't created any service listings yet.
                        </p>

                    </c:when>
                    <c:otherwise>

                        <c:forEach var="listing" items="${listings}">

                            <article class="managed-listing">
                                <div>
                                    <h2><c:out value="${listing.title}"/></h2>

                                    <p class="listing-meta">
                                        <c:out value="${listing.category}"/>
                                        &middot;
                                        ${(listing.status eq 'ACTIVE') ? 'Active' : 'Inactive'}
                                        &middot;
                                        <c:choose>
                                            <c:when test="${listing.price == null}">Negotiable</c:when>
                                            <c:otherwise>$<c:out value="${listing.price}"/></c:otherwise>
                                            </c:choose>
                                    </p>
                                </div>

                                <div class="listing-actions">

                                    <c:if test="${(listing.status eq 'ACTIVE')}">
                                        <a class="btn btn-outline"
                                           href="${pageContext.request.contextPath}/listing?id=${listing.id}">
                                            View
                                        </a>
                                    </c:if>

                                    <a class="btn btn-outline"
                                       href="${pageContext.request.contextPath}/account/listings?edit=${listing.id}">
                                        Edit
                                    </a>

                                    <form method="post"
                                          action="${pageContext.request.contextPath}/account/listings"
                                          onsubmit="return confirm('Change this listing\'s availability?');">

                                        <input type="hidden" name="csrfToken"
                                               value="${fn:escapeXml(sessionScope.csrfToken)}">
                                        <input type="hidden" name="listingId"
                                               value="${listing.id}">

                                        <c:choose>
                                            <c:when test="${(listing.status eq 'ACTIVE')}">
                                                <input type="hidden" name="action"
                                                       value="deactivate">
                                                <button type="submit"
                                                        class="btn btn-danger">
                                                    Remove
                                                </button>
                                            </c:when>
                                            <c:otherwise>
                                                <input type="hidden" name="action"
                                                       value="activate">
                                                <button type="submit"
                                                        class="btn btn-primary">
                                                    Restore
                                                </button>
                                            </c:otherwise>
                                        </c:choose>
                                    </form>
                                </div>
                            </article>

                        </c:forEach>

                    </c:otherwise>
                </c:choose>

            </c:otherwise>
        </c:choose>

    </section>
</main>

<footer>
    <p>© 2026 Local Services Marketplace</p>
</footer>

</body>
</html>
