const { defineConfig } = require('cypress');
const createBundler = require('@bahmutov/cypress-esbuild-preprocessor');
const { addCucumberPreprocessorPlugin } = require('@badeball/cypress-cucumber-preprocessor');
const { createEsbuildPlugin } = require('@badeball/cypress-cucumber-preprocessor/esbuild');
const { resetDatabase, setM6SaleTime } = require('./cypress/tasks/database');
const { sendM6ConcurrentPurchases } = require('./cypress/tasks/purchases');

module.exports = defineConfig({
  allowCypressEnv: false,
  e2e: {
    // To use another address: set the BASE_URL environment variable.
    baseUrl: process.env.BASE_URL || 'http://localhost:8080',
    specPattern: 'cypress/e2e/**/*.feature',
    supportFile: 'cypress/support/e2e.js',
    // Same window size on every machine, so UI tests behave the same everywhere.
    viewportWidth: 1366,
    viewportHeight: 768,
    video: false,
    screenshotOnRunFailure: true,
    screenshotsFolder: 'reports/screenshots',
    async setupNodeEvents(on, config) {
      await addCucumberPreprocessorPlugin(on, config);
      on('file:preprocessor', createBundler({ plugins: [createEsbuildPlugin(config)] }));
      on('task', {
        resetDatabase,
        setM6SaleTime,
        sendM6ConcurrentPurchases: (input) => sendM6ConcurrentPurchases(config.baseUrl, input),
      });
      return config;
    },
  },
});
