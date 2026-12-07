package com.marketplace.servlet;

import java.io.IOException;
import java.sql.SQLException;
import java.util.UUID;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

import com.marketplace.dao.JdbcServiceRequestDAO;
import com.marketplace.model.User;
import com.marketplace.service.EmailService;
import com.marketplace.service.ServiceRequestService;
import com.marketplace.service.request.ServiceRequestAuditObserver;
import com.marketplace.service.request.ServiceRequestEmailObserver;
import com.marketplace.service.request.ServiceRequestEventPublisher;
import com.marketplace.service.request.ServiceRequestStatusEvent;

/**
 * Handles customer requests and provider responses.
 */
@WebServlet("/requests")
public class ServiceRequestServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;

    private final JdbcServiceRequestDAO dao =
            new JdbcServiceRequestDAO();

    private final ServiceRequestService service =
            new ServiceRequestService();

    private final ServiceRequestEventPublisher eventPublisher =
            new ServiceRequestEventPublisher();

    /**
     * Handles HTTP GET requests for this servlet.
     * @param request the HTTP request
     * @param response the HTTP response
     * @throws ServletException if the servlet cannot complete the request
     * @throws IOException if an I/O operation fails
     */
    @Override
    protected void doGet(HttpServletRequest request,
                         HttpServletResponse response)
            throws ServletException, IOException {

        response.setHeader("Cache-Control", "no-store");

        User user = loggedInUser(request);

        if (user == null) {
            response.sendRedirect(request.getContextPath() + "/login");
            return;
        }

        HttpSession session = request.getSession();

        if (!(session.getAttribute("csrfToken") instanceof String)) {
            session.setAttribute(
                    "csrfToken", UUID.randomUUID().toString());
        }

        try {
            request.setAttribute(
                    "sentRequests",
                    dao.findByCustomer(user.getUserId()));

            request.setAttribute(
                    "receivedRequests",
                    dao.findByProvider(user.getUserId()));

            request.getRequestDispatcher(
                            "/WEB-INF/views/service-requests.jsp")
                    .forward(request, response);

        } catch (SQLException e) {
            throw new ServletException(
                    "Could not load service requests.", e);
        }
    }

    /**
     * Handles HTTP POST requests for this servlet.
     * @param request the HTTP request
     * @param response the HTTP response
     * @throws ServletException if the servlet cannot complete the request
     * @throws IOException if an I/O operation fails
     */
    @Override
    protected void doPost(HttpServletRequest request,
                          HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");
        response.setHeader("Cache-Control", "no-store");

        User user = loggedInUser(request);

        if (user == null) {
            response.sendRedirect(request.getContextPath() + "/login");
            return;
        }

        HttpSession session = request.getSession(false);

        String submittedToken = request.getParameter("csrfToken");
        Object expectedToken = session.getAttribute("csrfToken");

        if (!(expectedToken instanceof String)
                || submittedToken == null
                || !submittedToken.equals(expectedToken)) {

            response.sendError(403, "Invalid form token.");
            return;
        }

        String action = request.getParameter("action");

        try {
            if ("create".equals(action)) {
                createRequest(request, response, user);
                return;
            }

            if (!service.isStatusAction(action)) {
                response.sendError(400, "Invalid action.");
                return;
            }

            int requestId = parseId(request.getParameter("requestId"));

            String providerResponse =
                    request.getParameter("providerResponse");

            JdbcServiceRequestDAO.NotificationDetails notificationDetails =
                    dao.findNotificationDetails(
                            requestId, user.getUserId(), action);

            boolean updated = service.updateStatus(
                    requestId,
                    user.getUserId(),
                    action,
                    providerResponse);

            if (updated) {
                String previousStatus;
                String newStatus;

                switch (action) {
                    case "accept":
                        previousStatus = "PENDING";
                        newStatus = "ACCEPTED";
                        break;

                    case "decline":
                        previousStatus = "PENDING";
                        newStatus = "DECLINED";
                        break;

                    case "complete":
                        previousStatus = "ACCEPTED";
                        newStatus = "COMPLETED";
                        break;

                    case "cancel":
                        previousStatus = "PENDING";
                        newStatus = "CANCELLED";
                        break;

                    default:
                        throw new IllegalArgumentException("Invalid action");
                }

                ServiceRequestStatusEvent event =
                new ServiceRequestStatusEvent(
                        requestId,
                        previousStatus,
                        newStatus,
                        notificationDetails == null
                                ? null : notificationDetails.getRecipientEmail(),
                        notificationDetails == null
                                ? null : notificationDetails.getListingTitle());

                eventPublisher.notifyObservers(event);
            }

            redirect(request, response,
                    updated ? "updated" : "notallowed");

        } catch (IllegalArgumentException e) {
            redirect(request, response, "invalid");

        } catch (SQLException e) {
            throw new ServletException(
                    "Could not process service request.", e);
        }
    }

    @Override
    public void init() throws ServletException {
        eventPublisher.addObserver(new ServiceRequestAuditObserver());
        eventPublisher.addObserver(
                new ServiceRequestEmailObserver(new EmailService()));
    }

    /**
     * Submits a request for an available service listing.
     * @param request the HTTP request
     * @param response the HTTP response
     * @param user the authenticated user
     * @throws IOException if an I/O operation fails
     * @throws SQLException if the database operation fails
     */
    private void createRequest(HttpServletRequest request,
                               HttpServletResponse response,
                               User user)
            throws IOException, SQLException {

        int listingId = parseId(request.getParameter("listingId"));

        String message = request.getParameter("message");

        boolean created;

        try {
            created = service.create(
                    listingId, user.getUserId(), message);

        } catch (IllegalArgumentException e) {
            response.sendRedirect(
                    request.getContextPath()
                            + "/listing?id=" + listingId
                            + "&requestError=invalid");
            return;
        }

        if (created) {
            redirect(request, response, "created");
        } else {
            response.sendRedirect(
                    request.getContextPath()
                            + "/listing?id=" + listingId
                            + "&requestError=notallowed");
        }
    }

    /**
     * Parses a numeric identifier from an HTTP parameter.
     * @param value the supplied value
     * @return the parsed identifier
     */
    private int parseId(String value) {
        try {
            int id = Integer.parseInt(value);

            if (id > 0) {
                return id;
            }
        } catch (NumberFormatException ignored) {
        }

        throw new IllegalArgumentException("Invalid ID");
    }

    /**
     * Returns the user stored in the current session.
     * @param request the HTTP request
     * @return the authenticated user, or null
     */
    private User loggedInUser(HttpServletRequest request) {
        HttpSession session = request.getSession(false);

        if (session == null) {
            return null;
        }

        Object user = session.getAttribute("user");

        return user instanceof User ? (User) user : null;
    }

    /**
     * Redirects the browser to the appropriate application route.
     * @param request the HTTP request
     * @param response the HTTP response
     * @param result the result
     * @throws IOException if an I/O operation fails
     */
    private void redirect(HttpServletRequest request,
                          HttpServletResponse response,
                          String result) throws IOException {

        response.sendRedirect(
                request.getContextPath()
                        + "/requests?result=" + result);
    }
}
