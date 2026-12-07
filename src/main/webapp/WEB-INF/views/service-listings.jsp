<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>

<c:if test="${not requestScope.isBatch}">
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">

    <title>Local Services Marketplace</title>

    <link rel="stylesheet"
          href="${pageContext.request.contextPath}/css/common.css">

    <link rel="stylesheet"
          href="${pageContext.request.contextPath}/css/service-listings.css">
</head>
<body>

<jsp:include page="/WEB-INF/views/components/navbar.jsp" />

<section class="hero">
    <div class="container">
        <h1>Find services in your community</h1>
        <p>Connect with local professionals for everyday jobs.</p>

        <form class="search-form"
              action="${pageContext.request.contextPath}/listings"
              method="get">

            <input type="search"
                   name="q"
                   value="${fn:escapeXml(searchQuery)}"
                   placeholder="Search services or providers...">

            <button type="submit" class="btn btn-primary">
                Search
            </button>
        </form>
    </div>
</section>

<main class="container">
    <section class="browse-header">
        <div>
            <h2>
                ${requestScope.searching ? 'Search Results' : 'Available Services'}
            </h2>

            <p>
                <c:choose>
                    <c:when test="${requestScope.searching}">
                        Showing results for
                        <strong><c:out value="${searchQuery}"/></strong>
                        —
                        <a href="${pageContext.request.contextPath}/listings">
                            Clear search
                        </a>
                    </c:when>
                    <c:otherwise>
                        Explore services offered by local providers.
                    </c:otherwise>
                </c:choose>
            </p>
        </div>
        <a href="${pageContext.request.contextPath}/listings/create"
           class="btn btn-primary">Create Listing</a>
    </section>

    <section class="listing-grid" id="listing-grid">
</c:if>

<c:forEach var="listing" items="${listings}">
    <article class="listing-card">
        <div class="listing-body">
            <h3><c:out value="${listing.serviceName}"/></h3>

            <p class="listing-category">
                <strong>Category:</strong> <c:out value="${listing.category}"/>
            </p>

            <p class="description">
                <c:out value="${listing.description}"/>
            </p>

            <p class="provider">
                Provided by <c:out value="${listing.providerName}"/>
            </p>

            <div class="listing-footer">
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

                <a href="${pageContext.request.contextPath}/listing?id=${listing.listingId}"
                   class="btn btn-primary">
                    View Details
                </a>
            </div>
        </div>
    </article>
</c:forEach>

<c:if test="${not requestScope.isBatch}">
    </section>

    <c:if test="${empty listings}">
        <p>
            ${requestScope.searching ? 'No matching services found. Try a different keyword.' : 'No services are currently available.'}
        </p>
    </c:if>

    <div id="scroll-trigger"></div>

    <p id="results-message" hidden aria-live="polite">
        You've reached the end of the results.
    </p>
</main>

<footer>
    <p>© 2026 Local Services Marketplace</p>
</footer>

<script>
    const grid = document.getElementById("listing-grid");
    const trigger = document.getElementById("scroll-trigger");
    const resultsMessage = document.getElementById("results-message");
    const pageSize = 30;

    // Preserve the search when requesting additional pages.
    const searchQuery =
        new URLSearchParams(window.location.search).get("q") || "";

    let nextPage = 1;
    let loading = false;
    let hasMore = ${requestScope.hasMore};

    function showEndMessage() {
        resultsMessage.textContent =
            "You've reached the end of the results.";

        resultsMessage.hidden = false;
    }

    const observer = new IntersectionObserver(async (entries) => {
        if (!entries[0].isIntersecting || loading || !hasMore) {
            return;
        }

        loading = true;
        observer.unobserve(trigger);

        resultsMessage.textContent = "Loading more services...";
        resultsMessage.hidden = false;

        try {
            const params = new URLSearchParams({
                page: String(nextPage),
                q: searchQuery
            });

            const response = await fetch(
                "${pageContext.request.contextPath}/listings?"
                + params.toString()
            );

            if (!response.ok) {
                throw new Error("Failed to load listings");
            }

            const html = await response.text();
            const template = document.createElement("template");

            template.innerHTML = html.trim();

            const newCards =
                template.content.querySelectorAll(".listing-card");

            const count = newCards.length;

            grid.appendChild(template.content);
            nextPage++;
            hasMore = count === pageSize;

            if (hasMore) {
                resultsMessage.hidden = true;
                observer.observe(trigger);
            } else {
                showEndMessage();
            }
        } catch (error) {
            console.error("Error loading listings:", error);

            resultsMessage.textContent =
                "Unable to load more services. Please refresh to try again.";

            resultsMessage.hidden = false;
            hasMore = false;
        } finally {
            loading = false;
        }
    }, {
        rootMargin: "300px"
    });

    if (hasMore) {
        observer.observe(trigger);
    } else if (grid.querySelectorAll(".listing-card").length > 0) {
        showEndMessage();
    }
</script>

</body>
</html>
</c:if>
