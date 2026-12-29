# PROJECT PHASE II – WEEKLY IMPLEMENTATION PLAN

**Project:** TinyMinds – Adaptive Learning Support Platform for Children with Learning Disabilities  
**Duration:** December 20, 2026 – February 14, 2027 (8 Weeks)  
**Repository:** `JefferyMaju/tinyminds-t1`

---

## 1. Work Already Completed (Phases 1 – 2.1)

Prior to this implementation phase, the core Flutter mobile application, all learning activities, telemetry models, and local state synchronization have been completed and verified:

- **Application Architecture & Navigation:** Built the multi-role Flutter UI shell (`child_shell`, `parent_shell`, `teacher_shell`, and shared `splash`/`welcome` screens) using `go_router` and `flutter_riverpod`, currently backed by `mock_api.dart`.
- **5 Learning Domains & 10 Differentiated Activities:**
  - **Reading:** *Story Quest* (`TaskReading` illustrated mini-adventure chapters with comprehension) and *Word Explorer* (`TaskWordExplorer` phonics/sight-word challenge).
  - **Writing:** *Word Builder* (`TaskWriting` letter-tile spelling with wrong-arrangement debouncing) and *Letter Tracer* (`TaskLetterTracer` guided touch handwriting canvas).
  - **Listening:** *Sound Detective* (`TaskListening` with `flutter_tts` audio clues) and *Listen & Catch* (`TaskListenCatch` auditory category-matching game).
  - **Speaking:** *Echo Star* (`TaskSpeaking` with `record` PCM16 audio stream & `permission_handler`) and *Rhyme Hero* (`TaskRhymeHero` rhyming speech prompt game).
  - **Memory:** *Memory Quest* (`TaskMemory` card-flipping pair match) and *Sequence Star* (`TaskSequenceStar` 4-gem constellation sequence recall).
- **Typed Session Telemetry & Lifecycle Safety:**
  - Evolved `ActivityResult` (`lib/models/session_result.dart`) with `completed`/`abandoned` status, `firstTryCorrectCount`, `attemptEfficiencyPercent`, `matchSuccessRate`, nullable `attemptsPerItem`, UTC timestamps, and JSON serialization.
  - Added `activityResultsProvider` for in-memory session history, `PopScope` Android back-button handling, and re-entrancy guards so every session is saved exactly once.
- **Milo Buddy Sync, Dynamic Themes & Animations:**
  - Unified buddy selection (`Milo`, `Pip`, `Tango`, `Nova`) via `appSettingsProvider` with `SharedPreferences` persistence.
  - Implemented dynamic `MiloThemePalette` theming across all child screens and `MiloAvatar` animations (idle bob, periodic blink, entrance scale, celebration bounce, and `reduceMotion` support).
- **Verification:** All **31 unit and widget tests** pass (`flutter test`) and `flutter analyze` reports **0 errors, 0 warnings, and 0 lints**.

---

## 2. Project Phases Overview (Completed & Upcoming)

| Phase | Title & Scope | Status |
|---|---|---|
| **Phase 1** | **Core App Shell & UI Foundation:** Multi-role Flutter navigation (`child_shell`, `parent_shell`, `teacher_shell`), `go_router`, `flutter_riverpod`, and initial UI backed by `mock_api.dart`. | **Completed** |
| **Phase 2** | **Session Telemetry & Hardware Integration:** Typed `ActivityResult` model, 5 core learning domains, `flutter_tts` listening clues, `record` PCM16 audio streaming, and `PopScope` exit safety. | **Completed** |
| **Phase 2.1** | **Bug Fixes, Milo Sync, Animations & Activity Differentiation:** Accurate efficiency scoring, `SharedPreferences` buddy sync, dynamic `MiloThemePalette` themes, `MiloAvatar` animations, and 10 distinct activity widgets. | **Completed** |
| **Phase 3** | **Backend & Database Integration:** PostgreSQL schema design, FastAPI server setup (`POST /sessions`, `GET /analytics`), and `dio` client integration replacing `mock_api.dart`. | **Upcoming** *(Weeks 1–3)* |
| **Phase 4** | **Multi-Profile Authentication & Access Control:** PIN-protected Parent/Teacher login flows, role-based access, and multi-child profile switching. | **Upcoming** *(Weeks 2–3)* |
| **Phase 5** | **Machine Learning Adaptive Engine:** `scikit-learn` difficulty recommendation model and diagnostic summary generation using `ActivityResult` telemetry. | **Upcoming** *(Week 4)* |
| **Phase 6** | **Live Dashboards & Speech-to-Text Integration:** Connecting `parent_dashboard_screen` and `teacher_dashboard_screen` to live `fl_chart` analytics, plus `speech_to_text` in Speaking activities. | **Upcoming** *(Week 5)* |
| **Phase 7** | **Testing, Optimization & Final Project Review:** Physical Android device QA, regression and performance testing, final report consolidation, and system demonstration. | **Upcoming** *(Weeks 6–8)* |

