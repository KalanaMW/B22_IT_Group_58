import { Given, When, Then } from '@badeball/cypress-cucumber-preprocessor';
import { ADMIN, CLIENT } from '../accounts';
import { fillIds, saveId, store } from '../store';

const plantId = (plant) => Number(fillIds('{plant:' + plant + '}'));
const text = (node) => node.textContent.replace(/\s+/g, ' ').trim();

function adminRequest(method, url, body) {
  return cy.getToken('admin', ADMIN).then((token) => cy.api({ method, url, token, body }));
}

function createSale(method, token, plant, quantity) {
  const url = method === 'admin' ? '/api/admin/sales' : '/api/client/purchases';
  return cy.api({ method: 'POST', url, token, body: { plantId: plantId(plant), quantity } })
    .then((response) => {
      expect(response.status, 'create test sale').to.eq(201);
      return response.body.data.id;
    });
}

function sriLankaTime(utc) {
  const pieces = new Intl.DateTimeFormat('en-GB', {
    timeZone: 'Asia/Colombo',
    day: '2-digit',
    month: 'short',
    year: 'numeric',
    hour: '2-digit',
    minute: '2-digit',
    hourCycle: 'h23',
  }).formatToParts(new Date(utc));
  const part = (type) => pieces.find((piece) => piece.type === type).value;
  return part('day') + ' ' + part('month') + ' ' + part('year') + ', ' + part('hour') + ':' + part('minute');
}

Given('the default Client has bought {int} {string}', (quantity, plant) =>
  cy.getToken('client', CLIENT).then((token) =>
    createSale('client', token, plant, quantity).then((id) => saveId('lastPurchase', id))));

Given('Client {string} with password {string} has bought {int} {string}',
  (username, password, quantity, plant) =>
    cy.getToken('client', { username, password }).then((token) =>
      createSale('client', token, plant, quantity)));

Given('the last purchase was recorded at {string}', (utc) =>
  cy.then(() => cy.task('setM6SaleTime', { id: Number(fillIds('{lastPurchase}')), utc })));

Given('I remember the last purchase as {string}', (name) =>
  cy.then(() => saveId(name, Number(fillIds('{lastPurchase}')))));

Given('these Admin sales of {string} exist:', (plant, table) =>
  cy.getToken('admin', ADMIN).then((token) => {
    for (const { utc } of table.hashes()) {
      cy.then(() => createSale('admin', token, plant, 1)
        .then((id) => cy.task('setM6SaleTime', { id, utc })));
    }
  }));

When('the default Client and {string} with password {string} buy the last {string} together',
  (username, password, plant) =>
    cy.getToken('client', CLIENT).then((firstToken) =>
      cy.getToken('client', { username, password }).then((secondToken) =>
        cy.task('sendM6ConcurrentPurchases', {
          plantId: plantId(plant), tokens: [firstToken, secondToken],
        }, { log: false }).as('concurrentPurchases'))));

Then('exactly one purchase should succeed and one should be refused as out of stock', () =>
  cy.get('@concurrentPurchases').then((responses) => {
    expect(responses.map(({ status }) => status).sort()).to.deep.eq([201, 409]);
    expect(responses.find(({ status }) => status === 201).body.message)
      .to.eq('Purchase completed successfully.');
    expect(responses.find(({ status }) => status === 409).body)
      .to.include({ success: false, message: 'This plant is out of stock' });
  }));

Then('the response timestamp {string} should be UTC', (path) =>
  cy.then(() => {
    const actual = Cypress._.get(store.response.body, path);
    expect(actual, path).to.match(/^\d{4}-\d{2}-\d{2}T\d{2}:\d{2}:\d{2}(?:\.\d+)?Z$/);
  }));

Then('{string} should still have stock {int} with no sales recorded', (plant, quantity) => {
  cy.then(() => adminRequest('GET', '/api/admin/plants/' + plantId(plant))
    .then((response) => {
      expect(response.status).to.eq(200);
      expect(response.body.data.quantity).to.eq(quantity);
    }));
  adminRequest('GET', '/api/admin/sales').then((response) => {
    expect(response.status).to.eq(200);
    expect(response.body.data.totalElements).to.eq(0);
  });
});

Then('the sale plant options should appear in this order:', (table) =>
  cy.byTestId('sell-plant-select').find('option').should(($options) => {
    expect([...$options].map(text)).to.deep.eq(table.raw().flat());
  }));

Then('the sales field {string} should have value {string}', (field, value) =>
  cy.byTestId(field).should('have.value', value));

