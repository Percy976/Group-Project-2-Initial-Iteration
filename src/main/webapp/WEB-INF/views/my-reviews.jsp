<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>My Reviews - Local Services Marketplace</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/common.css">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/my-reviews.css">
</head>
<body>
<jsp:include page="/WEB-INF/views/components/navbar.jsp" />

<main class="container reviews-main">
    <section class="reviews-card">
        <a href="${pageContext.request.contextPath}/account">&larr; Back to My Account</a>
        <h1>My Reviews</h1>
        <p>Manage reviews you've written for completed services.</p>

        <c:choose>
            <c:when test="${(param.reviewSuccess eq 'updated')}">
                <p class="message success" role="status">Your review was updated successfully.</p>
            </c:when>
            <c:when test="${(param.reviewSuccess eq 'deleted')}">
                <p class="message success" role="status">Your review was deleted successfully.</p>
            </c:when>
        </c:choose>

        <c:choose>
            <c:when test="${(param.reviewError eq 'invalid')}">
                <p class="message error" role="alert">Please provide valid review information.</p>
            </c:when>
            <c:when test="${(param.reviewError eq 'notowner')}">
                <p class="message error" role="alert">Review not found, or you do not have permission to modify it.</p>
            </c:when>
        </c:choose>

        <c:choose>
            <c:when test="${empty myReviews}">
                <p>You haven't written any reviews yet.</p>
                <a href="${pageContext.request.contextPath}/listings" class="btn btn-primary">Browse Services</a>
            </c:when>
            <c:otherwise>
                <c:forEach var="item" items="${myReviews}">
                    <c:set var="review" value="${item.review}"/>
                    <article class="review-item">
                        <h2 class="service-name">
                            <a href="${pageContext.request.contextPath}/listing?id=${review.listingId}#reviews">${fn:escapeXml(item.listingName)}</a>
                        </h2>

                        <div id="review-view-${review.reviewId}" class="review-view">
                            <p class="review-rating">${review.rating}/5</p>
                            <h3 class="review-title"><c:out value="${review.title}"/></h3>
                            <p class="review-description"><c:out value="${review.description}"/></p>
                            <div class="review-actions">
                                <button type="button" class="btn btn-outline"
                                        onclick="toggleReviewEdit(${review.reviewId}, true)">Edit</button>
                                <button type="submit" form="delete-review-${review.reviewId}" class="btn btn-danger">Delete</button>
                            </div>
                        </div>

                        <div id="review-editor-${review.reviewId}" class="review-editor" hidden>
                            <form id="edit-review-${review.reviewId}" method="post" action="${pageContext.request.contextPath}/review">
                                <input type="hidden" name="csrfToken" value="${fn:escapeXml(sessionScope.csrfToken)}">
                                <input type="hidden" name="returnTo" value="my-reviews">
                                <input type="hidden" name="action" value="update">
                                <input type="hidden" name="listingId" value="${review.listingId}">
                                <input type="hidden" name="reviewId" value="${review.reviewId}">

                                <label for="rating-${review.reviewId}">Rating</label>
                                <select id="rating-${review.reviewId}" name="rating" required>
                                    <c:forEach var="ratingIndex" begin="1" end="5">
                                        <c:set var="stars" value="${6 - ratingIndex}"/>
                                        <option value="${stars}" ${stars == review.rating ? 'selected' : ''}>${stars} - ${stars == 5 ? 'Excellent' : stars == 4 ? 'Good' : stars == 3 ? 'Average' : stars == 2 ? 'Poor' : 'Terrible'}</option>
                                    </c:forEach>
                                </select>
                                <label for="title-${review.reviewId}">Review Title</label>
                                <input type="text" id="title-${review.reviewId}" name="title" maxlength="150" value="${fn:escapeXml(review.title)}" required>
                                <label for="description-${review.reviewId}">Review Description</label>
                                <textarea id="description-${review.reviewId}" name="description" rows="5" required><c:out value="${review.description}"/></textarea>

                                <div class="review-actions">
                                    <button type="submit" class="btn btn-primary">Save Changes</button>
                                    <button type="button" class="btn btn-outline"
                                            onclick="toggleReviewEdit(${review.reviewId}, false)">Cancel</button>
                                    <button type="submit" form="delete-review-${review.reviewId}" class="btn btn-danger">Delete</button>
                                </div>
                            </form>
                        </div>

                        <form id="delete-review-${review.reviewId}" class="delete-form" method="post"
                              action="${pageContext.request.contextPath}/review"
                              onsubmit="return confirm('Delete this review permanently?');">
                            <input type="hidden" name="csrfToken" value="${fn:escapeXml(sessionScope.csrfToken)}">
                            <input type="hidden" name="returnTo" value="my-reviews">
                            <input type="hidden" name="action" value="delete">
                            <input type="hidden" name="listingId" value="${review.listingId}">
                            <input type="hidden" name="reviewId" value="${review.reviewId}">
                        </form>
                    </article>
                </c:forEach>
            </c:otherwise>
        </c:choose>
    </section>
</main>
<footer><p>© 2026 Local Services Marketplace</p></footer>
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
