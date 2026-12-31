import { Before } from '@badeball/cypress-cucumber-preprocessor';
import { clearStore } from '../store';

// Every scenario starts with a clean database, so it can run alone and in any order.
Before(() => {
  clearStore();
  cy.task('resetDatabase', null, { log: false });
});
