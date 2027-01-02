# Linux Jenkins regression run

The `team58-linux-pilot` Jenkins job checks out the branch selected in its configuration and runs the [Jenkinsfile](../Jenkinsfile) on the dedicated `team58-cypress` ARM64 runner. The checkout commit appears in **Console Output**. The QA Training App and its disposable MySQL database are on a private Docker network.

## Run a build

1. Check that the dedicated runner is online and no other Cypress run is using the same QA database. Use one executor because Cypress resets the test data before every scenario.
2. Select **Build Now** on the Jenkins job. The pipeline checks the QA app, installs the locked Node dependencies, and runs `npm run ci:regression`. That script discovers the API and UI feature files in the checked-out commit and excludes `@known-bug` scenarios.
3. Confirm the checkout SHA in **Console Output**. Use **Test Result** for the case counts and compare them with the scenarios selected from the feature files at that commit.

## Read the results

- JUnit XML is archived under `reports/junit/` and feeds the Jenkins **Test Result** view.
- The Cucumber report is archived as `reports/regression-report.html`.
- Failed UI scenarios can have screenshots under `reports/screenshots/`.

The pipeline clears old reports before checkout. Generated reports are ignored by Git and stored with each Jenkins build. If the build fails before Cypress runs, use **Console Output** to diagnose the setup error.
