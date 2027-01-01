import { When, Then } from '@badeball/cypress-cucumber-preprocessor';
import { fillIds, store } from '../store';

const clean = (text) => text.replace(/\s+/g, ' ').trim();
const read = (path) => path.split('.').reduce((value, key) => (value == null ? undefined : value[key]), store.response.body);

function toValue(cell) {
  const text = fillIds(cell);
  try {
    return JSON.parse(text);
  } catch {
    return text;
  }
}

function plantCard(name) {
  const exact = new RegExp(`^\\s*${Cypress._.escapeRegExp(name)}\\s*$`);
  return cy.byTestId('plant-grid').contains('.plant-name', exact).closest('.plant-card');
}

// ---------- M5 API steps ----------

Then('the newly registered Client {string} with password {string} should be able to log in and access {string}',
  (username, password, path) => {
    cy.api({
      method: 'POST',
      url: '/api/client/public/auth/login',
      body: { username, password },
    }).then((loginRes) => {
      expect(loginRes.status, `login status of "${username}", body: ${JSON.stringify(loginRes.body)}`).to.eq(200);
      const token = loginRes.body.data.token;
      expect(token, 'login token').to.be.a('string').and.not.be.empty;
      cy.api({ method: 'GET', url: path, token }).then((meRes) => {
        expect(meRes.status, `GET ${path} status`).to.eq(200);
        expect(meRes.body.data.username).to.eq(username);
      });
    });
  });

Then('the response list {string} should have no {string} field', (path, field) => {
  cy.then(() => {
    const items = read(path);
    expect(items, path).to.be.an('array').and.not.be.empty;
    items.forEach((item, index) => {
      expect(item, `${path}[${index}]`).to.not.have.property(field);
    });
  });
});

Then('the response list {string} should contain these items in order:', (path, table) => {
  cy.then(() => {
    const expectedRows = table.hashes();
    const items = read(path);
    expect(items, path).to.have.length(expectedRows.length);
    expectedRows.forEach((expected, index) => {
      Object.entries(expected).forEach(([key, rawValue]) => {
        expect(items[index][key], `${path}[${index}].${key}`).to.deep.eq(toValue(rawValue));
      });
    });
  });
});

Then('the response category tree should be:', (table) => {
  cy.then(() => {
    const expected = table.hashes().map((row) => ({
      name: row.main,
      subCategories: row.subCategories ? row.subCategories.split(',').map((s) => s.trim()) : [],
    }));
    const actual = read('data').map((cat) => ({
      name: cat.name,
      subCategories: (cat.subCategories || []).map((sub) => sub.name),
    }));
    expect(actual, 'category tree').to.deep.eq(expected);
  });
});

// ---------- M5 UI registration steps ----------

Then('the registration form should show its title, mandatory markers, hints and login link', () => {
  cy.byTestId('register-title').should('be.visible').and('contain.text', 'Create an account');
  ['fullName', 'email', 'username', 'password', 'confirmPassword'].forEach((field) => {
    cy.get(`label[for="${field}"] .text-danger`).should('be.visible').and('contain.text', '*');
  });
  cy.byTestId('register-form').should('contain.text', '4 to 20 characters: letters, numbers and underscores.');
  cy.byTestId('register-form').should('contain.text', '8 to 20 characters, with an uppercase letter, a lowercase letter and a number.');
  cy.byTestId('login-link').should('be.visible').and('contain.text', 'Log in');
  cy.byTestId('register-form').parent().should('contain.text', 'Already have an account?');
});

Then('{string} should be a masked password field', (field) => {
  cy.byTestId(field).should('have.attr', 'type', 'password');
});

Then('the Client header should show Guest actions', () => {
  cy.byTestId('header-login').should('be.visible');
  cy.byTestId('header-register').should('be.visible');
  cy.byTestId('header-username').should('not.exist');
});

Then('I should see the alert message {string} in {string}', (message, container) => {
  cy.byTestId(container).find('.alert').should(($alert) => {
    expect(clean($alert.text())).to.eq(message);
  });
});

Then('the Client header should show logged-in user {string}', (username) => {
  cy.byTestId('header-username').should('be.visible').and('have.text', username);
  cy.byTestId('header-my-purchases').should('be.visible');
  cy.byTestId('header-logout').should('be.visible');
});

