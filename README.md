# AlgoHire Quality Assurance (QA) Assessment

**Candidate:** Tummala Prathyusha  
**GitHub Profile:** [@Prathyusha249](https://github.com/Prathyusha249)  
**Assessment Scope:** End-to-End Manual Testing, Test Strategy & Risk Analysis, Defect Reporting, UI Automation (Python + Playwright), REST API Testing (Restful-Booker), and SQL Data Integrity Verification.

---

## Repository Structure

```text
algohire-qa-assessment/
├── docs/
│   ├── test-plan.md                 # Test strategy, entry/exit criteria, and risk assessment matrix
│   ├── test-cases.md                # 18 positive, negative, boundary & E2E test cases (UI & API)
│   └── bug-reports.md               # Structured defect reports (BUG-01 to BUG-03) with repro steps
├── automation/
│   └── test_checkout_e2e.py         # Python + Playwright POM end-to-end checkout & negative auth suite
├── api/
│   └── collection.json              # Postman v2.1 API collection with assertions (Auth, CRUD, 403/404)
├── sql/
│   └── verification_queries.sql     # Schema validation, orphan checks, duplicate & total audit queries
├── evidence/
│   └── ...                          # Live execution screenshots for API CRUD flow & SQL query outputs
└── README.md                        # Project overview, execution instructions, and deliverables index
