# Algohire Technologies — QA Engineer Take-Home Assessment

**Candidate:** Rayeesa  
Complete QA engineering submission covering product analysis, exploratory testing, test case design, API testing, PostgreSQL data verification, bug reporting, test strategy, and Playwright automation.

## Environment Tested
- **Browser & OS:** Google Chrome (Desktop) on Windows 11
- **Date:** 2026-12-05 (16:00–17:50 IST)
- **Web Application:** `https://automationintesting.online/` (Public site & Admin dashboard)
- **API Under Test:** `https://restful-booker.herokuapp.com` (Docs: `/apidoc/index.html`)
- **Database:** PostgreSQL (`https://dbfiddle.uk/`, simulated "now" = `2026-03-01 00:00`)

## Repository Index
| Deliverable | Path | Description |
| :--- | :--- | :--- |
| Full QA Report | [`report/report.pdf`](report/report.pdf) | Parts 1, 2, 4 (written findings), 6 (bug reports), and 7 (test strategy & improvements) |
| Test Cases (35) | [`test-cases/test-cases.xlsx`](test-cases/test-cases.xlsx) | 35 structured test cases across 6 layers, with 8 marked for automation |
| Postman Collection | [`api/collection.json`](api/collection.json) | 16 API requests including a 6-request chained workflow (tokens removed) |
| Postman Environment | [`api/environment.json`](api/environment.json) | Environment variables template with secrets blanked |
| SQL Verification | [`sql/queries.sql`](sql/queries.sql) | Schema, 4 required queries, 12-point data audit, API comparisons, and data bug report |
| Automation (Bonus) | [`automation/`](automation/README.md) | 3 Playwright tests reading credentials from environment variables |
| Evidence | [`evidence/`](evidence/README.md) | Screenshots and DevTools captures mapped to Bug IDs and Test IDs |

## Walkthrough Video
- **Link:** `[Insert Google Drive or Loom link with view access before submission]`

## AI Tools Note
AI assistance (Gemini) was used as a QA mentor to structure deliverables, draft boilerplate scripts, and format documentation. Every website defect and screenshot observation was captured and verified manually in Chrome on Windows 11, all SQL queries were executed and verified against the exact assessment schema, and the Postman collection and Playwright tests are structured for live execution without fabricated results.