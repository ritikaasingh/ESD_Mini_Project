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

## Documents

- [docs/Academic_report.pdf](docs/Academic_report.pdf): how the project works in simple terms, setup, demo checklist and viva notes
- [docs/Database_Design.pdf](docs/Database_Design.pdf): Deliverable #2 (class diagram, OR mapping, database scripts)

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

