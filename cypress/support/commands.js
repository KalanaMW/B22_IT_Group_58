import { ADMIN } from './accounts';

// Finds an element by its data-testid attribute.
Cypress.Commands.add('byTestId', (id) => cy.get(`[data-testid="${id}"]`));

// Sends an API request and never fails on 4xx/5xx, because many tests expect an error status.
Cypress.Commands.add('api', ({ method, url, token, body, headers = {} }) =>
  cy.request({
    method,
    url,
    body,
    headers: token ? { ...headers, Authorization: `Bearer ${token}` } : headers,
    failOnStatusCode: false,
  }));

// Logs in through the API and gives back the token.
Cypress.Commands.add('getToken', (app, { username, password }) => {
  const url = app === 'admin' ? '/api/admin/auth/login' : '/api/client/public/auth/login';
  return cy.api({ method: 'POST', url, body: { username, password } }).then((res) => {
    expect(res.status, `login status of "${username}"`).to.eq(200);
    return cy.wrap(res.body.data.token, { log: false });
  });
});

// Creates test data through the Admin API and gives back the new ID.
Cypress.Commands.add('createAsAdmin', (url, body) =>
  cy.getToken('admin', ADMIN).then((token) =>
    cy.api({ method: 'POST', url, token, body }).then((res) => {
      expect(res.status, `setup: create "${body.name}"`).to.eq(201);
      return cy.wrap(res.body.data.id, { log: false });
    })));

// Logs in through the login page of the Admin App or the Client App.
Cypress.Commands.add('loginThroughPage', (app, { username, password }) => {
  cy.visit(`/${app}/login`);
  cy.byTestId('login-username').type(username);
  cy.byTestId('login-password').type(password, { log: false });
  cy.byTestId('login-submit').click();
  cy.location('pathname').should('eq', app === 'admin' ? '/admin/dashboard' : '/client/plants');
});
