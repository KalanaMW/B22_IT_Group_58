import { Then } from '@badeball/cypress-cucumber-preprocessor';

Then('I should not see {string}', (element) => {
  cy.byTestId(element).should('not.exist');
});

Then('the header should show the Client {string}', (username) => {
  cy.byTestId('header-username').should('be.visible').and('have.text', username);
  cy.byTestId('header-my-purchases').should('be.visible').and('contain.text', 'My Purchases');
  cy.byTestId('header-logout').should('be.visible').and('contain.text', 'Logout');
  cy.byTestId('header-login').should('not.exist');
  cy.byTestId('header-register').should('not.exist');
});
