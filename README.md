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

## Setup (one time)

**Install:** Java 17+, Maven (or IntelliJ IDEA, which bundles it), Node.js 18+, MySQL 8.

### 1. Database
```bash
mysql -u root -p < database/create_academic_erp.sql
mysql -u root -p < database/alter_academic_erp.sql
# edit the two emails at the bottom of insert_academic_erp.sql first!
mysql -u root -p < database/insert_academic_erp.sql
```
(Or open each file in MySQL Workbench and run it.)

### 2. Google OAuth client
1. Go to <https://console.cloud.google.com> → create a project.
2. **APIs & Services → OAuth consent screen** → External → add both of your Gmail accounts as *test users*.
3. **Credentials → Create credentials → OAuth client ID → Web application**
   - Authorized JavaScript origins: `http://localhost:5173`
   - Authorized redirect URIs: `http://localhost:5173/login/oauth2/code/google`
4. Copy the client ID and secret.

### 3. Backend secrets
Copy `backend/src/main/resources/secrets.properties.example` to `secrets.properties` in the same folder
and fill in your MySQL password and the Google client ID/secret. This file is git-ignored.

### 4. Run
```bash
# terminal 1
cd backend
mvn spring-boot:run          # or run ErpApplication.java from IntelliJ

# terminal 2
cd frontend
npm install
npm run dev
```
Open **http://localhost:5173** (always use 5173, not 8080).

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
