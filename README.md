# CodeType

CodeType is a code typing practice app built with React, TypeScript and Spring Boot. Practice against a timer or finish a code target, review your mistakes and track your results over time.

## Try your first saved test

1. Start the [backend](#start-the-backend) and [frontend](#start-the-typing-website) in separate terminals.
2. Choose **Sign In → Register**. The eye button shows or hides the password on both forms. Passwords start hidden.
3. Choose **Timed → 15s** and type the highlighted code. The first attempt starts the timer.
4. Wait for **Saved to history**, then open **History** next to your username. Choose **Close** or press **Escape** to return to practice.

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
| [All exercises](http://127.0.0.1:8080/api/v1/contents) | 42 active exercises |
| [Java exercises](http://127.0.0.1:8080/api/v1/contents?language=java) | Three Java programs and three functions |
| [Python exercises](http://127.0.0.1:8080/api/v1/contents?language=python) | Three Python programs and three functions |

If Flyway reports `Connection to localhost:5432 refused`, Spring is trying to reach PostgreSQL. For the demo, clear any active profile in IntelliJ and remove any `SPRING_PROFILES_ACTIVE` override, then restart. For persistent storage, follow the [PostgreSQL setup](#postgresql).

## Start the typing website

Keep the backend running. With Node.js 24 installed, open a second PowerShell terminal at the repository root and run

```powershell
Set-Location frontend
npm.cmd ci
npm.cmd run dev
```

Open the URL printed by Vite, usually [http://127.0.0.1:5173](http://127.0.0.1:5173). Vite forwards API requests to Spring Boot on port 8080 by default. If you deliberately run the API on another port, set `CODETYPE_API_PORT` in `frontend/.env` to match and restart Vite. A value set in the terminal takes precedence over the file.

## Practice modes

Choose a language in the explorer, then select **Snippet** or **Function**. Use **Next** to change exercises. The Easy, Medium and Hard selector has been removed. Difficulty remains available as a catalog API filter for existing clients.

| Mode | Choices | When the session ends |
| --- | --- | --- |
| **Timed** | 15, 30, 60 or 120 seconds | The countdown reaches zero |
| **Code** | First 10, 25 or 50 lines, or Full | You match the selected target |

New sessions default to a 30-second Java function. The first typing attempt starts the clock, even if the character is wrong. Focusing the editor does not start it. Switching tabs does not pause it.

**Snippet** provides complete runnable programs with sample data and output. SQL snippets use self-contained queries. **Function** provides standalone functions, including PostgreSQL functions for SQL practice.

The algorithm catalog covers prefix sums, knapsack, breadth-first search, palindrome partitioning, sliding windows and union-find. SQL exercises use recursive queries, window functions and PostgreSQL functions for edit distance, increasing subsequences and coin change.

Each language has three exercises per type. Full snippets contain at least 120 lines and functions contain at least 50 lines. Practice targets omit comments. Restart, Next and starting again from results cycle through the three matching exercises in order. In a timed test, finishing a target moves to the next one without resetting the timer, graph or accuracy counters.

**Code** shows elapsed time and the actual target length. Line counts longer than the exercise are disabled. For a quick test, start with the default Java function, choose **Code**, then **10** and complete the first ten lines.

### Editor and shortcuts

IDE mode includes syntax highlighting, paired closers and automatic indentation. Strict mode requires every character. Phone mode separates the reference and input on the same screen. Focus mode hides the exercise navigation.

| Key | Action |
| --- | --- |
| Enter | Start a new line and follow the reference indentation in IDE mode |
| Shift+Enter | Start at column one so you can type the indentation yourself |
| Tab | Fill indentation or skip a pending paired closer in IDE mode |
| Backspace or Delete | Clear the error highlight while keeping matched code |
| Escape | Release keyboard focus from the editor |
| Ctrl+Enter or Cmd+Enter | Start the next matching exercise with the same settings |

Restarting clears the current timer, samples and counters. The editor asks before discarding an active attempt. Saved results are preserved.

## Results and history

When time expires or you finish the target, the editor switches to a responsive dashboard. WPM and accuracy appear beside the graph on desktop and above it on narrow screens. The summary shows test type, language, raw WPM, character counts, consistency, elapsed time and completed lines.

- **Speed graph** shows cumulative WPM in gold, interval raw WPM in gray and errors as red crosses on the right axis. Hover over the graph for interval details or expand **Interval data** for a keyboard-accessible table.
- **Error review** shows expected and typed characters, exercise number, line and column, common mistakes, corrected and unresolved errors, assisted characters and deletes.
- **Actions** let you start a new attempt on the next matching target, return to practice or copy a plain-text summary. Hover over an icon for its label.

Guests see results immediately in the browser. Sign in before starting to save results automatically. If a save fails, the dashboard stays visible and **Retry save** resubmits the same session ID. Reloading the page returns the interface to guest mode.

### Account dashboard

Open **History** to see your account dashboard. The profile shows when you joined, tests started and completed, time spent typing and your current streak. Each 1,000 correct manual characters earns a level. A streak counts consecutive local practice days ending today or yesterday.

| View | What it shows |
| --- | --- |
| Personal bests | Highest WPM and the accuracy from that test for each timed and code target |
| 15-second leaderboard | Each account's best across languages and modes. Ties share a rank. Scores are self-reported. |
| Activity calendar | Completed tests per day. Choose 13 weeks, 26 weeks or the last 12 months. |
| Performance | Speed, accuracy, personal records and rolling WPM averages for up to 10 or 100 tests |
| Speed distribution | Completed tests grouped into 10-WPM ranges |
| Daily practice | Typing time and average WPM for each active day |
| Test history | Individual results with exercise, target, speed, accuracy, consistency and duration |

Filters apply to the charts and test table. Current settings matches language, exercise type, target and phone layout. Save as preset remembers one filter combination per username in the current browser.

### Scoring

| Metric | Calculation |
| --- | --- |
| WPM | Correct manual target characters multiplied by 12, divided by elapsed seconds |
| Raw WPM | All manual attempts multiplied by 12, divided by elapsed seconds |
| Accuracy | Correct manual attempts divided by all manual attempts, as a percentage |
| Consistency | 100 times the greater of zero and one minus the duration-weighted standard deviation of interval raw WPM divided by its weighted mean |
| Characters | Correct / incorrect / extra / missed positions remaining in the text |

The editor rejects wrong characters immediately. They remain in the attempt history even after correction, so incorrect, extra and missed positions can all be zero despite errors. Untouched code at the deadline incurs no penalty. Assisted indentation and paired closers advance progress without earning typing credit. Paste is blocked.

The browser uses a monotonic clock and records one-second intervals, including idle seconds and a final partial interval when needed. An input exactly on an interval boundary belongs to the ending interval. Timed input closes at the deadline. Zero elapsed time yields zero speed. Consistency displays **N/A** with fewer than two samples or zero average speed.

## PostgreSQL

Stop the demo. Set DB_PASSWORD and JWT_SECRET in the shell environment using independent random secrets of at least 32 bytes. Keep these stable for later restarts. For local HTTP only set SECURE_COOKIE=false. Run from the root with JDK 21 active.

```powershell
docker compose up -d --wait
Set-Location backend
mvn spring-boot:run "-Dspring-boot.run.profiles=postgres"
```

Flyway creates the schema and seeds the library. The database defaults to codetype on localhost port 5432. DB_URL and DB_USER override the JDBC URL and username. Use the Vite proxy for development. Serve the UI and /api on one HTTPS origin for deployment.

### Database updates

Flyway applies migrations automatically at backend startup. [V4](backend/src/main/resources/db/migration/V4__session_analytics.sql) adds a nullable telemetry column and the long Java exercise. [V5](backend/src/main/resources/db/migration/V5__long_functions.sql) adds the other six long exercises. [V6](backend/src/main/resources/db/migration/V6__practice_starts.sql) tracks signed-in starts. [V7](backend/src/main/resources/db/migration/V7__expanded_practice.sql) archives shorter exercises and expands the active catalog. [V9](backend/src/main/resources/db/migration/V9__algorithm_practice.sql) adds the algorithm catalog without reusing historical IDs. Use `includeArchived=true` to resolve older history entries. Earlier saved tests count toward starts, but previously discarded browser attempts cannot be recovered.

## Assessment API

All paths below are relative to `/api/v1`.

| Endpoint | Purpose |
| --- | --- |
| `GET /contents` | Filter by `language`, `contentType` or `difficulty`. The `longFunction` flag identifies functions with at least 50 lines. |
| `POST /users/me/assessments` | Save an authenticated session with its ID, settings, ordered completed exercise IDs, elapsed time and aggregate interval counts. |
| `GET /users/me/assessments` | Return up to 100 recent completed results for the signed-in user. |
| `POST /users/me/starts/{id}` | Record the first input once per account and session ID. |
| `GET /users/me/dashboard` | Return the user's join date, start count, 15-second ranking and all completed result summaries. |

The server validates target progress, allowed settings, counts and interval ordering, then recomputes scores. Identical retries for the same account and session ID create one record. Save limits include one hour, 100,000 attempts and 5,000 completed targets. Detailed mistake characters stay in the browser. Scores are self-reported practice data.

### Authentication

POST /auth/register accepts username, email and password. POST /auth/login accepts email and password. Both issue a 15-minute bearer token and a 14-day HttpOnly refresh cookie. POST /auth/refresh and /auth/logout require X-CodeType set to 1. Logout revokes the refresh cookie. Access tokens remain valid until expiry.

### Legacy assessment clients

POST /assessments accepts contentId and mode (NORMAL or PHONE). Send the returned guestToken in X-Guest-Token or use the account bearer token throughout. POST /assessments/{id}/start on the first printable character or Enter. POST /assessments/{id}/complete with an attempts string containing every typed character, including mistakes. POST /assessments/{id}/abandon closes an unfinished test.

For legacy submissions, the server replays strict matching against immutable ASCII exercises. The attempts string includes inserted characters. The optional automatic array lists sorted, zero-based reference positions of assisted indentation spaces and paired closers. These advance progress but are excluded from speed and accuracy calculations. Errors leave the cursor in place. Completion requires matching the entire reference within one hour. WPM is matched characters divided by five and elapsed minutes. Raw WPM uses all attempts. CPM is five times raw WPM. Accuracy is the percentage of attempts matched. Live rates use the browser clock and final rates use server elapsed time, so network timing can affect results. Scores are for practice and submissions can be scripted.

## Verification

Run these commands from the repository root with JDK 21, Maven 3.9 and Node.js 24 available.

```powershell
node --test frontend/typing.test.mjs
npm.cmd --prefix frontend run build
mvn -f backend/pom.xml test
```

The frontend tests cover scoring, automatic edits, corrections, timing, interval boundaries and target lengths. The build runs TypeScript checks and Vite. Backend tests use MockMvc, Flyway and H2 to check authentication, assessment validation and duplicate saves.

For the optional Chromium test, start a fresh demo API and Vite. Set the URL to your Vite origin. If `playwright-core` is installed outside the project, set `PLAYWRIGHT_PATH` to its module directory. A matching Chromium installation is required.

```powershell
$env:CODETYPE_TEST_URL="http://127.0.0.1:5173"
node frontend/browser-test.cjs
```

The browser test creates a temporary demo account and checks the long exercise catalog, narrow-screen results, Ctrl+Enter after both modes, failed-save recovery, dashboard totals, ranking, filters and saved presets.

Before public deployment, test on PostgreSQL and add rate limits and expired session cleanup.
