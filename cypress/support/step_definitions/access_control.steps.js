import { Then } from '@badeball/cypress-cucumber-preprocessor';

Then('I should not see {string}', (element) => {
  cy.byTestId(element).should('not.exist');
});
