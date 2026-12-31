@ui @M4
Feature: M4 Plant Management (UI)

  Background:
    Given main category "Indoor" exists
    And sub-category "Foliage" exists under "Indoor"
    And sub-category "Succulent" exists under "Indoor"

  @M4-UI-01
  Scenario: M4-UI-01 The plant list shows its columns, two-decimal prices and name order by default
    Given main category "Outdoor" exists
    And sub-category "Palms" exists under "Outdoor"
    And these plants exist:
      | name        | category  | price | quantity |
      | Snake Plant | Foliage   | 12.50 | 10       |
      | Aloe Vera   | Succulent | 7.00  | 3        |
      | Areca Palm  | Palms     | 25.00 | 6        |
    And I am logged in to the Admin App
    When I open the page "/admin/plants"
    Then the list should have these columns:
      | Name     |
      | Category |
      | Price    |
      | Quantity |
      | Actions  |
    And the list should show only these names in this order:
      | Aloe Vera   |
      | Areca Palm  |
      | Snake Plant |
    And the list should show these rows:
      | Name        | Price |
      | Aloe Vera   | 7.00  |
      | Areca Palm  | 25.00 |
      | Snake Plant | 12.50 |
    And "add-plant" should show "Add Plant"
    And every row in the list should have the buttons "Edit" and "Delete"

  # Fails because of BUG-009: quantity 5 also shows the "Low" badge
  @M4-UI-02 @known-bug @BUG-009
  Scenario: M4-UI-02 The "Low" badge is shown only for plants with quantity below 5
    Given these plants exist:
      | name       | category  | price | quantity |
      | Jade Plant | Succulent | 15.00 | 0        |
      | Pothos     | Foliage   | 8.50  | 4        |
      | ZZ Plant   | Foliage   | 20.00 | 5        |
    And I am logged in to the Admin App
    When I open the page "/admin/plants"
    Then the "Jade Plant" row should have the "Low" badge
    And the "Pothos" row should have the "Low" badge
    And the "ZZ Plant" row should not have the "Low" badge

  @M4-UI-03
  Scenario: M4-UI-03 Search finds part of a name in any letter case, or shows "No plants found"
    Given main category "Outdoor" exists
    And sub-category "Palms" exists under "Outdoor"
    And these plants exist:
      | name        | category  | price | quantity |
      | Snake Plant | Foliage   | 12.50 | 10       |
      | Aloe Vera   | Succulent | 7.00  | 3        |
      | Areca Palm  | Palms     | 25.00 | 6        |
    And I am logged in to the Admin App
    When I open the page "/admin/plants"
    Then the list should show only these names in this order:
      | Aloe Vera   |
      | Areca Palm  |
      | Snake Plant |
    When I enter "NAKE" in "plant-search"
    And I click "plant-search-button"
    Then the list should show only these names in this order:
      | Snake Plant |
    When I enter "Cactus" in "plant-search"
    And I click "plant-search-button"
    Then "plants-empty" should show "No plants found"

  # SRS v2.2: the main category option is named "All Indoor", and the filter works without a button
  @M4-UI-04
  Scenario: M4-UI-04 The category filter shows a sub-category, or all sub-categories of a main category
    Given main category "Outdoor" exists
    And sub-category "Palms" exists under "Outdoor"
    And these plants exist:
      | name        | category  | price | quantity |
      | Snake Plant | Foliage   | 12.50 | 10       |
      | Aloe Vera   | Succulent | 7.00  | 3        |
      | Areca Palm  | Palms     | 25.00 | 6        |
    And I am logged in to the Admin App
    When I open the page "/admin/plants"
    Then the list should show only these names in this order:
      | Aloe Vera   |
      | Areca Palm  |
      | Snake Plant |
    When I select "Foliage" in "plant-category-filter"
    Then the list should show only these names in this order:
      | Snake Plant |
    When I select "All Indoor" in "plant-category-filter"
    Then the list should show only these names in this order:
      | Aloe Vera   |
      | Snake Plant |

  @M4-UI-05
  Scenario: M4-UI-05 Admin adds a plant, and the Category dropdown has only sub-categories
    Given main category "Outdoor" exists
    And sub-category "Palms" exists under "Outdoor"
    And I am logged in to the Admin App
    When I open the page "/admin/plants"
    And I click "add-plant"
    Then I should be on the page "/admin/plants/add"
    And the options in "plant-category" should be:
      | Select a category |
      | Foliage           |
      | Succulent         |
      | Palms             |
    When I enter "Boston Fern" in "plant-name"
    And I select "Foliage" in "plant-category"
    And I enter "9.99" in "plant-price"
    And I enter "12" in "plant-quantity"
    And I click "plant-save"
    Then I should be on the page "/admin/plants"
    And I should see the message "Plant created successfully"
    And the list should show these rows:
      | Name        | Price |
      | Boston Fern | 9.99  |

  @M4-UI-06
  Scenario: M4-UI-06 Empty fields and a name of only spaces show a required message below each field
    Given I am logged in to the Admin App
    When I open the page "/admin/plants/add"
    And I enter "     " in "plant-name"
    And I click "plant-save"
    Then I should see the error "Plant name is required" below "plant-name"
    And I should see the error "Category is required" below "plant-category"
    And I should see the error "Price is required" below "plant-price"
    And I should see the error "Quantity is required" below "plant-quantity"
    And I should be on the page "/admin/plants/add"

  @M4-UI-07
  Scenario: M4-UI-07 Admin adds a plant with the lowest valid price and spaces around the name
    Given I am logged in to the Admin App
    When I open the page "/admin/plants/add"
    And I enter "  Ivy  " in "plant-name"
    And I select "Foliage" in "plant-category"
    And I enter "0.01" in "plant-price"
    And I enter "0" in "plant-quantity"
    And I click "plant-save"
    Then I should be on the page "/admin/plants"
    And I should see the message "Plant created successfully"
    And the list should show these rows:
      | Name | Price | Quantity |
      | Ivy  | 0.01  | 0        |

  # SRS v2.2: prices are shown with a thousands separator
  @M4-UI-08
  Scenario: M4-UI-08 Admin adds a plant with a name of 25 characters and the highest valid price
    Given I am logged in to the Admin App
    When I open the page "/admin/plants/add"
    And I enter "Fiddle Leaf Fig Variegata" in "plant-name"
    And I select "Foliage" in "plant-category"
    And I enter "10000.00" in "plant-price"
    And I enter "1" in "plant-quantity"
    And I click "plant-save"
    Then I should be on the page "/admin/plants"
    And I should see the message "Plant created successfully"
    And the list should show these rows:
      | Name                      | Price     | Quantity |
      | Fiddle Leaf Fig Variegata | 10,000.00 | 1        |

  # Fails because of BUG-007: price 0 is accepted. The price is checked last, so the other checks run first
  @M4-UI-09 @known-bug @BUG-007
  Scenario: M4-UI-09 A short name, price 0 and a negative quantity show an error below each field
    Given I am logged in to the Admin App
    When I open the page "/admin/plants/add"
    And I enter "Ti" in "plant-name"
    And I select "Foliage" in "plant-category"
    And I enter "0" in "plant-price"
    And I enter "-1" in "plant-quantity"
    And I click "plant-save"
    Then I should see the error "Plant name must be between 3 and 25 characters" below "plant-name"
    And I should see the error "Quantity cannot be negative" below "plant-quantity"
    And I should see no error below "plant-category"
    And I should be on the page "/admin/plants/add"
    And I should see the error "Price must be greater than 0" below "plant-price"

  @M4-UI-10
  Scenario: M4-UI-10 A quantity with decimals is rejected
    Given I am logged in to the Admin App
    When I open the page "/admin/plants/add"
    And I enter "Calathea" in "plant-name"
    And I select "Foliage" in "plant-category"
    And I enter "18.00" in "plant-price"
    And I enter "2.5" in "plant-quantity"
    And I click "plant-save"
    Then I should see the error "Quantity must be a whole number" below "plant-quantity"
    And I should be on the page "/admin/plants/add"

  @M4-UI-11
  Scenario: M4-UI-11 Admin edits the price and quantity of a plant
    Given these plants exist:
      | name        | category | price | quantity |
      | Snake Plant | Foliage  | 12.50 | 10       |
    And I am logged in to the Admin App
    When I open the page "/admin/plants"
    And I click "Edit" in the "Snake Plant" row
    Then I should be on the page "/admin/plants/edit/{plant:Snake Plant}"
    When I enter "15.75" in "plant-price"
    And I enter "4" in "plant-quantity"
    And I click "plant-save"
    Then I should be on the page "/admin/plants"
    And I should see the message "Plant updated successfully"
    And the list should show these rows:
      | Name        | Price | Quantity |
      | Snake Plant | 15.75 | 4        |
    And the "Snake Plant" row should have the "Low" badge

  @M4-UI-12
  Scenario: M4-UI-12 The Edit page of a plant that does not exist shows "Plant not found"
    Given I am logged in to the Admin App
    When I open the page "/admin/plants/edit/999999"
    Then "plant-not-found" should show "Plant not found"

  @M4-UI-13
  Scenario: M4-UI-13 Cancel goes back to the plant list without saving
    Given main category "Outdoor" exists
    And sub-category "Palms" exists under "Outdoor"
    And these plants exist:
      | name        | category  | price | quantity |
      | Snake Plant | Foliage   | 12.50 | 10       |
      | Aloe Vera   | Succulent | 7.00  | 3        |
      | Areca Palm  | Palms     | 25.00 | 6        |
    And I am logged in to the Admin App
    When I open the page "/admin/plants/add"
    And I enter "Parlor Palm" in "plant-name"
    And I select "Palms" in "plant-category"
    And I enter "30.00" in "plant-price"
    And I enter "5" in "plant-quantity"
    And I click "plant-cancel"
    Then I should be on the page "/admin/plants"
    And the list should show only these names in this order:
      | Aloe Vera   |
      | Areca Palm  |
      | Snake Plant |
    When I enter "Parlor Palm" in "plant-search"
    And I click "plant-search-button"
    Then "plants-empty" should show "No plants found"

  @M4-UI-14
  Scenario: M4-UI-14 Admin confirms the prompt and deletes a plant that has no sales
    Given main category "Outdoor" exists
    And sub-category "Palms" exists under "Outdoor"
    And these plants exist:
      | name        | category  | price | quantity |
      | Snake Plant | Foliage   | 12.50 | 10       |
      | Aloe Vera   | Succulent | 7.00  | 3        |
      | Areca Palm  | Palms     | 25.00 | 6        |
    And I am logged in to the Admin App
    When I open the page "/admin/plants"
    And I click "Delete" in the "Areca Palm" row
    Then the dialog should show 'Are you sure you want to delete the plant "Areca Palm"?'
    When I confirm the dialog
    Then I should see the message "Plant deleted successfully"
    And the list should show only these names in this order:
      | Aloe Vera   |
      | Snake Plant |

  @M4-UI-15
  Scenario: M4-UI-15 A plant with a sales record cannot be deleted
    Given these plants exist:
      | name        | category | price | quantity |
      | Snake Plant | Foliage  | 12.50 | 10       |
    And an Admin sale of 2 "Snake Plant" exists
    And I am logged in to the Admin App
    When I open the page "/admin/plants"
    And I click "Delete" in the "Snake Plant" row
    And I confirm the dialog
    Then I should see the message "Plant cannot be deleted because it has sales records."
    And the list should show only these names in this order:
      | Snake Plant |

  # Orange is rgb(253, 126, 20)
  @M4-UI-16
  Scenario: M4-UI-16 A Guest sees the new price and stock after the Admin changes the plant
    Given these plants exist:
      | name        | category | price | quantity |
      | Snake Plant | Foliage  | 12.50 | 10       |
    And I am logged in to the Admin App
    When I open the page "/admin/plants/edit/{plant:Snake Plant}"
    And I enter "15.75" in "plant-price"
    And I enter "4" in "plant-quantity"
    And I click "plant-save"
    Then I should see the message "Plant updated successfully"
    Given I use the Client App as a Guest
    When I open the page "/client/plants/{plant:Snake Plant}"
    Then "plant-price" should show "15.75"
    And "stock-badge" should show "Only 4 left"
    And the background color of "stock-badge" should be "rgb(253, 126, 20)"

  @M4-UI-17
  Scenario: M4-UI-17 Admin sorts the plant list by quantity from low to high
    Given these plants exist:
      | name        | category  | price | quantity |
      | Snake Plant | Foliage   | 12.50 | 10       |
      | Aloe Vera   | Succulent | 7.00  | 3        |
      | Jade Plant  | Succulent | 15.00 | 0        |
    And I am logged in to the Admin App
    When I open the page "/admin/plants"
    Then the list should show only these names in this order:
      | Aloe Vera   |
      | Jade Plant  |
      | Snake Plant |
    When I click the column header "Quantity"
    Then the list should show only these names in this order:
      | Jade Plant  |
      | Aloe Vera   |
      | Snake Plant |
    And the list should show these rows:
      | Name        | Quantity |
      | Jade Plant  | 0        |
      | Aloe Vera   | 3        |
      | Snake Plant | 10       |