Then('the sales control {string} should have selected option {string}', (field, label) =>
  cy.byTestId(field).find('option:selected').should('have.text', label));

Then('the sales control {string} should be visible', (id) =>
  cy.byTestId(id).should('be.visible'));

Then('the sales control {string} should be disabled', (id) =>
  cy.byTestId(id).should('be.disabled'));

function transactionColumnIndexes(tableId) {
  return tableId === 'sales-table'
    ? { plant: 0, quantity: 1, total: 2, customer: 4 }
    : { plant: 0, quantity: 1, 'unit price': 2, total: 3 };
}

Then('the {string} should list only these transactions:', (tableId, table) =>
  cy.byTestId(tableId).find('tbody tr').should(($rows) => {
    const columns = transactionColumnIndexes(tableId);
    const expected = table.hashes();
    expect($rows, 'transaction rows').to.have.length(expected.length);
    $rows.each((index, row) => {
      for (const [name, value] of Object.entries(expected[index])) {
        expect(text(row.cells[columns[name]]), name).to.eq(value);
      }
    });
  }));

Then('the {string} should be empty with message {string}', (id, message) =>
  cy.byTestId(id).find('tbody tr').should(($rows) => {
    expect($rows, 'empty-state row').to.have.length(1);
    expect($rows[0].cells).to.have.length(1);
    const cell = $rows[0].cells[0];
    const messageNode = cell.querySelector('[data-testid="purchases-empty"]') || cell;
    expect(text(messageNode)).to.eq(message);
  }));

Then('the Admin customer should be shown as a grey badge', () =>
  cy.byTestId('sales-table').contains('.badge.text-bg-secondary', /^Admin$/).should('be.visible'));

function dateCell(tableId) {
  return cy.byTestId(tableId).find(tableId === 'sales-table' ? '.sale-date' : '.purchase-date').first();
}

Then('the {string} should show {string} as the transaction time', (tableId, expected) =>
  dateCell(tableId).should(($cell) => {
    expect(text($cell[0]), 'displayed transaction time').to.eq(expected);
  }));

Then('the {string} should show the transaction time in Sri Lanka time', (tableId) =>
  dateCell(tableId).should(($cell) => {
    const utc = $cell.attr('title');
    expect(utc, 'underlying UTC timestamp').to.match(/Z$/);
    expect(text($cell[0])).to.eq(sriLankaTime(utc));
  }));

Then('the purchase time and remaining stock for {string} should be correct with stock {int}', (plant, stock) =>
  dateCell('purchases-table').then(($cell) => {
    const actualTime = text($cell[0]);
    const expectedTime = sriLankaTime($cell.attr('title'));
    cy.visit('/client/plants/' + plantId(plant) + '/buy');
    cy.byTestId('buy-available-stock').should(($stock) => {
      expect({ time: actualTime, stock: text($stock[0]) })
        .to.deep.eq({ time: expectedTime, stock: String(stock) });
    });
  }));

Then('the sales delete dialog should ask to delete {int} {string} sold to {string}', (quantity, plant, customer) => {
  cy.byTestId('confirm-message').should('be.visible').and('have.text',
    'Are you sure you want to delete the sale of ' + quantity + ' × "' + plant
    + '" to ' + customer + '? The quantity will be returned to stock.');
  cy.byTestId('confirm-ok').should('be.visible').and('contain.text', 'Delete');
  cy.byTestId('confirm-cancel').should('be.visible').and('contain.text', 'Cancel');
});

Then('the out-of-stock banner should be displayed inside the Buy Plant card', () =>
  cy.byTestId('buy-card').find('[data-testid="out-of-stock-message"]').should('be.visible'));

Then('Admin records should show {string} with stock {int}', (plant, stock) =>
  cy.then(() => adminRequest('GET', '/api/admin/plants/' + plantId(plant))
    .then((response) => {
      expect(response.status).to.eq(200);
      expect(response.body.data.quantity).to.eq(stock);
    })));

Then('the Browse plants link should lead to the Plant Catalog', () =>
  cy.byTestId('browse-plants').should('be.visible').and('have.attr', 'href', '/client/plants'));

Then('purchase rows should have no Edit or Cancel actions', () =>
  cy.byTestId('purchases-table').find('tbody tr')
    .contains('a, button', /^(Edit|Cancel)$/).should('not.exist'));

Then('no purchase success message should be displayed', () =>
  cy.contains('Purchase completed successfully.').should('not.exist'));