---

## 3. Technology Stack & Software Used

| Category | Software, Frameworks & Packages |
|---|---|
| **Mobile App Framework & UI** | Flutter (`3.38.7`), Dart (`3.10.7`), Material Design, `google_fonts` (`^6.2.1`), `lottie` (`^3.1.3`) |
| **State Management & Routing** | `flutter_riverpod` (`^2.6.1`), `go_router` (`^14.6.2`) |
| **Audio, Speech & Visualization** | `flutter_tts` (`^4.2.0`), `record` (`^6.2.1`), `speech_to_text` (`^7.0.0`), `permission_handler` (`^11.3.1`), `fl_chart` (`^0.69.0`) |
| **Networking & Data Modeling** | `dio` (`^5.7.0`) REST/HTTP client, JSON serialization (`ActivityResult` contract), `uuid` (`^4.5.1`), `equatable` (`^2.0.7`), `intl` (`^0.19.0`), `collection` (`^1.19.0`) |
| **Local Storage & Persistence** | `shared_preferences` (`^2.3.4`) for on-device buddy/theme & app settings persistence; Riverpod `activityResultsProvider` for active session state |
| **Backend & Database *(Phase 3+)*** | Python **FastAPI** (REST API server), **Uvicorn**, **Pydantic**, **PostgreSQL** (relational database) |
| **Machine Learning *(Phase 6)*** | Python **scikit-learn** (adaptive difficulty recommendation & diagnostic analytics) |
| **Development, Build & Testing Tools** | Android Studio / VS Code, Android SDK & Gradle, `flutter_test`, `flutter_lints` (`^6.0.0`), `flutter analyze`, Git & GitHub |

---

## 4. Weekly Implementation Plan (Dec 20, 2026 – Feb 14, 2027)

| Sl. No. | Week & Assigned Members | Timeline | Planned Activities |
| :---: | :--- | :--- | :--- |
| 1 | **Week 1**<br>*(Joveena Susan Joby, Jeffery Maju)* | Dec 20–26, 2026 | Design and implement the PostgreSQL database schema (users, child profiles, activity sessions, domain telemetry); initialize the FastAPI backend project structure, align ML telemetry schema fields, and verify database connectivity. |
| 2 | **Week 2**<br>*(Joveena Susan Joby, Soby Sunny)* | Dec 27, 2026 – Jan 2, 2027 | Develop core FastAPI REST endpoints (`POST /sessions`, `GET /analytics`, profile CRUD) and implement multi-profile & PIN-protected Parent/Teacher authentication; align Flutter API contracts and validate endpoints via API tests. |
| 3 | **Week 3**<br>*(Soby Sunny, Joveena Susan Joby)* | Jan 3–9, 2027 | Integrate the Flutter frontend with FastAPI using `dio` (replacing `mock_api.dart`); connect `activityResultsProvider` to persistent backend storage with offline-safe error handling and multi-child profile switching. |
| 4 | **Week 4**<br>*(Jeffery Maju, Joveena Susan Joby)* | Jan 10–16, 2027 | Build the `scikit-learn` adaptive difficulty recommendation model using `ActivityResult` telemetry (`accuracyPercent`, `attemptEfficiencyPercent`, `durationSeconds`, `domainData`) and expose inference endpoints in FastAPI. |
| 5 | **Week 5**<br>*(Soby Sunny, Jeffery Maju)* | Jan 17–23, 2027 | Connect Parent and Teacher dashboards (`parent_dashboard_screen`, `teacher_dashboard_screen`) to live backend analytics and ML diagnostic reports using `fl_chart`; integrate `speech_to_text` recognition in Speaking activities (*Echo Star* & *Rhyme Hero*). |
| 6 | **Week 6**<br>*(Helen Rose Antony, All Members)* | Jan 24–30, 2027 | Conduct end-to-end functional and physical Android device testing (Milo buddy persistence, animations, efficiency calculations, all 10 differentiated games, and backend sync); identify and log defects. |
| 7 | **Week 7**<br>*(Helen Rose Antony, Joveena Susan Joby, Jeffery Maju, Soby Sunny)* | Jan 31 – Feb 6, 2027 | Resolve defects, perform system/performance testing and regression testing (`flutter test`, `flutter analyze`, and API reliability checks); optimize adaptive recommendations and UI responsiveness. |
| 8 | **Week 8**<br>*(Helen Rose Antony, All Members)* | Feb 7–14, 2027 | Consolidate implementation and test results, finalize project documentation and report, prepare system demonstration and presentation materials, and conduct Final Project Review & Evaluation. |

---

## 5. Team Roles & Detailed Responsibilities (4-Member Division)

