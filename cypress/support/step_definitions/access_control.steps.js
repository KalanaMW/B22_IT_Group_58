import { When, Then } from '@badeball/cypress-cucumber-preprocessor';

When('I click {string} in the navigation menu', (item) => {
  cy.get('#admin-menu').contains('a', item).click();
});

Then('only {string} should be highlighted in the navigation menu', (item) => {
  cy.get('#admin-menu a.active').should('have.length', 1).and('have.text', item);
});

Then('I should be on the Client login page with return page {string}', (page) => {
  cy.location().should(({ pathname, search }) => {
    expect(pathname).to.eq('/client/login');
    expect(new URLSearchParams(search).get('returnTo'), 'returnTo').to.eq(page);
  });
});

Then('I should not see {string}', (element) => {
  cy.byTestId(element).should('not.exist');
});

Then('the header should show the Guest links', () => {
  cy.byTestId('header-login').should('be.visible').and('contain.text', 'Login');
  cy.byTestId('header-register').should('be.visible').and('contain.text', 'Register');
  cy.byTestId('header-username').should('not.exist');
  cy.byTestId('header-my-purchases').should('not.exist');
  cy.byTestId('header-logout').should('not.exist');
});

Then('the header should show the Client {string}', (username) => {
  cy.byTestId('header-username').should('be.visible').and('have.text', username);
  cy.byTestId('header-my-purchases').should('be.visible').and('contain.text', 'My Purchases');
  cy.byTestId('header-logout').should('be.visible').and('contain.text', 'Logout');
  cy.byTestId('header-login').should('not.exist');
  cy.byTestId('header-register').should('not.exist');
});

Then('the Plant Catalog should list {string}', (plant) => {
  cy.byTestId('plant-grid').contains('.plant-name', plant).should('be.visible');
});
