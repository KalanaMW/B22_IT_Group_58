import { Given, When, Then } from '@badeball/cypress-cucumber-preprocessor';
import { fillIds, saveId, store } from '../store';

// Table columns: username | password | full name | email
Given('these Clients are registered in this order:', (table) => {
  table.hashes().forEach((client) => {
    cy.api({
      method: 'POST',
      url: '/api/client/public/auth/register',
      headers: { 'X-Requested-With': 'XMLHttpRequest' },
      body: {
        fullName: client['full name'],
        email: client.email,
        username: client.username,
        password: client.password,
        confirmPassword: client.password,
      },
    }).then((res) => {
      expect(res.status, `setup: register "${client.username}"`).to.eq(201);
      saveId(`user:${client.username}`, res.body.data.id);
    });
  });
});

Given('{string} with password {string} made a purchase of {int} {string}', (username, password, quantity, plant) => {
  cy.getToken('client', { username, password }).then((token) => {
    cy.api({
      method: 'POST',
      url: '/api/client/purchases',
      token,
      body: { plantId: Number(fillIds(`{plant:${plant}}`)), quantity },
    }).its('status').should('eq', 201);
  });
});

Given('I use the saved token {string}', (name) => {
  cy.then(() => { store.token = fillIds(`{${name}}`); });
});

Then('the user sort error should name registeredDate and username', () => {
  cy.then(() => {
    const message = store.response.body.message;
    expect(message).to.match(/^Invalid sortBy value\. Allowed:/);
    expect(message).to.include('registeredDate').and.include('username');
  });
});
