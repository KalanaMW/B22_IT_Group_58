import { When, Then } from '@badeball/cypress-cucumber-preprocessor';
import { fillIds } from '../store';

const clean = (text) => text.replace(/\s+/g, ' ').trim();

function cellText(cell) {
  const parts = [];
  const nodes = cell.ownerDocument.createTreeWalker(cell, NodeFilter.SHOW_TEXT);
  while (nodes.nextNode()) {
    if (!nodes.currentNode.parentElement.closest('.badge')) parts.push(nodes.currentNode.data);
  }
  return clean(parts.join(' '));
}

When('I go to page {int}', (page) => {
  cy.byTestId('pagination').contains('button.page-link', String(page)).click();
});

// Checks every row in the table for a named column (e.g. "ID" or "Name"), in order.
// Supports placeholders such as {category:Indoor}.
Then('the list should show only these {string} values in this order:', (column, table) => {
  cy.then(() => {
    const expected = table.raw().flat().map((value) => String(fillIds(value)));
    cy.get('table').should(($table) => {
      const headers = [...$table.find('thead th')].map(cellText);
      expect(headers, 'columns on the page').to.include(column);
      const colIndex = headers.indexOf(column);
      const values = [...$table.find('tbody tr')].map((tr) => (tr.cells[colIndex] ? cellText(tr.cells[colIndex]) : ''));
      expect(values, `${column} values`).to.deep.eq(expected);
    });
  });
});

Then('I should see no message', () => {
  cy.byTestId('page-alert').find('.alert').should('not.exist');
});

Then('{string} should not be visible', (element) => {
  cy.byTestId(element).should('not.be.visible');
});
