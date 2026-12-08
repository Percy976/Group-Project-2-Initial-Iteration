package com.marketplace.servlet;

import java.io.IOException;
import java.sql.SQLException;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

import com.marketplace.service.EmailVerificationService;

/**
 * Processes email verification links without logging the user in.
 */
@WebServlet("/verify-email")
public class VerifyEmailServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;

    private final EmailVerificationService verificationService =
            new EmailVerificationService();

    @Override
    protected void doGet(
            HttpServletRequest request,
            HttpServletResponse response)
            throws ServletException, IOException {

        response.setHeader("Cache-Control", "no-store");
        response.setHeader("Referrer-Policy", "no-referrer");

        try {
            boolean verified = verificationService.verify(
                    request.getParameter("token"));

            // Remove the token from the address bar after processing.
            response.sendRedirect(
                    request.getContextPath()
                            + "/login?verification="
                            + (verified ? "success" : "invalid"));

        } catch (SQLException e) {
            // Do not log the raw verification token.
            getServletContext().log(
                    "Email verification database operation failed.", e);

            response.sendRedirect(
                    request.getContextPath()
                            + "/login?verification=unavailable");
        }
    }
}