<%@ page contentType="text/html; charset=UTF-8"
         pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">

    <title>My Account - Local Services Marketplace</title>

    <link rel="stylesheet"
          href="${pageContext.request.contextPath}/css/common.css">

    <link rel="stylesheet"
          href="${pageContext.request.contextPath}/css/account.css">
</head>

<body>

<jsp:include page="/WEB-INF/views/components/navbar.jsp" />

<main class="container account-main">

    <section class="account-card">

        <h1>My Account</h1>

        <c:if test="${(param.updated eq '1')}">
            <p class="success" role="status">
                Your profile has been updated successfully.
            </p>
        </c:if>

        <div id="profile-view">

            <dl>
                <dt>Username</dt>
                <dd><c:out value="${sessionScope.user.username}"/></dd>

                <dt>Name</dt>
                <dd><c:out value="${sessionScope.user.name}"/></dd>

                <dt>Email</dt>
                <dd><c:out value="${sessionScope.user.email}"/></dd>

                <dt>Phone number</dt>
                <dd>
                    <c:choose>
                        <c:when test="${empty sessionScope.user.phoneNumber or sessionScope.user.phoneNumber.isBlank()}">Not provided</c:when>
                        <c:otherwise><c:out value="${sessionScope.user.phoneNumber}"/></c:otherwise>
                        </c:choose>
                </dd>

                <dt>Bio</dt>
                <dd>
                    <c:choose>
                        <c:when test="${empty sessionScope.user.bio or sessionScope.user.bio.isBlank()}">Not provided</c:when>
                        <c:otherwise><c:out value="${sessionScope.user.bio}"/></c:otherwise>
                        </c:choose>
                </dd>
            </dl>

            <button type="button"
                    id="edit-profile-button"
                    class="btn btn-primary">
                Edit Profile
            </button>

        </div>

        <section id="profile-edit" class="edit-profile" hidden>

            <form id="edit-profile-form"
                  method="post"
                  action="${pageContext.request.contextPath}/account/update">

                <input type="hidden"
                       name="csrfToken"
                       value="${fn:escapeXml(sessionScope.csrfToken)}">

                <label for="firstName">First Name</label>

                <input type="text"
                       id="firstName"
                       name="firstName"
                       maxlength="100"
                       value="${fn:escapeXml(sessionScope.user.firstName)}"
                       required>

                <label for="lastName">Last Name</label>

                <input type="text"
                       id="lastName"
                       name="lastName"
                       maxlength="100"
                       value="${fn:escapeXml(sessionScope.user.lastName)}"
                       required>

                <label for="email">Email</label>

                <input type="email"
                       id="email"
                       name="email"
                       maxlength="255"
                       value="${fn:escapeXml(sessionScope.user.email)}"
                       required>

                <label for="phone">Phone Number</label>

                <input type="tel"
                       id="phone"
                       name="phone"
                       maxlength="30"
                       value="${fn:escapeXml(sessionScope.user.phoneNumber)}">

                <label for="bio">Bio</label>

                <textarea id="bio"
                          name="bio"
                          rows="4"
                          maxlength="2000"><c:out value="${sessionScope.user.bio}"/></textarea>

                <div class="profile-actions">

                    <button type="submit" class="btn btn-primary">
                        Save Changes
                    </button>

                    <button type="button"
                            id="cancel-edit-button"
                            class="btn btn-outline">
                        Cancel
                    </button>

                </div>
            </form>
        </section>

        <section class="edit-profile">

            <h2>My Service Listings</h2>

            <p>
                View, edit, or remove the services you offer
                in the marketplace.
            </p>

            <div class="profile-actions">

                <a href="${pageContext.request.contextPath}/account/listings"
                   class="btn btn-primary">
                    Manage My Listings
                </a>

                <a href="${pageContext.request.contextPath}/listings/create"
                   class="btn btn-outline">
                    Create Listing
                </a>

            </div>
        </section>

        <section class="edit-profile">

            <h2>My Reviews</h2>

            <p>
                View, edit, or delete reviews you've written
                for services in the marketplace.
            </p>

            <div class="profile-actions">
                <a href="${pageContext.request.contextPath}/account/reviews"
                   class="btn btn-primary">
                    Manage My Reviews
                </a>
            </div>

        </section>

        <section class="edit-profile">

            <h2>Service Requests</h2>

            <p>
                Manage requests you've sent to providers
                and requests customers have sent to you.
            </p>

            <div class="profile-actions">
                <a href="${pageContext.request.contextPath}/requests"
                   class="btn btn-primary">
                    Manage Service Requests
                </a>
            </div>

        </section>

    </section>
</main>

<footer>
    <p>© 2026 Local Services Marketplace</p>
</footer>

<script>
    const profileView = document.getElementById("profile-view");
    const profileEdit = document.getElementById("profile-edit");
    const editButton = document.getElementById("edit-profile-button");
    const cancelButton = document.getElementById("cancel-edit-button");
    const editForm = document.getElementById("edit-profile-form");

    editButton.addEventListener("click", () => {
        profileView.hidden = true;
        profileEdit.hidden = false;
        document.getElementById("firstName").focus();
    });

    cancelButton.addEventListener("click", () => {
        editForm.reset();
        profileEdit.hidden = true;
        profileView.hidden = false;
    });
</script>

</body>
</html>