Then('{string} should not exist on the page', (element) => {
  cy.byTestId(element).should('not.exist');
});

// ---------- M5 UI catalog & plant details steps ----------

Then('the catalog should show only these plants in this order:', (table) => {
  const expected = table.raw().flat();
  cy.byTestId('plant-grid').find('.plant-name').should(($names) => {
    expect([...$names].map((el) => clean(el.textContent))).to.deep.eq(expected);
  });
});

Then('every plant card should show its name, category, price, stock badge and Buy button', () => {
  cy.byTestId('plant-grid').find('.plant-card').should(($cards) => {
    expect($cards.length).to.be.greaterThan(0);
    $cards.each((_, card) => {
      const $card = Cypress.$(card);
      expect(clean($card.find('.plant-name').text())).to.not.be.empty;
      expect(clean($card.find('.plant-category').text())).to.not.be.empty;
      expect(clean($card.find('.plant-price').text())).to.not.be.empty;
      expect(clean($card.find('.stock-badge').text())).to.not.be.empty;
      expect($card.find('.btn-buy').length).to.eq(1);
    });
  });
});

Then('the plant card for {string} should show price {string}', (name, price) => {
  plantCard(name).find('.plant-price').should(($price) => {
    expect(clean($price.text())).to.eq(price);
  });
});

Then('the plant card for {string} should have badge {string} with class {string} and Buy {word}',
  (name, badge, badgeClass, state) => {
    plantCard(name).within(() => {
      cy.get('.stock-badge').should('be.visible').and('have.class', badgeClass).and(($el) => {
        expect(clean($el.text())).to.eq(badge);
      });
      cy.get('.btn-buy').should(state === 'disabled' ? 'be.disabled' : 'be.enabled');
    });
  });

When('I click Buy on the plant card for {string}', (name) => {
  plantCard(name).find('.btn-buy').click();
});

When('I open the plant details for {string} from the catalog', (name) => {
  plantCard(name).find('.plant-name').click();
});

Then('the URL query param {string} should equal {string}', (param, expected) => {
  cy.then(() => {
    cy.location('search').should((search) => {
      const params = new URLSearchParams(search);
      expect(params.get(param), `query param ${param}`).to.eq(fillIds(expected));
    });
  });
});

Then('the catalog URL should preserve search {string}, category {string}, sort {string} and page {int}',
  (search, categoryName, sort, page) => {
    const [sortBy, sortDir] = sort.split('-');
    cy.then(() => {
      const expectedCategoryId = String(fillIds(`{category:${categoryName}}`));
      cy.location('search').should((query) => {
        const params = new URLSearchParams(query);
        expect(params.get('search'), 'search').to.eq(search);
        expect(params.get('categoryId'), 'categoryId').to.eq(expectedCategoryId);
        expect(params.get('sortBy'), 'sortBy').to.eq(sortBy);
        expect(params.get('sortDir'), 'sortDir').to.eq(sortDir);
        expect(params.get('page'), 'page').to.eq(String(page));
      });
      cy.byTestId('catalog-search').should('have.value', search);
      cy.byTestId('catalog-category-filter').should('have.value', expectedCategoryId);
      cy.byTestId('catalog-sort').should('have.value', sort);
    });
  });

Then('the catalog should show no plants and the empty message {string}', (message) => {
  cy.byTestId('plant-grid').find('.plant-card').should('not.exist');
  cy.byTestId('catalog-empty').should('be.visible').and(($el) => {
    expect(clean($el.text())).to.eq(message);
  });
});

Then('the plant details should show badge {string} with class {string} and enabled Buy button', (badge, badgeClass) => {
  cy.byTestId('stock-badge').should('be.visible').and('have.class', badgeClass).and(($el) => {
    expect(clean($el.text())).to.eq(badge);
  });
  cy.byTestId('buy-button').should('be.visible').and('be.enabled');
});

Then('the plant not found card should show {string} and {string}', (title, description) => {
  cy.byTestId('plant-not-found').should('be.visible');
  cy.byTestId('not-found-message').should('be.visible').and(($el) => {
    expect(clean($el.text())).to.eq(title);
  });
  cy.byTestId('plant-not-found').should('contain.text', description);
});
