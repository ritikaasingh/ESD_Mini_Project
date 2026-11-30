# Mini_esd — Academic ERP · Module 2.5 Course TimeTable

> **2.5 Course TimeTable:** Display the timetable of the selected domain (M.Tech CSE, iM.Tech ECE, etc).
> Also display the faculty associated with every course. On selection of a particular course display
> the list of enrolled students.

| Role      | What they can do                                                         |
|-----------|--------------------------------------------------------------------------|
| **USER**  | Pick a domain, see its weekly timetable + faculty, click a course to see enrolled students |
| **ADMIN** | Everything a USER can do **plus** add / remove class slots in the timetable |

Login is **Google OAuth**. The role comes from the `app_users` table (one Google account per role).

---

## Tech stack

| Layer    | Technology                                       |
|----------|--------------------------------------------------|
| Frontend | React 18 + Vite (plain `fetch`, no extra libs)   |
| Backend  | Spring Boot 3, Spring Data JPA, Spring Security OAuth2 Client, Bean Validation, Lombok |
| Database | MySQL 8                                          |

## Project structure

```
Mini_esd/
├── setup.cmd / start.cmd / stop.cmd  double-click to set up, start and stop (see "How to run")
├── scripts/                          the PowerShell code behind those three files
├── .tools/                           portable Java/Maven/Node/MySQL, created by setup.cmd (git-ignored)
│
├── database/                         SQL scripts (run in this order)
│   ├── create_academic_erp.sql       1. tables + primary/unique/check constraints
│   ├── alter_academic_erp.sql        2. foreign keys
│   ├── insert_academic_erp.sql       3. sample data (+ your 2 Google emails)
│   └── drop_academic_erp.sql         reset everything
│
├── backend/  (Spring Boot, port 8080)
│   └── src/main/java/com/esd/erp/
│       ├── controller/   REST endpoints. Receive the request, call the service.
│       ├── service/      Business logic + validation rules
│       ├── repository/   Database queries (Spring Data JPA)
│       ├── entity/       Java classes mapped to tables
│       ├── dto/          JSON shapes sent to / received from the frontend
│       ├── exception/    Custom exceptions + GlobalExceptionHandler (error → JSON)
│       ├── security/     GoogleUserService: Google email → ADMIN / USER
│       └── config/       SecurityConfig: who may call which URL
│
└── frontend/ (React, port 5173)
    └── src/
        ├── api.js              every backend call in one place
        ├── App.jsx             logged in? → TimetablePage : LoginPage
        ├── pages/              LoginPage, TimetablePage
        └── components/         TimetableGrid, CourseList, StudentList, AddSlotForm
```

### How one request flows

```
React (TimetablePage) → api.js → Vite proxy (5173 → 8080)
   → SecurityConfig (logged in? right role?)
   → TimetableController → TimetableService → Repository → MySQL
   ← Entity → DTO → JSON
   (any exception → GlobalExceptionHandler → JSON error with 400/403/404/409)
```

---

## Documents

- [docs/Project_Guide.pdf](docs/Project_Guide.pdf): how the project works in simple terms, setup, demo checklist and viva notes
- [docs/Database_Design.pdf](docs/Database_Design.pdf): Deliverable #2 (class diagram, OR mapping, database scripts)

---

## How to run this project (Windows)

You only need **Windows 10/11 and an internet connection**. You don't need to install anything yourself.
`setup.cmd` downloads *portable* copies of Java, Maven, Node.js and MySQL into a `.tools` folder
inside the project. Nothing is installed on Windows and your PATH is not changed.
To remove everything, delete the project folder.

### 1. Put in the login emails (before the first setup)

Open `database\insert_academic_erp.sql`. At the very bottom, replace `replace-with-admin@gmail.com` and
`replace-with-user@gmail.com` with **two real Gmail accounts**, one ADMIN and one USER.
Only these accounts can log in.

### 2. Run the setup (once)

Double-click **`setup.cmd`**. It downloads about 600 MB and takes 5–10 minutes the first time.
It then creates the database, compiles the backend and installs the frontend packages.
It is safe to run again.

### 3. Create a Google OAuth client (once)

At <https://console.cloud.google.com>, create a project and select it in the top bar. Then:

1. **☰ → APIs & Services → OAuth consent screen → Get started**
   - App name: `Academic ERP`, support email: your Gmail → **Next**
   - Audience: **External** → **Next** → contact email → **Next** → tick the agreement → **Create**
2. Left menu **Audience → Test users → + Add users**: add **both** Gmail accounts from step 1 → **Save**.
3. Left menu **Clients → + Create client** → type **Web application**
   - Authorized JavaScript origins: `http://localhost:5173`
   - Authorized redirect URIs: `http://localhost:5173/login/oauth2/code/google`
   - **Create**, then copy the **Client ID** and **Client secret** (also download the JSON, because the secret may not be shown again).
4. Open `backend\src\main\resources\secrets.properties` (created by setup) and paste them in:
   ```properties
   spring.security.oauth2.client.registration.google.client-id=<Client ID>
   spring.security.oauth2.client.registration.google.client-secret=<Client secret>
   ```
   This file is in `.gitignore`, so it is never committed. Google can take ~5 minutes to activate a new client.

> Running this on a friend's computer? They can use the **same** Client ID/secret, because it only
> works on `localhost`. Just add their Gmail accounts as *Test users* (step 3.2) and to step 1.

### 4. Start / stop

| Action | Do this |
|--------|---------|
| Start  | Double-click **`start.cmd`**. It starts MySQL, opens a BACKEND and a FRONTEND window, then opens <http://localhost:5173> |
| Stop   | Double-click **`stop.cmd`** |
| Reload the database (e.g. after changing the emails in step 1) | Run `stop.cmd`, then in a terminal: `.\setup.cmd -ResetDatabase` |

