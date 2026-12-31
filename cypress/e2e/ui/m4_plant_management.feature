@ui @M4
Feature: M4 Plant Management (UI)

  Background:
    Given main category "Indoor" exists
    And sub-category "Foliage" exists under "Indoor"
    And sub-category "Succulent" exists under "Indoor"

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
