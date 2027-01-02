# QA Training App: Automated Tests

UI and API test automation for the QA Training App, a plant store with an Admin App and a Client App.

Team 58, IS4600 IT Quality Assurance.

## Tools

| Tool | Purpose |
|---|---|
| Cypress | Runs the UI tests in a browser and sends the API requests |
| Cucumber | Describes each test as Given / When / Then sentences |
| Jenkins | Runs the regression suite on the Linux CI runner |

## Scope

Each module has one feature file for the API tests and one for the UI tests.

| Module | Area | Feature file |
|---|---|---|
| M1 | User Roles & Access Control | `m1_access_control.feature` |
| M2 | Dashboard & User Management | `m2_dashboard_users.feature` |
| M3 | Category Management | `m3_category_management.feature` |
| M4 | Plant Management | `m4_plant_management.feature` |
| M5 | Client Registration, Plant Catalog & Plant Details | `m5_registration_catalog.feature` |
| M6 | Sales, Buy Plant & My Purchases | `m6_sales_purchases.feature` |

The tests come from the test case document in `docs/`, which was written for SRS v2.1. Where SRS v2.2 differs, the automated tests follow v2.2.

## Project structure

| Path | Content |
|---|---|
| `cypress/e2e/api`, `cypress/e2e/ui` | Feature files |
| `cypress/support/step_definitions` | Code behind the Given / When / Then steps, shared by all modules |
| `cypress/support/commands.js` | Reusable commands, such as login and API requests |
| `cypress/tasks/database.js` | Database reset |
| `docs/` | Test case document |
| `Jenkinsfile` | CI pipeline |

## Running the tests

**Requirements:** Node.js 22 LTS, and the QA Training App running on `http://localhost:8080` with its MySQL database.

```
npm install
npm test
```

| Command | Runs |
|---|---|
| `npm test` | All tests except the known bugs |
| `npm run test:api` | API tests |
| `npm run test:ui` | UI tests |
| `npm run test:known-bugs` | Tests that fail because of a reported bug |
| `npm run test:tag -- "tags=@M4-API-01"` | One test, or one module with a tag such as `@M4` |
| `npm run open` | The Cypress window, to watch the tests in a browser |

Reports are saved in `reports/`, with a screenshot of every failed UI test.

The app address and database settings can be changed with the environment variables `BASE_URL`, `DB_USER`, `DB_PASSWORD`, `DB_PORT` and `DB_NAME`.

> **Note:** the database is reset before every test. All plants, categories, sales and extra users in the `qa_training_app` database are deleted.

## Test design

- **Independent tests:** every scenario starts with a clean database and creates its own data through the Admin API, so tests can run alone and in any order.
- **Traceability:** every scenario is tagged with its test case ID, for example `@M4-API-01`.
- **No fixed IDs:** placeholders such as `{category:Foliage}` are replaced with the real ID while the test runs.
- **Full checks:** tests check the response data, messages and page content, not only the status code.
- **Stable selectors:** UI tests find elements by their `data-testid` value.

## Known bugs

A test that fails because of a bug in the Task 3 bug report is tagged `@known-bug` with the bug ID, for example `@known-bug @BUG-009`. The expected result stays as the SRS defines it, so the test passes once the bug is fixed.

## Continuous integration

Start the Jenkins regression job manually with **Build Now**. It checks the QA environment, installs the locked dependencies, and runs the API and UI scenarios from the selected branch, excluding scenarios tagged `@known-bug`.

A regression failure fails the build. Jenkins publishes the test results and saves the reports with each build. See the [Linux Jenkins run guide](ci/README.md) for setup and reporting details.
