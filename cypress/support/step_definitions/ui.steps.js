import { Given, When, Then } from '@badeball/cypress-cucumber-preprocessor';
import { ADMIN, CLIENT } from '../accounts';
import { fillIds } from '../store';

const clean = (text) => text.replace(/\s+/g, ' ').trim();

// Text of a table cell without its badge, so "4 [Low]" is read as "4". Badges have their own step.
function cellText(cell) {
  const parts = [];
  const nodes = cell.ownerDocument.createTreeWalker(cell, NodeFilter.SHOW_TEXT);
  while (nodes.nextNode()) {
    if (!nodes.currentNode.parentElement.closest('.badge')) parts.push(nodes.currentNode.data);
  }
  return clean(parts.join(' '));
}

// The dialog slides in, and clicks are ignored until it stops moving.
function answerDialog(button) {
  cy.byTestId('confirm-dialog').should('have.class', 'show')
    .find('.modal-dialog').should('be.visible').and('have.css', 'transform', 'none');
  cy.byTestId(button).click();
  cy.get('.modal.show').should('not.exist');
}

// ---------- login and navigation ----------
Given('I am logged in to the Admin App', () => cy.loginThroughPage('admin', ADMIN));
Given('I am logged in to the Client App', () => cy.loginThroughPage('client', CLIENT));
Given('I am logged in to the Client App as {string} with password {string}', (username, password) =>
  cy.loginThroughPage('client', { username, password }));

When('I open the page {string}', (path) => {
  cy.then(() => cy.visit(fillIds(path)));
});

// ---------- actions (the names in quotes are data-testid values) ----------
When('I enter {string} in {string}', (text, field) => {
  cy.byTestId(field).clear();
  if (text !== '') cy.byTestId(field).type(text, { parseSpecialCharSequences: false });
});

When('I select {string} in {string}', (option, field) => {
  cy.byTestId(field).select(option);
});

When('I click {string}', (button) => {
  cy.byTestId(button).click();
});

When('I click {string} in the {string} row', (button, name) => {
  tableRow(name).contains('a, button', button).click();
});

When('I confirm the dialog', () => answerDialog('confirm-ok'));

When('I cancel the dialog', () => answerDialog('confirm-cancel'));

// ---------- checks ----------
Then('I should be on the page {string}', (path) => {
  cy.then(() => cy.location('pathname').should('eq', fillIds(path)));
});

Then('I should see the message {string}', (message) => {
  cy.byTestId('page-alert').find('.alert').should(($alert) => {
    expect(clean($alert.text())).to.eq(message);
  });
});

Then('I should see the error {string} below {string}', (message, field) => {
  cy.byTestId(`${field}-error`).should('be.visible').and(($error) => {
    expect(clean($error.text())).to.eq(message);
  });
});

Then('the dialog should show {string}', (message) => {
  cy.byTestId('confirm-message').should('be.visible').and(($dialog) => {
    expect(clean($dialog.text())).to.eq(message);
  });
});

Then('{string} should show {string}', (element, text) => {
  cy.byTestId(element).should('be.visible').and(($el) => {
    expect(clean($el[0].innerText)).to.eq(text);
  });
});

// Checks one or more rows of the list. The first column finds the row, and the column names
// must be the same as on the page, for example | Name | Price | Quantity |
Then('the list should show these rows:', (table) => {
  const [columns, ...rows] = table.raw();
  cy.get('table').should(($table) => {
    const headers = [...$table.find('thead th')].map(cellText);
    const listed = [...$table.find('tbody tr')].map((tr) => [...tr.cells].map(cellText));
    const wanted = columns.map((column) => {
      expect(headers, 'columns on the page').to.include(column);
      return headers.indexOf(column);
    });
    rows.forEach((expected) => {
      const row = listed.find((cells) => cells[wanted[0]] === expected[0]);
      expect(row, `row "${expected[0]}" in the list`).to.not.eq(undefined);
      expect(wanted.map((i) => row[i]), `row "${expected[0]}"`).to.deep.eq(expected);
    });
  });
});

Then('{string} should not be in the list', (name) => {
  cy.get('table tbody tr').should(($rows) => {
    const names = [...$rows].map((tr) => cellText(tr.cells[0]));
    expect(names).to.not.include(name);
  });
});

Then('the {string} row should have the {string} badge', (name, badge) => {
  tableRow(name).contains('.badge', badge).should('be.visible');
});

Then('the {string} row should not have the {string} badge', (name, badge) => {
  tableRow(name).contains('.badge', badge).should('not.exist');
});

// Finds the row that has a cell with exactly this text.
function tableRow(name) {
  const exact = new RegExp(`^\\s*${Cypress._.escapeRegExp(name)}\\s*$`);
  return cy.contains('table tbody td', exact).closest('tr');
}
