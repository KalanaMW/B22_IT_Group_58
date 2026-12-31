import { Given } from '@badeball/cypress-cucumber-preprocessor';
import { ADMIN } from '../accounts';
import { fillIds, saveId } from '../store';

Given('main category {string} exists', (name) => {
  cy.createAsAdmin('/api/admin/categories', { name }).then((id) => saveId(`category:${name}`, id));
});

Given('sub-category {string} exists under {string}', (name, parent) => {
  cy.then(() => {
    const parentId = Number(fillIds(`{category:${parent}}`));
    cy.createAsAdmin('/api/admin/categories', { name, parentId }).then((id) => saveId(`category:${name}`, id));
  });
});

// Table columns: name | category | price | quantity
Given('these plants exist:', (table) => {
  table.hashes().forEach(({ name, category, price, quantity }) => {
    cy.then(() => {
      const categoryId = Number(fillIds(`{category:${category}}`));
      cy.createAsAdmin('/api/admin/plants', { name, categoryId, price: Number(price), quantity: Number(quantity) })
        .then((id) => saveId(`plant:${name}`, id));
    });
  });
});

// Sells the plant the way the Sell Plant page does, so the plant has a sales record.
Given('an Admin sale of {int} {string} exists', (quantity, plant) => {
  cy.getToken('admin', ADMIN).then((token) => {
    cy.api({
      method: 'POST',
      url: '/api/admin/sales',
      token,
      headers: { 'X-Requested-With': 'XMLHttpRequest' },
      body: { plantId: Number(fillIds(`{plant:${plant}}`)), quantity },
    }).then((res) => expect(res.status, `setup: sell ${quantity} "${plant}"`).to.eq(201));
  });
});

// Sent with the header the Register page uses. Without it the account cannot log in (BUG-003).
Given('Client {string} exists with password {string}', (username, password) => {
  cy.api({
    method: 'POST',
    url: '/api/client/public/auth/register',
    headers: { 'X-Requested-With': 'XMLHttpRequest' },
    body: {
      fullName: 'Test Client',
      email: `${username.replace(/_/g, '')}@test.com`,
      username,
      password,
      confirmPassword: password,
    },
  }).then((res) => {
    expect(res.status, `setup: register "${username}"`).to.eq(201);
    saveId(`user:${username}`, res.body.data.id);
  });
});

Given('Client {string} is deactivated', (username) => {
  cy.getToken('admin', ADMIN).then((token) => {
    cy.api({ method: 'PATCH', url: fillIds(`/api/admin/users/{user:${username}}/deactivate`), token })
      .its('status').should('eq', 200);
  });
});
