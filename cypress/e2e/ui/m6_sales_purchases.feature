@ui @M6
Feature: M6 Sales and Purchases (UI)

  Background:
    Given main category "Indoor" exists
    And sub-category "Foliage" exists under "Indoor"

  @M6-UI-01
  Scenario: M6-UI-01 Sell Plant lists only in-stock plants in name order
    Given these plants exist:
      | name        | category | price | quantity |
      | Aloe Vera   | Foliage  | 8.50  | 12       |
      | Boston Fern | Foliage  | 12.00 | 1        |
      | Peace Lily  | Foliage  | 20.00 | 0        |
      | Snake Plant | Foliage  | 15.00 | 5        |
    And I am logged in to the Admin App
    When I open the page "/admin/sales"
    And I click "sell-plant"
    Then I should be on the page "/admin/sales/new"
    And the sale plant options should appear in this order:
      | Select a plant          |
      | Aloe Vera (Stock: 12)   |
      | Boston Fern (Stock: 1)  |
      | Snake Plant (Stock: 5)  |
    And the sales field "sell-quantity" should have value ""

  @M6-UI-02
  Scenario: M6-UI-02 Selling as Admin updates Sales and available stock
    Given these plants exist:
      | name        | category | price | quantity |
      | Snake Plant | Foliage  | 15.00 | 5        |
    And I am logged in to the Admin App
    When I open the page "/admin/sales/new"
    And I select "Snake Plant (Stock: 5)" in "sell-plant-select"
    And I enter "2" in "sell-quantity"
    And I click "sell-submit"
    Then I should be on the page "/admin/sales"
    And I should see the message "Sale completed successfully"
    And the "sales-table" should list only these transactions:
      | plant       | quantity | total | customer |
      | Snake Plant | 2        | 30.00 | Admin    |
    And the Admin customer should be shown as a grey badge
    And the "sales-table" should show the transaction time in Sri Lanka time
    When I open the page "/admin/sales/new"
    Then the sale plant options should appear in this order:
      | Select a plant         |
      | Snake Plant (Stock: 3) |

  @M6-UI-03
  Scenario: M6-UI-03 Sell Plant rejects a negative quantity
    Given these plants exist:
      | name        | category | price | quantity |
      | Snake Plant | Foliage  | 15.00 | 5        |
    And I am logged in to the Admin App
    When I open the page "/admin/sales/new"
    And I select "Snake Plant (Stock: 5)" in "sell-plant-select"
    And I enter "-1" in "sell-quantity"
    And I click "sell-submit"
    Then I should be on the page "/admin/sales/new"
    And I should see the error "Quantity must be greater than 0" below "sell-quantity"
    And the sale plant options should appear in this order:
      | Select a plant         |
      | Snake Plant (Stock: 5) |
    When I open the page "/admin/sales"
    Then the "sales-table" should be empty with message "No sales found"

  @M6-UI-04
  Scenario: M6-UI-04 Both empty Sell Plant fields are required
    Given these plants exist:
      | name        | category | price | quantity |
      | Snake Plant | Foliage  | 15.00 | 5        |
    And I am logged in to the Admin App
    When I open the page "/admin/sales/new"
    And I click "sell-submit"
    Then I should be on the page "/admin/sales/new"
    And I should see the error "Plant is required" below "sell-plant"
    And I should see the error "Quantity is required" below "sell-quantity"

  @M6-UI-05
  Scenario: M6-UI-05 Deleting an Admin sale restores stock
    Given these plants exist:
      | name        | category | price | quantity |
      | Snake Plant | Foliage  | 15.00 | 5        |
    And an Admin sale of 2 "Snake Plant" exists
    And I am logged in to the Admin App
    When I open the page "/admin/sales"
    And I click "Delete" in the "Snake Plant" row
    Then the sales delete dialog should ask to delete 2 "Snake Plant" sold to "Admin"
    When I confirm the dialog
    Then I should see the message "Sale deleted successfully"
    And the "sales-table" should be empty with message "No sales found"
    When I open the page "/admin/plants"
    Then the list should show these rows:
      | Name        | Quantity |
      | Snake Plant | 5        |

  @M6-UI-06
  Scenario: M6-UI-06 Sales has an empty state and a Sell Plant action
    Given I am logged in to the Admin App
    When I open the page "/admin/sales"
    Then the "sales-table" should be empty with message "No sales found"
    And the sales control "sell-plant" should be visible

  @M6-UI-07
  Scenario: M6-UI-07 Searching for admin returns only Admin sales
    Given these plants exist:
      | name        | category | price | quantity |
      | Snake Plant | Foliage  | 15.00 | 5        |
      | Aloe Vera   | Foliage  | 8.50  | 12       |
    And an Admin sale of 2 "Snake Plant" exists
    And the default Client has bought 1 "Aloe Vera"
    And I am logged in to the Admin App
    When I open the page "/admin/sales"
    Then the sales control "sale-customer-type" should have selected option "All"
    When I enter "admin" in "sale-search"
    And I click "sale-search-button"
    Then the "sales-table" should list only these transactions:
      | plant       | quantity | total | customer |
      | Snake Plant | 2        | 30.00 | Admin    |

  @M6-UI-08
  Scenario: M6-UI-08 An existing sale retains the price at the time of sale
    Given these plants exist:
      | name        | category | price | quantity |
      | Snake Plant | Foliage  | 15.00 | 5        |
    And an Admin sale of 2 "Snake Plant" exists
    And I am logged in to the Admin App
    When I open the page "/admin/plants/edit/{plant:Snake Plant}"
    And I enter "20.00" in "plant-price"
    And I click "plant-save"
    Then I should be on the page "/admin/plants"
    And the list should show these rows:
      | Name        | Price |
      | Snake Plant | 20.00 |
    When I open the page "/admin/sales"
    Then the "sales-table" should list only these transactions:
      | plant       | quantity | total | customer |
      | Snake Plant | 2        | 30.00 | Admin    |

  @M6-UI-09
  Scenario: M6-UI-09 Buy Plant shows details and recalculates the total
    Given these plants exist:
      | name        | category | price | quantity |
      | Snake Plant | Foliage  | 15.00 | 5        |
    And I am logged in to the Client App
    When I open the page "/client/plants/{plant:Snake Plant}/buy"
    Then "buy-plant-name" should show "Snake Plant"
    And "buy-unit-price" should show "15.00"
    And "buy-available-stock" should show "5"
    And the sales field "buy-quantity" should have value "1"
    And "buy-total-price" should show "15.00"
    When I enter "3" in "buy-quantity"
    Then "buy-total-price" should show "45.00"

  @M6-UI-10 @known-bug @BUG-001 @BUG-008
  Scenario: M6-UI-10 A purchase appears in My Purchases and reduces stock
    Given these plants exist:
      | name        | category | price | quantity |
      | Snake Plant | Foliage  | 15.00 | 5        |
    And I am logged in to the Client App
    When I open the page "/client/plants/{plant:Snake Plant}/buy"
    And I enter "2" in "buy-quantity"
    And I click "confirm-purchase"
    Then I should be on the page "/client/purchases"
    And I should see the message "Purchase completed successfully."
    And the "purchases-table" should list only these transactions:
      | plant       | quantity | unit price | total |
      | Snake Plant | 2        | 15.00      | 30.00 |
    And the purchase time and remaining stock for "Snake Plant" should be correct with stock 3

  @M6-UI-11
  Scenario: M6-UI-11 An out-of-stock plant cannot be bought by direct URL
    Given these plants exist:
      | name       | category | price | quantity |
      | Peace Lily | Foliage  | 20.00 | 0        |
    And I am logged in to the Client App
    When I open the page "/client/plants/{plant:Peace Lily}/buy"
    Then "out-of-stock-message" should show "This plant is out of stock"
    And the out-of-stock banner should be displayed inside the Buy Plant card
    And the sales control "confirm-purchase" should be disabled

  @M6-UI-12
  Scenario: M6-UI-12 Purchase confirmation rechecks stock after an Admin sale
    Given these plants exist:
      | name        | category | price | quantity |
      | Snake Plant | Foliage  | 15.00 | 5        |
    And I am logged in to the Client App
    When I open the page "/client/plants/{plant:Snake Plant}/buy"
    Then "buy-available-stock" should show "5"
    When I enter "4" in "buy-quantity"
    And an Admin sale of 3 "Snake Plant" exists
    And I click "confirm-purchase"
    Then I should be on the page "/client/plants/{plant:Snake Plant}/buy"
    And I should see the error "Only 2 items available in stock" below "buy-quantity"
    And "buy-available-stock" should show "2"
    When I open the page "/client/purchases"
    Then the "purchases-table" should be empty with message "You have not made any purchases yet."
    And Admin records should show "Snake Plant" with stock 2

  @M6-UI-13
  Scenario: M6-UI-13 My Purchases has an empty state and a Browse plants link
    Given Client "nimal01" exists with password "Nimal@123"
    And I am logged in to the Client App as "nimal01" with password "Nimal@123"
    When I open the page "/client/purchases"
    Then the "purchases-table" should be empty with message "You have not made any purchases yet."
    And the Browse plants link should lead to the Plant Catalog

  @M6-UI-14 @known-bug @BUG-002 @BUG-008
  Scenario: M6-UI-14 My Purchases shows the purchase time and no edit or cancel actions
    Given these plants exist:
      | name        | category | price | quantity |
      | Snake Plant | Foliage  | 15.00 | 5        |
      | Aloe Vera   | Foliage  | 8.50  | 12       |
    And the default Client has bought 2 "Snake Plant"
    And the last purchase was recorded at "2026-11-26T04:12:00Z"
    And Client "nimal01" exists with password "Nimal@123"
    And Client "nimal01" with password "Nimal@123" has bought 1 "Aloe Vera"
    And I am logged in to the Client App
    When I open the page "/client/purchases"
    Then the "purchases-table" should list only these transactions:
      | plant       | quantity | unit price | total |
      | Snake Plant | 2        | 15.00      | 30.00 |
    And purchase rows should have no Edit or Cancel actions
    And the "purchases-table" should show "26 Nov 2026, 09:42" as the transaction time

  @M6-UI-15
  Scenario: M6-UI-15 Cancelling returns to plant details without buying
    Given these plants exist:
      | name        | category | price | quantity |
      | Snake Plant | Foliage  | 15.00 | 5        |
    And I am logged in to the Client App
    When I open the page "/client/plants/{plant:Snake Plant}/buy"
    Then "buy-available-stock" should show "5"
    When I enter "2" in "buy-quantity"
    And I click "cancel-purchase"
    Then I should be on the page "/client/plants/{plant:Snake Plant}"
    And no purchase success message should be displayed
    When I open the page "/client/purchases"
    Then the "purchases-table" should be empty with message "You have not made any purchases yet."
    When I open the page "/client/plants/{plant:Snake Plant}/buy"
    Then "buy-available-stock" should show "5"

  @M6-UI-16
  Scenario: M6-UI-16 Buy Plant rejects a quantity above available stock
    Given these plants exist:
      | name        | category | price | quantity |
      | Snake Plant | Foliage  | 15.00 | 5        |
    And I am logged in to the Client App
    When I open the page "/client/plants/{plant:Snake Plant}/buy"
    And I enter "6" in "buy-quantity"
    And I click "confirm-purchase"
    Then I should be on the page "/client/plants/{plant:Snake Plant}/buy"
    And I should see the error "Only 5 items available in stock" below "buy-quantity"
    When I open the page "/client/purchases"
    Then the "purchases-table" should be empty with message "You have not made any purchases yet."

  @M6-UI-17
  Scenario: M6-UI-17 The Client customer filter excludes Admin sales
    Given these plants exist:
      | name        | category | price | quantity |
      | Snake Plant | Foliage  | 15.00 | 5        |
      | Aloe Vera   | Foliage  | 8.50  | 12       |
    And an Admin sale of 2 "Snake Plant" exists
    And the default Client has bought 1 "Aloe Vera"
    And I am logged in to the Admin App
    When I open the page "/admin/sales"
    And I select "Client" in "sale-customer-type"
    Then the "sales-table" should list only these transactions:
      | plant     | quantity | total | customer |
      | Aloe Vera | 1        | 8.50  | user     |
