# Local Services Marketplace — Setup

## Requirements

- JDK 21
- Apache Maven
- Apache Tomcat 9
- MySQL 8
- Mailpit for local email testing

## Database setup

1. Start MySQL.
2. Open `src/main/resources/db/database_setup.sql` in MySQL Workbench.
3. Execute the entire script.

The base script creates `local_services_marketplace` and the application
tables without deleting existing data.

On application startup, `DatabaseInitializer` runs the base setup,
`db/email_verification.sql`, and the demonstration seed scripts.

The email verification migration adds:

- `users.email_verified`, defaulting to false.
- `email_verification_tokens`, containing token hashes and expiry times.

The verification migration can also be executed manually in MySQL
Workbench after the base setup script.

Existing accounts receive an unverified status when the column is first
added. Use the resend verification page to verify those accounts.

## Database connection

The shared source uses the MySQL username `marketplace`.

Configure that MySQL account with the permissions required to create and
update the application schema, or adjust the username for your local
environment in both:

- `src/main/java/com/marketplace/util/DatabaseConnection.java`
- `src/main/java/com/marketplace/config/DatabaseInitializer.java`

Keep local username changes out of shared commits.

`DatabaseConnection` connects to:

```text
jdbc:mysql://localhost:3306/local_services_marketplace
```

`DatabaseInitializer` connects to:

```text
jdbc:mysql://localhost:3306/
```

Set `MARKETPLACE_DB_PASSWORD` to the password for the configured MySQL
account. Do not put passwords in source code.

If your MySQL host or port differs, update both connection URLs.

## Mailpit

Mailpit captures verification, password reset, and service request
notification emails locally. It does not deliver them to external inboxes.

No email account or SMTP credentials are required with the default local
Mailpit configuration.

### Windows

1. Download the Windows archive from:
   https://github.com/axllent/mailpit/releases
2. Extract it.
3. Run `mailpit.exe`.
4. Keep Mailpit running while testing email features.

### Linux

Install Mailpit using:
https://mailpit.axllent.org/docs/install/

Start it with:

```shell
mailpit
```

### Default addresses

- SMTP: `127.0.0.1:1025`
- Web inbox: http://localhost:8025
- Sender: `no-reply@marketplace.test`
- Application base URL: `http://localhost:8080/local-services-marketplace`

If you use a different application address, set `MARKETPLACE_BASE_URL`
in Tomcat's environment so emailed links point to the correct location.

## Running through Eclipse

1. Import using File > Import > Maven > Existing Maven Projects.
2. Use JDK 21.
3. Under Project Properties > Project Facets, configure:
   - Java 21
   - Dynamic Web Module 4.0
4. Use `src/main/webapp` as the web content directory.
5. Set the context root to `local-services-marketplace`.
6. Under Deployment Assembly, ensure Maven Dependencies maps to
   `/WEB-INF/lib`.
7. In Servers, double-click the Tomcat 9 server.
8. Open its launch configuration and select Environment.
9. Add `MARKETPLACE_DB_PASSWORD`.
10. Add `MARKETPLACE_BASE_URL` if the default application URL differs.
11. Add the project to Tomcat using Add and Remove.
12. Start Mailpit and MySQL, then start or restart Tomcat.

## Building and deploying a WAR

From the repository directory, run:

```shell
mvn clean verify
```

The WAR is generated at:

```text
target/local-services-marketplace.war
```

Copy it into Tomcat's `webapps` directory.

Set `MARKETPLACE_DB_PASSWORD` in the environment of the process that
starts Tomcat, then restart Tomcat.

Eclipse launch variables apply only when Tomcat starts through that
Eclipse launch configuration.

Keep MySQL and Mailpit running.

## Pages

With Tomcat running on port 8080:

- Marketplace:
  http://localhost:8080/local-services-marketplace/
- Registration:
  http://localhost:8080/local-services-marketplace/register
- Login:
  http://localhost:8080/local-services-marketplace/login
- Resend verification:
  http://localhost:8080/local-services-marketplace/resend-verification
- Forgot password:
  http://localhost:8080/local-services-marketplace/forgot-password
- Account:
  http://localhost:8080/local-services-marketplace/account
- Mailpit inbox:
  http://localhost:8025

## Account verification workflow

1. Register a new account.
2. Open Mailpit and find the verification email for that account.
3. Follow its verification link within 30 minutes.
4. Return to login and enter the account's credentials.

Unverified accounts cannot log in, even with the correct password.

Verification links are single use. Expired, malformed, and previously
used links are rejected.

Requesting a replacement link invalidates the previous link. Always use
the newest verification email.

The resend page returns a generic confirmation to avoid revealing
whether an email address belongs to an account.

Repeated resend submissions in the same session have a one-minute
cooldown.

If registration succeeds but email delivery fails, keep the account and
request a new verification email after restoring Mailpit.

## Password recovery

1. Open the forgot password page.
2. Enter the account's email address.
3. Open the password reset email in Mailpit.
4. Follow the link and enter a new password.

Resetting a password does not verify an account. An unverified account
must still complete email verification before login.

## Verification performed

Local validation for the email verification contribution included:

- `mvn clean verify`: 23 tests passed with no failures or errors.
- Registration and verification email generation.
- Rejection of login before verification.
- Successful verification and subsequent login.
- Rejection of reused, malformed, and expired verification links.
- Replacement emails invalidating previous verification links.
- One-minute resend cooldown within the same session.
- Password reset preserving the verification requirement.
- Verified account login in Microsoft Edge and Google Chrome.

These checks cover the email verification contribution. Other project
features require their own integration and submission checks.