Always use port **5173** in the browser. Vite forwards `/api`, `/oauth2` and `/login/oauth2` to the
backend on 8080, so the login cookie works without any CORS setup.

The portable MySQL runs on port **3307** (user `root`, password `root`), so it never clashes with
a MySQL that is already installed. To look at the data in MySQL Workbench, connect to `127.0.0.1:3307`.

<details>
<summary><b>Running it without the scripts (your own Java / Maven / Node / MySQL)</b></summary>

Needs JDK 17+, Maven 3.9+, Node 18+ and MySQL 8 on PATH.

```powershell
# database (MySQL on 3306)
mysql -u root -p -e "source database/create_academic_erp.sql; source database/alter_academic_erp.sql; source database/insert_academic_erp.sql;"

# put your MySQL password + Google client id/secret in backend\src\main\resources\secrets.properties

cd backend;  mvn spring-boot:run      # terminal 1
cd frontend; npm install; npm run dev # terminal 2
```
In PowerShell use `source` as shown. `mysql ... < file.sql` only works in `cmd` and bash.
</details>

### Troubleshooting

| Problem | Fix |
|---------|-----|
| Google: `Error 401: invalid_client` | The Client ID in `secrets.properties` is still the placeholder or was copied wrongly (step 3.4). Restart with `stop.cmd` + `start.cmd` after fixing. |
| Google: `Error 400: redirect_uri_mismatch` | The redirect URI must be exactly `http://localhost:5173/login/oauth2/code/google`. |
| Google: *Access blocked / app has not completed verification* | Add the Gmail account as a **Test user** (step 3.2). |
| Login page says *not registered* | That Gmail isn't in the database. Fix step 1, then reload the database (see step 4). |
| `start.cmd`: *Port 8080/5173 is already in use* | The app is already running, or another program uses the port. Run `stop.cmd` and try again. |
| `setup.cmd`: *MySQL could not initialise* | Install the [Microsoft Visual C++ Redistributable (x64)](https://aka.ms/vs/17/release/vc_redist.x64.exe) and run `setup.cmd` again. |
| BACKEND window: `Communications link failure` | MySQL is not running. Run `stop.cmd`, then `start.cmd`. |
| Page loads but every request fails (502 / `ECONNREFUSED` in the FRONTEND window) | The backend is not running or still starting. Check the BACKEND window. |

---

## API

| Method | URL                                  | Who        | Returns |
|--------|--------------------------------------|------------|---------|
| GET    | `/api/me`                            | logged in  | name, email, role |
| GET    | `/api/domains`                       | logged in  | domain drop-down |
| GET    | `/api/domains/{domainId}/timetable`  | logged in  | courses + faculty + weekly slots |
| GET    | `/api/courses/{courseId}/students`   | logged in  | enrolled students |
| POST   | `/api/courses/{courseId}/schedule`   | **ADMIN**  | adds a class slot (201) |
| DELETE | `/api/schedule/{scheduleId}`         | **ADMIN**  | removes a class slot (204) |
| POST   | `/api/logout`                        | logged in  | logs out |

Error responses always look like:
```json
{ "status": 409, "message": "Room R101 is already booked on MONDAY from 09:00 to 10:30 for CS501", "details": [], "timestamp": "..." }
```

---

## Demo checklist

**Normal flow**
1. Sign in with the USER account → badge shows `USER`, no "Add a class" form.
2. Select *M.Tech CSE* → timetable and course/faculty table appear.
3. Click *CS503* → enrolled students are listed.
4. Log out, sign in with the ADMIN account → badge `ADMIN`, the add form and *Remove* buttons appear.
5. Add *CS503, Saturday 10:00–11:00, R401* → a Saturday column appears.

**Exception flow**
| Try this | Result |
|----------|--------|
| Sign in with a Google account that is not in `app_users` | Login page shows "not registered" |
| Admin: end time before start time | 400 "Start time must be before end time" |
| Admin: Monday 09:30–10:00 in room R101 | 409 "Room R101 is already booked…" |
| Admin: blank room | 400 "Validation failed • room: Room is required" |
| USER calls `POST /api/courses/1/schedule` (e.g. from the browser console) | 403 "Only an admin can perform this action" |
| Open `/api/domains/999/timetable` | 404 "Domain with id 999 not found" |
| Open `/api/domains/abc/timetable` | 400 "Invalid value 'abc' for 'domainId'" |
| Not logged in, open `/api/domains` | 401 |

---

## Where to change what (viva cheat sheet)

| I want to…                                   | Change these files |
|----------------------------------------------|--------------------|
| Add a column (e.g. `building` on a slot)     | `alter_academic_erp.sql` → `entity/CourseSchedule.java` → `dto/TimetableSlotDto.java` (+ `CreateSlotRequest` if admins enter it) → `components/TimetableGrid.jsx` / `AddSlotForm.jsx` |
| Add a new endpoint                           | `controller/TimetableController.java` → `service/TimetableService.java` → repository (if a new query is needed) → `frontend/src/api.js` → a component |
| Add a new business rule (e.g. faculty clash) | `service/TimetableService.addSlot()` + a query in `repository/CourseScheduleRepository.java` |
| Change who can do what                       | `config/SecurityConfig.java` |
| Add a new admin / user                       | `INSERT INTO app_users ...` (no code change) |
| Add a new role (e.g. FACULTY)                | `entity/Role.java`, `ck_app_users_role` in SQL, `SecurityConfig.java` |
| Change an error message / status             | `exception/` classes + `GlobalExceptionHandler.java` |
| Change the look                              | `frontend/src/styles.css` |
