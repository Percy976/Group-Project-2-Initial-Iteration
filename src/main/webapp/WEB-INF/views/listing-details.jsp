<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport"
          content="width=device-width, initial-scale=1">

    <title>
        <c:out value="${listing.serviceName}"/>
        - Local Services Marketplace
    </title>

    <link rel="stylesheet"
          href="${pageContext.request.contextPath}/css/common.css">

    <link rel="stylesheet"
          href="${pageContext.request.contextPath}/css/listing-details.css">
</head>

<body>

<jsp:include page="/WEB-INF/views/components/navbar.jsp" />

<main class="container">

    <section class="listing-details">

        <p>
            <a href="${pageContext.request.contextPath}/">
                &larr; Back to Services
            </a>
        </p>

        <h1><c:out value="${listing.serviceName}"/></h1>

        <p class="provider">
            Provided by
            <a href="${pageContext.request.contextPath}/provider?id=${listing.providerId}">
                <strong>
                    <c:out value="${listing.providerName}"/>
                </strong>
            </a>
        </p>

        <p class="listing-category">
            <strong>Category:</strong>
            <c:out value="${listing.category}"/>
        </p>

        <h2>About This Service</h2>

        <p class="description">
            <c:out value="${listing.description}"/>
        </p>

        <h2>Pricing</h2>

        <p>
            <c:choose>
                <c:when test="${listing.price != null}">
                    $<c:out value="${listing.price}"/>
                </c:when>
                <c:otherwise>
                    Contact for pricing
                </c:otherwise>
            </c:choose>
        </p>

        <c:if test="${not requestScope.isOwner}">

            <section id="request-service"
                     style="margin-top: 30px;">

                <h2>Request This Service</h2>

                <c:choose>
                    <c:when test="${(param.requestError eq 'invalid')}">

                        <p role="alert" style="color: #a51c1c;">
                            Please enter a message of 1–2000 characters.
                        </p>

                    </c:when>
                    <c:when test="${(param.requestError eq 'notallowed')}">

                        <p role="alert" style="color: #a51c1c;">
                            This listing is no longer available
                            for service requests.
                        </p>

                    </c:when>
                </c:choose>

                <c:choose>
                    <c:when test="${sessionScope.user == null}">

                        <p>
                            Log in to send a request to this provider.
                        </p>

                        <a href="${pageContext.request.contextPath}/login"
                           class="btn btn-primary">
                            Log In to Request Service
                        </a>

                    </c:when>
                    <c:otherwise>

                        <p>
                            Tell the provider what work you need done.
                        </p>

                        <form method="post"
                              action="${pageContext.request.contextPath}/requests">

                            <input type="hidden"
                                   name="csrfToken"
                                   value="${fn:escapeXml(sessionScope.csrfToken)}">

                            <input type="hidden"
                                   name="action"
                                   value="create">

                            <input type="hidden"
                                   name="listingId"
                                   value="${listing.listingId}">

                            <label for="request-message">
                                Your Message
                            </label>

                            <textarea id="request-message"
                                      name="message"
                                      rows="5"
                                      maxlength="2000"
                                      required
                                      style="display:block;width:100%;box-sizing:border-box;padding:12px;margin:10px 0 16px;border:1px solid #cbd5d1;border-radius:6px;font:inherit;"></textarea>

                            <button type="submit" class="btn btn-primary">
                                Submit Service Request
                            </button>
                        </form>

                    </c:otherwise>
                </c:choose>

            </section>

        </c:if>

    </section>

    <section class="reviews" id="reviews">

        <h2>Customer Reviews</h2>

        <c:choose>
            <c:when test="${averageRating != null}">

                <p>
                    <strong>Average Rating:</strong>
                    <fmt:formatNumber value="${averageRating}" pattern="0.0" groupingUsed="false"/> / 5
                </p>

            </c:when>
            <c:otherwise>

                <p>No ratings yet.</p>

            </c:otherwise>
        </c:choose>

        <c:choose>
            <c:when test="${(param.reviewSuccess eq '1') or (param.reviewSuccess eq 'created')}">
                <p class="review-feedback success" role="status">Your review was submitted successfully.</p>
            </c:when>
            <c:when test="${(param.reviewSuccess eq 'updated')}">
                <p class="review-feedback success" role="status">Your review was updated successfully.</p>
            </c:when>
            <c:when test="${(param.reviewSuccess eq 'deleted')}">
                <p class="review-feedback success" role="status">Your review was deleted successfully.</p>
            </c:when>
        </c:choose>

        <c:choose>
            <c:when test="${(param.reviewError eq 'notowner')}">
                <p class="review-feedback error" role="alert">Review not found, or you do not have permission to modify it.</p>
            </c:when>
            <c:when test="${(param.reviewError eq 'invalid')}">
                <p class="review-feedback error" role="alert">Please provide valid review information.</p>
            </c:when>
            <c:when test="${(param.reviewError eq 'ineligible')}">
                <p class="review-feedback error" role="alert">You can only review your own completed service requests for this listing.</p>
            </c:when>
            <c:when test="${(param.reviewError eq 'duplicate')}">
                <p class="review-feedback error" role="alert">You have already reviewed this request.</p>
            </c:when>
        </c:choose>

        <c:choose>
            <c:when test="${not empty reviews}">
                <c:forEach var="review" items="${reviews}">
                    <article class="review">
                        <div id="review-view-${review.reviewId}" class="review-view">
                            <p class="review-rating">${review.rating}/5</p>
                            <h3 class="review-title"><c:out value="${review.title}"/></h3>
                            <p class="review-description"><c:out value="${review.description}"/></p>

                            <c:if test="${not empty sessionScope.user and sessionScope.user.userId == review.customerId}">
                                <div class="review-actions">
                                    <button type="button" class="btn btn-outline"
                                            onclick="toggleReviewEdit(${review.reviewId}, true)">Edit</button>
                                    <button type="submit" form="delete-review-${review.reviewId}"
                                            class="btn btn-danger">Delete</button>
                                </div>
                            </c:if>
                        </div>

                        <c:if test="${not empty sessionScope.user and sessionScope.user.userId == review.customerId}">
                            <div id="review-editor-${review.reviewId}" class="review-editor" hidden>
                                <form method="post" action="${pageContext.request.contextPath}/review">
                                    <input type="hidden" name="csrfToken" value="${fn:escapeXml(sessionScope.csrfToken)}">
                                    <input type="hidden" name="action" value="update">
                                    <input type="hidden" name="listingId" value="${listing.listingId}">
                                    <input type="hidden" name="reviewId" value="${review.reviewId}">

                                    <label for="review-rating-${review.reviewId}">Rating</label>
                                    <select id="review-rating-${review.reviewId}" name="rating" required>
                                        <c:forEach var="ratingIndex" begin="1" end="5">
                                            <c:set var="stars" value="${6 - ratingIndex}"/>
                                            <option value="${stars}" ${stars == review.rating ? 'selected' : ''}>${stars} - ${stars == 5 ? 'Excellent' : stars == 4 ? 'Good' : stars == 3 ? 'Average' : stars == 2 ? 'Poor' : 'Terrible'}</option>
                                        </c:forEach>
                                    </select>

                                    <label for="review-title-${review.reviewId}">Review Title</label>
                                    <input id="review-title-${review.reviewId}" type="text" name="title"
                                           maxlength="150" value="${fn:escapeXml(review.title)}" required>

                                    <label for="review-description-${review.reviewId}">Review Description</label>
                                    <textarea id="review-description-${review.reviewId}" name="description"
                                              rows="5" required><c:out value="${review.description}"/></textarea>

                                    <div class="review-actions">
                                        <button type="submit" class="btn btn-primary">Save Changes</button>
                                        <button type="button" class="btn btn-outline"
                                                onclick="toggleReviewEdit(${review.reviewId}, false)">Cancel</button>
                                        <button type="submit" form="delete-review-${review.reviewId}"
                                                class="btn btn-danger">Delete</button>
                                    </div>
                                </form>
                            </div>

                            <form id="delete-review-${review.reviewId}" class="delete-form"
                                  method="post" action="${pageContext.request.contextPath}/review"
                                  onsubmit="return confirm('Delete this review permanently?');">
                                <input type="hidden" name="csrfToken" value="${fn:escapeXml(sessionScope.csrfToken)}">
                                <input type="hidden" name="action" value="delete">
                                <input type="hidden" name="listingId" value="${listing.listingId}">
                                <input type="hidden" name="reviewId" value="${review.reviewId}">
                            </form>
                        </c:if>
                    </article>
                </c:forEach>
            </c:when>
            <c:otherwise>
                <p>There are no reviews for this service yet.</p>
            </c:otherwise>
        </c:choose>

    </section>

    <section class="review-form" id="review-form">
        <h2>Write a Review</h2>

        <c:choose>
            <c:when test="${sessionScope.user == null}">
                <p>Log in to review a service after completing a service request.</p>
            </c:when>
            <c:when test="${requestScope.isOwner}">
                <p>You cannot review your own service listing.</p>
            </c:when>
            <c:when test="${reviewEligibility == 'NO_REQUEST'}">
                <p>You cannot write a review because you have not requested this service.</p>
            </c:when>
            <c:when test="${reviewEligibility == 'NOT_COMPLETED'}">
                <p>You can review this service after your service request has been marked completed.</p>
            </c:when>
            <c:when test="${reviewEligibility == 'ALREADY_REVIEWED'}">
                <p>You have already reviewed your completed service request. You can edit or delete your review above.</p>
            </c:when>
            <c:when test="${reviewEligibility == 'ELIGIBLE'}">
                <form method="post" action="${pageContext.request.contextPath}/review">
                    <input type="hidden" name="csrfToken" value="${fn:escapeXml(sessionScope.csrfToken)}">
                    <input type="hidden" name="action" value="create">
                    <input type="hidden" name="listingId" value="${listing.listingId}">

                    <label for="rating">Rating</label>
                    <select id="rating" name="rating" required>
                        <option value="">Choose a rating</option>
                        <option value="5">5 - Excellent</option>
                        <option value="4">4 - Good</option>
                        <option value="3">3 - Average</option>
                        <option value="2">2 - Poor</option>
                        <option value="1">1 - Terrible</option>
                    </select>

                    <label for="title">Review Title</label>
                    <input type="text" id="title" name="title" maxlength="150" required>

                    <label for="description">Review Description</label>
                    <textarea id="description" name="description" rows="5" required></textarea>

                    <button type="submit" class="btn btn-primary">Submit Review</button>
                </form>
            </c:when>
        </c:choose>
    </section>

</main>

<footer>
    <p>© 2026 Local Services Marketplace</p>
</footer>

<script>
    function toggleReviewEdit(reviewId, editing) {
        const display = document.getElementById('review-view-' + reviewId);
        const editor = document.getElementById('review-editor-' + reviewId);
        if (!display || !editor) return;
        display.hidden = editing;
        editor.hidden = !editing;
        if (editing) {
            editor.querySelector('select').focus();
        } else {
            editor.querySelector('form').reset();
            display.querySelector('button').focus();
        }
    }
</script>
</body>
</html>
