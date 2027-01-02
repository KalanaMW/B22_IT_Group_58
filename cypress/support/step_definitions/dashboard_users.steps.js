import { Given, When, Then } from '@badeball/cypress-cucumber-preprocessor';
import { fillIds, saveId, store } from '../store';

const clean = (text) => text.replace(/\s+/g, ' ').trim();
const userRow = (username) => cy.contains('#users-body td.user-username', new RegExp(`^${username}$`)).closest('tr');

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

// The page needs a moment to react, so a wrong change after Cancel is not missed.
When('I wait {int} seconds for the page to react', (seconds) => cy.wait(seconds * 1000));

Then('the user {string} should have a {word} {string} badge and only the button {string}', (username, color, badge, button) => {
  const badgeClass = { green: 'text-bg-success', grey: 'text-bg-secondary' }[color];
  userRow(username).should(($row) => {
    expect(clean($row.find('.badge').text()), 'badge').to.eq(badge);
    expect($row.find('.badge')[0].className, 'badge color').to.include(badgeClass);
    expect([...$row[0].querySelectorAll('a, button')].map((b) => clean(b.textContent)), 'buttons').to.deep.eq([button]);
  });
});

Then('the user list should contain exactly these usernames:', (table) => {
  cy.byTestId('users-table').find('tbody td.user-username').should(($cells) => {
    expect([...$cells].map((cell) => clean(cell.textContent))).to.have.members(table.raw().flat());
  });
});

Then('each Registered Date should show the Sri Lanka date', () => {
  const format = new Intl.DateTimeFormat('en-GB', {
    timeZone: 'Asia/Colombo', day: '2-digit', month: 'short', year: 'numeric',
  });
  cy.get('#users-body tr').should(($rows) => {
    [...$rows].forEach(({ cells }) => {
      const registered = cells[3];
      const expected = format.format(new Date(registered.title));
      expect(clean(registered.textContent), cells[0].textContent).to.eq(expected);
    });
  });
});

Then('the user table should have no user rows', () => {
  // The empty message occupies a single row spanning the table.
  cy.get('#users-body tr').should('have.length', 1)
    .find('td').should('have.length', 1).and('have.attr', 'data-testid', 'users-empty');
});

Then('there should be no Edit, Delete or Reset Password actions', () => {
  cy.contains('a, button', /^\s*(Edit|Delete|Reset Password)\s*$/i).should('not.exist');
});

Then('no confirmation dialog should be open', () => {
  cy.get('.modal.show').should('not.exist');
});
