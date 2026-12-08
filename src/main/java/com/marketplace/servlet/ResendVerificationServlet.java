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

import com.marketplace.service.EmailVerificationService;

import jakarta.mail.MessagingException;

/**
 * Displays and processes requests for another verification email.
 */
@WebServlet("/resend-verification")
public class ResendVerificationServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;

    private static final long RESEND_DELAY_MS = 60_000L;

    private final EmailVerificationService verificationService =
            new EmailVerificationService();

    @Override
    protected void doGet(
            HttpServletRequest request,
            HttpServletResponse response)
            throws ServletException, IOException {

        response.setHeader("Cache-Control", "no-store");

        HttpSession session = request.getSession();

        if (session.getAttribute("csrfToken") == null) {
            session.setAttribute(
                    "csrfToken", UUID.randomUUID().toString());
        }

        showForm(request, response);
    }

    @Override
    protected void doPost(
            HttpServletRequest request,
            HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");
        response.setHeader("Cache-Control", "no-store");

        HttpSession session = request.getSession(false);

        String submittedToken = request.getParameter("csrfToken");
        Object expectedToken = session == null
                ? null : session.getAttribute("csrfToken");

        if (submittedToken == null
                || !submittedToken.equals(expectedToken)) {

            response.sendError(
                    HttpServletResponse.SC_FORBIDDEN,
                    "Your form expired. Reload this page.");
            return;
        }

        // Limit repeated submissions from the same browser session.
        synchronized (session) {
            long now = System.currentTimeMillis();

            Object previous =
                    session.getAttribute("verificationResendAt");

            if (previous instanceof Long
                    && now - (Long) previous < RESEND_DELAY_MS) {

                request.setAttribute(
                        "error",
                        "Please wait one minute before requesting "
                                + "another verification email.");

                showForm(request, response);
                return;
            }

            session.setAttribute("verificationResendAt", now);
        }

        try {
            verificationService.resendVerification(
                    request.getParameter("email"));

            // Same response for unknown, verified, and unverified accounts.
            response.sendRedirect(
                    request.getContextPath()
                            + "/resend-verification?sent=1");

        } catch (SQLException | MessagingException
                | IllegalStateException e) {

            getServletContext().log(
                    "Verification email request could not be completed.",
                    e);

            response.setStatus(
                    HttpServletResponse.SC_SERVICE_UNAVAILABLE);

            request.setAttribute(
                    "error",
                    "Verification email is temporarily unavailable. "
                            + "Please try again later.");

            showForm(request, response);
        }
    }

    private void showForm(
            HttpServletRequest request,
            HttpServletResponse response)
            throws ServletException, IOException {

        request.getRequestDispatcher(
                "/WEB-INF/views/resend-verification.jsp")
                .forward(request, response);
    }
}