# PROJECT PHASE II – WEEKLY IMPLEMENTATION PLAN

**Project:** TinyMinds – Adaptive Learning Support Platform for Children with Learning Disabilities  
**Duration:** December 20, 2026 – February 14, 2027 (8 Weeks)  
**Repository:** `JefferyMaju/tinyminds-t1`

---

## Weekly Implementation Plan (Dec 20, 2026 – Feb 14, 2027)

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