### Member 1: Joveena Susan Joby — Backend & Database Engineer
- Design and normalize the PostgreSQL database schema for parents, teachers, child profiles, and `ActivityResult` session telemetry.
- Set up the FastAPI backend architecture, Uvicorn server, database migrations, and ORM/query layer.
- Implement core REST APIs (`POST /sessions`, `GET /analytics`, child profile management) with Pydantic validation matching the Flutter `ActivityResult` JSON contract.
- Implement PIN-protected Parent/Teacher authentication, role-based access control, and API documentation.

### Member 2: Jeffery Maju — Machine Learning & Speech Processing Engineer
- Extract and preprocess learning telemetry features (`firstTryCorrectCount`, `attemptEfficiencyPercent`, `matchSuccessRate`, `durationSeconds`, and `domainData`).
- Train and evaluate the `scikit-learn` adaptive difficulty recommendation model to suggest personalized next-level activities per learning domain.
- Build diagnostic summary generation logic for Parent/Teacher insights and expose ML inference routes in FastAPI.
- Integrate `speech_to_text` into *Echo Star* and *Rhyme Hero* to capture spoken responses and enrich speaking engagement metrics.

### Member 3: Soby Sunny — Frontend & API Integration Engineer (Flutter)
- Replace `mock_api.dart` with a `dio`-based API client and connect `activityResultsProvider` to sync completed and abandoned sessions with FastAPI.
- Implement PIN-protected Parent/Teacher login flows and multi-child profile switching across `go_router` and `flutter_riverpod`.
- Wire `parent_dashboard_screen` and `teacher_dashboard_screen` to live backend analytics and `fl_chart` visualizations.
- Handle network loading states, retry/offline fallbacks (`shared_preferences`), and seamless UI updates across all 5 learning domains.

### Member 4: Helen Rose Antony — QA, Testing, UI/UX & Documentation Lead
- Execute the physical Android device testing checklist (Milo buddy persistence, dynamic themes, avatar animations, `reduceMotion`, Sound Detective/Word Builder efficiency, and all 10 games).
- Expand and maintain automated unit, widget, and integration test suites (`flutter test` and `flutter analyze`), ensuring zero regressions.
- Verify UI/UX consistency, child-friendly accessibility, and edge-case navigation safety (`PopScope` and session re-entrancy guards).
- Consolidate test metrics, author the final project report, and prepare the presentation deck and live system demonstration.

---

## 6. Glossary of Components, Packages & Endpoints (Ordered by Section)

Below is a plain-language explanation of every component, package, tool, and API endpoint referenced in this document, ordered by the section in which it first appears.

### Section 1: Work Already Completed
- **`child_shell`:** The main navigation frame and tab bar for the child's interface (Home, Play, Progress, Rewards, Settings).
- **`parent_shell`:** The navigation container and layout for the Parent section of the app.
- **`teacher_shell`:** The navigation container and layout for the Teacher section of the app.
- **`splash` / `welcome` screens:** The opening loading screen and role-selection screen shown when the app starts.
- **`go_router`:** The Flutter routing package used to manage screen paths and navigate between Child, Parent, Teacher, and Activity screens.
- **`flutter_riverpod`:** The state management library used to share and automatically update app data across screens.
- **`mock_api.dart`:** A temporary local file providing sample data while the live backend server is being built.
- **`TaskReading`:** The gameplay widget for *Story Quest*, presenting illustrated mini-adventure chapters and comprehension questions.
- **`TaskWordExplorer`:** The gameplay widget for *Word Explorer*, focusing on phonics and sight-word recognition challenges.
- **`TaskWriting`:** The gameplay widget for *Word Builder*, where children arrange letter tiles to spell words.
- **`TaskLetterTracer`:** The gameplay widget for *Letter Tracer*, an interactive touch canvas for tracing letters with sparkle feedback.
- **`TaskListening`:** The gameplay widget for *Sound Detective*, playing spoken audio clues and checking picture matches.
- **`flutter_tts`:** A text-to-speech plugin that reads clues, words, and instructions aloud to the child.
- **`TaskListenCatch`:** The gameplay widget for *Listen & Catch*, where children listen to Milo's category clues and catch matching items.
- **`TaskSpeaking`:** The gameplay widget for *Echo Star*, an interactive phrase-repeating activity using the microphone.
- **`record`:** A Flutter audio-recording plugin used to stream live microphone input in memory without saving audio files to the device.
- **`permission_handler`:** A Flutter plugin that safely requests and checks device permissions, such as microphone access.
- **`TaskRhymeHero`:** The gameplay widget for *Rhyme Hero*, where children speak words that rhyme with given prompts.
- **`TaskMemory`:** The gameplay widget for *Memory Quest*, a card-flipping pair-matching activity.
- **`TaskSequenceStar`:** The gameplay widget for *Sequence Star*, a 4-gem glowing constellation sequence-recall game.
- **`ActivityResult` (`lib/models/session_result.dart`):** The core data model that records everything about a finished or exited learning session (status, scores, duration, and domain-specific details).
- **`firstTryCorrectCount`:** A metric counting how many items the child answered correctly on their very first attempt.
- **`attemptEfficiencyPercent`:** A percentage score measuring effort efficiency (correct answers divided by total attempts, including wrong tries).
- **`matchSuccessRate`:** A Memory-game metric showing how efficiently pairs were matched (`pairsMatched / totalPairAttempts`).
- **`attemptsPerItem`:** A list tracking how many tries each question took, storing `null` for unreached items if a session is exited early.
- **`activityResultsProvider`:** A Riverpod provider that holds the list of completed and abandoned `ActivityResult` records in memory across screens.
- **`PopScope`:** A Flutter widget that intercepts the Android Back button so an early exit is safely recorded before leaving an activity.
- **`appSettingsProvider`:** The central Riverpod provider that stores app-wide settings such as the currently selected Milo buddy.
- **`SharedPreferences` (`shared_preferences`):** A local on-device storage plugin that saves simple settings (like the chosen buddy) so they persist after closing the app.
- **`MiloThemePalette`:** The dynamic color system that automatically updates app colors and gradients to match the chosen buddy (`Milo`, `Pip`, `Tango`, or `Nova`).
- **`MiloAvatar`:** The animated mascot widget that displays the selected buddy with idle floating, blinking, entrance, and celebration bounce animations.
- **`reduceMotion`:** An accessibility setting that disables animations for users who prefer reduced motion.
- **`flutter test`:** The Flutter command-line tool used to run automated unit and widget tests.
- **`flutter analyze`:** The static code analysis tool that checks the codebase for errors, warnings, and lint issues.

