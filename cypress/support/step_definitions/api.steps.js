import { Given, When, Then } from '@badeball/cypress-cucumber-preprocessor';
import { ADMIN, CLIENT } from '../accounts';
import { fillIds, saveId, store } from '../store';

// ---------- who sends the request ----------
Given('I use an Admin token', () => {
  cy.getToken('admin', ADMIN).then((token) => { store.token = token; });
});

Given('I use a Client token', () => {
  cy.getToken('client', CLIENT).then((token) => { store.token = token; });
});

Given('I use the Client token of {string} with password {string}', (username, password) => {
  cy.getToken('client', { username, password }).then((token) => { store.token = token; });
});

Given('I use the token {string}', (token) => {
  cy.then(() => { store.token = token; });
});

Given('I use no token', () => {
  cy.then(() => { store.token = null; });
});

// ---------- requests ----------
function send(method, path, body, headers) {
  cy.then(() => {
    cy.api({ method, url: fillIds(path), token: store.token, body: body && body(), headers })
      .then((res) => { store.response = res; });
  });
}

When('I send a {word} request to {string}', (method, path) => send(method, path));

When('I send a {word} request to {string} with body:', (method, path, json) =>
  send(method, path, () => JSON.parse(fillIds(json))));

// The JSON text is sent without re-formatting it, so a price like 10.500 keeps its zeros. IDs are filled in.
When('I send a {word} request to {string} with raw JSON:', (method, path, json) =>
  send(method, path, () => fillIds(json), { 'Content-Type': 'application/json' }));

// For malformed JSON or a wrong Content-Type: the text is sent exactly as written.
When('I send a {word} request to {string} with {string} text:', (method, path, contentType, text) =>
  send(method, path, () => text, { 'Content-Type': contentType }));

// ---------- checks ----------
// "data.content.0.name" reads the name of the first record.
const read = (path) => path.split('.').reduce((value, key) => (value == null ? undefined : value[key]), store.response.body);

// 12.50, true and null are read as number, boolean and null. Everything else is text.
// Put a value in double quotes to force text, for example "123".
function toValue(cell) {
  const text = fillIds(cell);
  try {
    return JSON.parse(text);
  } catch {
    return text;
  }
}

Then('the response status should be {int}', (status) => {
  cy.then(() => {
    expect(store.response.status, `status, body: ${JSON.stringify(store.response.body)}`).to.eq(status);
  });
});

// Table without a header row: | field | expected value |
Then('the response should contain:', (table) => {
  cy.then(() => {
    table.raw().forEach(([path, expected]) => expect(read(path), path).to.deep.eq(toValue(expected)));
  });
});

Then('the response field {string} should not be present', (path) => {
  cy.then(() => expect(read(path), path).to.eq(undefined));
});

// The listed field errors and no others. Table without a header row: | field | message |
Then('the response should have only these errors:', (table) => {
  cy.then(() => expect(read('errors'), 'errors').to.deep.eq(table.rowsHash()));
});

// Checks the full list in order. Table without a header row, one value per row.
Then('the response list {string} should have {string} in this order:', (path, field, table) => {
  cy.then(() => {
    expect(read(path).map((record) => record[field]), `${path} ${field}`).to.deep.eq(table.raw().map(([v]) => toValue(v)));
  });
});

// Keeps a value for later steps: save "data.id" as "plantId", then use {plantId}.
Then('I save the response field {string} as {string}', (path, name) => {
  cy.then(() => {
    expect(read(path), path).to.not.eq(undefined);
    saveId(name, read(path));
  });
});
