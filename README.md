# CodeType

## Start the backend

With no active Spring profile, CodeType uses the `demo` profile. Flyway creates the tables and loads practice exercises into an in-memory H2 database. **Restarting the backend clears demo accounts and results.** Use test credentials only.

Choose one startup method. Both use port 8080.

- **IntelliJ IDEA** — Open `backend/pom.xml` as a Maven project, select JDK 21 and reload Maven. Leave Active Profiles empty and run the main method in [CodeType.java](backend/src/main/java/com/codetype/CodeType.java).
- **PowerShell** — Use JDK 21 and Maven 3.9. Run the following from the repository root. Adjust the JDK path if yours differs.

```powershell
$env:JAVA_HOME="$HOME\.jdks\temurin-21.0.13.1"
Set-Location backend
mvn spring-boot:run
```

## Check the backend in a browser

Once the console shows `Started CodeType`, open any of these links. They work without signing in or starting the frontend.

| Endpoint | Expected JSON in a fresh demo |
| --- | --- |
| [Languages](http://127.0.0.1:8080/api/v1/languages) | 7 programming languages |
| [All exercises](http://127.0.0.1:8080/api/v1/contents) | 14 exercises |
| [Java exercises](http://127.0.0.1:8080/api/v1/contents?language=java) | A Java snippet and function |
| [Python exercises](http://127.0.0.1:8080/api/v1/contents?language=python) | A Python snippet and function |

If Flyway reports `Connection to localhost:5432 refused`, Spring is trying to reach PostgreSQL. For the demo, clear any active profile in IntelliJ and remove any `SPRING_PROFILES_ACTIVE` override, then restart. For persistent storage, follow the [PostgreSQL setup](#postgresql).

## Start the typing website

Keep the backend running. With Node.js 24 installed, open a second PowerShell terminal at the repository root and run

```powershell
Set-Location frontend   
npm.cmd ci
npm.cmd run dev
```

Open http://127.0.0.1:5173 with a physical keyboard. Choose a language and exercise. Type spaces individually and use Enter for line breaks. Phone mode separates the reference from the input on the same screen. Sign in before beginning to save scores. Reloading the page returns the interface to guest mode.

## PostgreSQL

Stop the demo. Set DB_PASSWORD and JWT_SECRET in the shell environment using independent random secrets of at least 32 bytes. Keep these stable for later restarts. For local HTTP only set SECURE_COOKIE=false. Run from the root with JDK 21 active.

```powershell
docker compose up -d --wait
Set-Location backend
mvn spring-boot:run "-Dspring-boot.run.profiles=postgres"
```

Flyway creates the schema and seeds the library. The database defaults to codetype on localhost port 5432. DB_URL and DB_USER override the JDBC URL and username. Use the Vite proxy for development. Serve the UI and /api on one HTTPS origin for deployment.

## Assessment protocol

All endpoints use /api/v1. GET /contents supports language, contentType and difficulty. POST /assessments accepts contentId and mode (NORMAL or PHONE). Send the returned guestToken in X-Guest-Token or use the account bearer token throughout. POST /assessments/{id}/start on the first printable character or Enter. POST /assessments/{id}/complete with an attempts string containing every typed character, including mistakes. POST /assessments/{id}/abandon closes an unfinished test.

IDE mode is the default. Enter follows the reference indentation. Shift+Enter starts at column one, then Tab fills the indentation. Type the matching closer, press Tab, or type the following expected character to move past a paired closer. Strict mode requires every character. Ctrl+Enter or Cmd+Enter restarts from the editor. Escape releases keyboard focus.

The Vite proxy defaults to port 8080. If running a second demo, set CODETYPE_API_PORT in frontend/.env to its port. Remove the override when returning to the default backend.

The server replays strict matching against immutable ASCII exercises. The attempts string includes inserted characters. The optional automatic array lists sorted, zero-based reference positions of assisted indentation spaces and paired closers. These advance progress but are excluded from speed and accuracy calculations. Errors leave the cursor in place. Completion requires matching the entire reference within one hour. WPM is matched characters divided by five and elapsed minutes. Raw WPM uses all attempts. CPM is five times raw WPM. Accuracy is the percentage of attempts matched. Live rates use the browser clock and final rates use server elapsed time, so network timing can affect results. Scores are for practice and submissions can be scripted.

POST /auth/register accepts username, email and password. POST /auth/login accepts email and password. Both issue a 15-minute bearer token and a 14-day HttpOnly refresh cookie. POST /auth/refresh and /auth/logout require X-CodeType set to 1. Logout revokes the refresh cookie. Access tokens remain valid until expiry. GET /users/me/assessments returns up to 100 recent completed results.

## Verification

Run mvn test in backend for MockMvc integration tests with Flyway and H2. Run npm.cmd run build in frontend for type checking and bundling. Before public deployment test on PostgreSQL, add rate limits and expired session cleanup, and run browser tests.

