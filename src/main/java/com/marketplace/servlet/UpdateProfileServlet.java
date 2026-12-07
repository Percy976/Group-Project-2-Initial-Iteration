
package com.marketplace.servlet;

import com.marketplace.service.UserProfileService;
import com.marketplace.model.User;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

import java.io.IOException;
import java.sql.SQLException;

/**
 * Processes changes to a user’s account profile.
 */
@WebServlet("/account/update")
public class UpdateProfileServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;

    private final UserProfileService service = new UserProfileService();

    /**
     * Handles HTTP POST requests for this servlet.
     * @param request the HTTP request
     * @param response the response
     * @throws ServletException if the servlet cannot complete the request
     * @throws IOException if an I/O operation fails
     */
    @Override
    protected void doPost(HttpServletRequest request,
                          HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");
        response.setHeader("Cache-Control", "no-store");

        // 1. Verify the user is logged in.
        HttpSession session = request.getSession(false);

        if (session == null
                || !(session.getAttribute("user") instanceof User)) {

            response.sendRedirect(request.getContextPath() + "/login");
            return;
        }

        // 2. Verify the CSRF token.
        String submittedToken = request.getParameter("csrfToken");
        Object expectedToken = session.getAttribute("csrfToken");

        if (submittedToken == null
                || !submittedToken.equals(expectedToken)) {

            response.sendError(
                    HttpServletResponse.SC_FORBIDDEN,
                    "Invalid or expired form."
            );
            return;
        }

        User currentUser = (User) session.getAttribute("user");
        try {
            UserProfileService.Result result = service.update(currentUser.getUserId(),
                    request.getParameter("firstName"), request.getParameter("lastName"),
                    request.getParameter("email"), request.getParameter("phone"),
                    request.getParameter("bio"));
            switch (result.status()) {
                case INVALID -> response.sendError(400, "Invalid profile information.");
                case EMAIL_IN_USE -> response.sendError(409, "Email address is already in use.");
                case NOT_FOUND -> response.sendError(404, "Account not found.");
                case UPDATED -> {
                    session.setAttribute("user", result.user());
                    response.sendRedirect(request.getContextPath() + "/account?updated=1");
                }
            }
        } catch (SQLException e) {
            getServletContext().log("Profile update failed", e);
            throw new ServletException("Unable to update account information.", e);
        }
    }
}