### Section 2: Project Phases Overview (Completed & Upcoming)
- **PostgreSQL:** The relational database used to permanently store user accounts, child profiles, and session telemetry.
- **FastAPI:** A modern Python web framework used to build the backend REST API server.
- **`POST /sessions`:** The FastAPI backend endpoint that receives and saves a completed or abandoned `ActivityResult` session into PostgreSQL.
- **`GET /analytics`:** The FastAPI backend endpoint that returns aggregated learning progress, accuracy, efficiency, and diagnostic summaries for dashboards.
- **`dio`:** An HTTP networking client for Flutter used to send and receive JSON data from the FastAPI backend.
- **`scikit-learn`:** A Python machine learning library used to build the adaptive difficulty recommendation model.
- **`parent_dashboard_screen`:** The Flutter screen where parents view their child's learning progress, charts, and recommendations.
- **`teacher_dashboard_screen`:** The Flutter screen where teachers monitor student performance and diagnostic insights.
- **`fl_chart`:** A charting library used to draw progress graphs and analytics charts on Parent and Teacher dashboards.
- **`speech_to_text`:** A Flutter plugin that converts the child's spoken words into text for speaking activities.

### Section 3: Technology Stack & Software Used
- **Flutter (`3.38.7`) & Dart (`3.10.7`):** The cross-platform mobile framework and programming language used to build the TinyMinds app.
- **Material Design:** Google's UI design system providing standard buttons, cards, typography, and layout components.
- **`google_fonts`:** A Flutter package used to load clean, readable fonts from Google Fonts.
- **`lottie`:** A package for rendering lightweight, smooth vector animations from JSON files.
- **`uuid`:** A package that generates unique identifiers for learning sessions and records.
- **`equatable`:** A Dart package that simplifies comparing data objects by their values.
- **`intl`:** A package used for formatting dates, times, and numbers.
- **`collection`:** A Dart utility package providing helper functions for lists and maps.
- **Uvicorn:** The high-speed ASGI web server that runs the FastAPI backend.
- **Pydantic:** A Python data-validation library used by FastAPI to verify incoming and outgoing JSON data.
- **Android Studio / VS Code:** The code editors/IDEs used to write, debug, and run the project.
- **Android SDK & Gradle:** The Android development toolkit and build system used to compile and package the Android app.
- **`flutter_lints`:** A set of recommended Dart/Flutter coding rules that help keep the codebase clean and consistent.
- **Git & GitHub:** Version control tools used to track code changes and collaborate on the repository.

### Section 4: Weekly Implementation Plan
- **`accuracyPercent`:** A telemetry field representing the percentage of items eventually answered correctly in an activity.
- **`durationSeconds`:** A telemetry field measuring the exact elapsed time (in seconds) spent in an activity session.
- **`domainData`:** A flexible JSON field inside `ActivityResult` storing activity-specific metrics (e.g., card flips, audio replays, or tile placements).
