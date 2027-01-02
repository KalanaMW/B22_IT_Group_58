@ui @M2
Feature: M2 Dashboard and User Management (UI)

  @M2-UI-01
  Scenario: M2-UI-01 Dashboard shows the stock, sales and Client totals
    Given these Clients are registered in this order:
      | username | password  | full name    | email          |
      | nimal_01 | Nimal@123 | Nimal Perera | nimal@test.com |
      | kamal_02 | Kamal@123 | Kamal Silva  | kamal@test.com |
    And Client "kamal_02" is deactivated
    And main category "Indoor" exists
    And sub-category "Fern" exists under "Indoor"
    And main category "Outdoor" exists
    And sub-category "Cactus" exists under "Outdoor"
    And sub-category "Palm" exists under "Outdoor"
    And these plants exist:
      | name        | category | price | quantity |
      | Peace Lily  | Fern     | 30.00 | 5        |
      | Aloe Vera   | Cactus   | 10.00 | 0        |
      | Snake Plant | Fern     | 25.50 | 5        |
      | Money Plant | Palm     | 30.00 | 13       |
    And an Admin sale of 1 "Snake Plant" exists
    And "nimal_01" with password "Nimal@123" made a purchase of 1 "Money Plant"
    And I am logged in to the Admin App
    When I open the page "/admin/dashboard"
    Then I should be on the page "/admin/dashboard"
    And "dashboard-main-categories" should show "2"
    And "dashboard-sub-categories" should show "3"
    And "dashboard-total-plants" should show "4"
    And "dashboard-low-stock" should show "2"
    And "dashboard-total-sales" should show "2"
    And "dashboard-total-revenue" should show "55.50"
    And "dashboard-total-users" should show "3"
    And "dashboard-active-users" should show "2"
    And "dashboard-inactive-users" should show "1"
    And only "Dashboard" should be highlighted in the navigation menu

  @M2-UI-02
  Scenario: M2-UI-02 Zero sales and two-decimal revenue match the empty Sales page
    Given I am logged in to the Admin App
    When I open the page "/admin/dashboard"
    Then "dashboard-total-sales" should show "0"
    And "dashboard-total-revenue" should show "0.00"
    When I open the page "/admin/sales"
    Then "sales-empty" should show "No sales found"

  @M2-UI-03
  Scenario: M2-UI-03 Dashboard counts match the filtered lists after deactivation
    Given these Clients are registered in this order:
      | username | password  | full name      | email          |
      | nimal_01 | Nimal@123 | Nimal Perera   | nimal@test.com |
      | kamal_02 | Kamal@123 | Kamal Silva    | kamal@test.com |
      | sunil_03 | Sunil@123 | Sunil Fernando | sunil@shop.lk  |
    And Client "kamal_02" is deactivated
    And I am logged in to the Admin App
    When I open the page "/admin/dashboard"
    Then "dashboard-total-users" should show "4"
    And "dashboard-active-users" should show "3"
    And "dashboard-inactive-users" should show "1"
    When I open the page "/admin/users"
    And I click "Deactivate" in the "nimal_01" row
    Then "confirm-ok" should show "Deactivate"
    When I confirm the dialog
    Then I should see the message "User deactivated successfully."
    When I open the page "/admin/dashboard"
    Then "dashboard-total-users" should show "4"
    And "dashboard-active-users" should show "2"
    And "dashboard-inactive-users" should show "2"
    When I open the page "/admin/users"
    And I select "Active" in "user-status-filter"
    Then the user list should contain exactly these usernames:
      | sunil_03 |
      | user     |
    When I select "Inactive" in "user-status-filter"
    Then the user list should contain exactly these usernames:
      | kamal_02 |
      | nimal_01 |
    When I select "All" in "user-status-filter"
    Then the user list should contain exactly these usernames:
      | nimal_01 |
      | kamal_02 |
      | sunil_03 |
      | user     |

  @M2-UI-04
  Scenario: M2-UI-04 Users opens with all Clients listed newest first
    Given these Clients are registered in this order:
      | username | password  | full name      | email          |
      | nimal_01 | Nimal@123 | Nimal Perera   | nimal@test.com |
      | kamal_02 | Kamal@123 | Kamal Silva    | kamal@test.com |
      | sunil_03 | Sunil@123 | Sunil Fernando | sunil@shop.lk  |
    And Client "kamal_02" is deactivated
    And I am logged in to the Admin App
    When I click "Users" in the navigation menu
    Then I should be on the page "/admin/users"
    And the sales control "user-status-filter" should have selected option "All"
    And the list should have these columns:
      | Username        |
      | Full Name       |
      | Email           |
      | Registered Date |
      | Status          |
      | Action          |
    And the list should show only these "Username" values in this order:
      | sunil_03 |
      | kamal_02 |
      | nimal_01 |
      | user     |
    And each Registered Date should show the Sri Lanka date
    And "admin" should not be in the list

  @M2-UI-05
  Scenario: M2-UI-05 A partial uppercase username finds Sunil alone
    Given these Clients are registered in this order:
      | username | password  | full name      | email          |
      | nimal_01 | Nimal@123 | Nimal Perera   | nimal@test.com |
      | kamal_02 | Kamal@123 | Kamal Silva    | kamal@test.com |
      | sunil_03 | Sunil@123 | Sunil Fernando | sunil@shop.lk  |
    And I am logged in to the Admin App
    When I open the page "/admin/users"
    And I enter "SUN" in "user-search"
    And I click "user-search-button"
    Then the list should show only these "Username" values in this order:
      | sunil_03 |
    And the list should show these rows:
      | Username | Full Name      | Email         |
      | sunil_03 | Sunil Fernando | sunil@shop.lk |
    And the "sunil_03" row should have the "Active" badge

  @M2-UI-06
  Scenario: M2-UI-06 An underscore in the search is literal
    Given these Clients are registered in this order:
      | username | password  | full name    | email           |
      | nimal_01 | Nimal@123 | Nimal Perera | nimal@test.com  |
      | nimalx01 | Nimal@123 | Nimal Silva  | nimalx@test.com |
    And I am logged in to the Admin App
    When I open the page "/admin/users"
    And I enter "nimal_" in "user-search"
    And I click "user-search-button"
    Then the list should show only these "Username" values in this order:
      | nimal_01 |
    And "nimalx01" should not be in the list

  @M2-UI-07
  Scenario: M2-UI-07 Searching for the Admin returns no users
    Given I am logged in to the Admin App
    When I open the page "/admin/users"
    And I enter "admin" in "user-search"
    And I click "user-search-button"
    Then "users-empty" should show "No users found"
    And the user table should have no user rows

  @M2-UI-08
  Scenario: M2-UI-08 Status badges and actions match each Client status
    Given these Clients are registered in this order:
      | username | password  | full name    | email          |
      | nimal_01 | Nimal@123 | Nimal Perera | nimal@test.com |
      | kamal_02 | Kamal@123 | Kamal Silva  | kamal@test.com |
    And Client "kamal_02" is deactivated
    And I am logged in to the Admin App
    When I open the page "/admin/users"
    Then the user "nimal_01" should have a green "Active" badge and only the button "Deactivate"
    And the user "kamal_02" should have a grey "Inactive" badge and only the button "Activate"
    And there should be no Edit, Delete or Reset Password actions

  @M2-UI-09
  Scenario: M2-UI-09 Confirming deactivation changes the badge and action
    Given these Clients are registered in this order:
      | username | password  | full name    | email          |
      | nimal_01 | Nimal@123 | Nimal Perera | nimal@test.com |
    And I am logged in to the Admin App
    When I open the page "/admin/users"
    And I click "Deactivate" in the "nimal_01" row
    Then the dialog should show "Are you sure you want to deactivate nimal_01?"
    And "confirm-ok" should show "Deactivate"
    When I confirm the dialog
    Then I should see the message "User deactivated successfully."
    And the user "nimal_01" should have a grey "Inactive" badge and only the button "Activate"

  @M2-UI-10 @known-bug @BUG-004
  Scenario: M2-UI-10 Cancelling deactivation keeps the Client Active after refresh
    Given these Clients are registered in this order:
      | username | password  | full name    | email          |
      | nimal_01 | Nimal@123 | Nimal Perera | nimal@test.com |
    And I am logged in to the Admin App
    When I open the page "/admin/users"
    And I click "Deactivate" in the "nimal_01" row
    Then the dialog should show "Are you sure you want to deactivate nimal_01?"
    When I cancel the dialog
    And I wait 2 seconds for the page to react
    Then I should see no message
    And the user "nimal_01" should have a green "Active" badge and only the button "Deactivate"
    When I open the page "/admin/users"
    Then I should see no message
    And the user "nimal_01" should have a green "Active" badge and only the button "Deactivate"

  @M2-UI-11
  Scenario: M2-UI-11 Activation takes effect without a confirmation prompt
    Given these Clients are registered in this order:
      | username | password  | full name   | email          |
      | kamal_02 | Kamal@123 | Kamal Silva | kamal@test.com |
    And Client "kamal_02" is deactivated
    And I am logged in to the Admin App
    When I open the page "/admin/users"
    And I click "Activate" in the "kamal_02" row
    Then no confirmation dialog should be open
    And I should see the message "User activated successfully."
    And the user "kamal_02" should have a green "Active" badge and only the button "Deactivate"

  @M2-UI-12
  Scenario: M2-UI-12 A stale user list reports a second deactivation
    Given these Clients are registered in this order:
      | username | password  | full name    | email          |
      | nimal_01 | Nimal@123 | Nimal Perera | nimal@test.com |
    And I am logged in to the Admin App
    When I open the page "/admin/users"
    Then the user "nimal_01" should have a green "Active" badge and only the button "Deactivate"
    Given Client "nimal_01" is deactivated
    When I click "Deactivate" in the "nimal_01" row
    Then "confirm-ok" should show "Deactivate"
    When I confirm the dialog
    Then I should see the message "User is already inactive"
    When I open the page "/admin/users"
    Then the user "nimal_01" should have a grey "Inactive" badge and only the button "Activate"

  @M2-UI-13
  Scenario: M2-UI-13 My Purchases signs out a newly deactivated Client
    Given these Clients are registered in this order:
      | username | password  | full name    | email          |
      | nimal_01 | Nimal@123 | Nimal Perera | nimal@test.com |
    And I am logged in to the Client App as "nimal_01" with password "Nimal@123"
    Then the header should show the Client "nimal_01"
    Given Client "nimal_01" is deactivated
    When I click "header-my-purchases"
    Then I should be on the Client login page with return page "/client/purchases"
    And I should see the alert message "Your account is inactive. Please contact support." in "login-alert"
    And I should not see "header-my-purchases"

  @M2-UI-14
  Scenario: M2-UI-14 A former Client can browse as a Guest but Buy requires login
    Given these Clients are registered in this order:
      | username | password  | full name   | email          |
      | kamal_02 | Kamal@123 | Kamal Silva | kamal@test.com |
    And main category "Indoor" exists
    And sub-category "Fern" exists under "Indoor"
    And these plants exist:
      | name       | category | price | quantity |
      | Peace Lily | Fern     | 30.00 | 5        |
    And I am logged in to the Client App as "kamal_02" with password "Kamal@123"
    And Client "kamal_02" is deactivated
    When I open the page "/client/plants"
    Then I should be on the page "/client/login"
    When I open the page "/client/plants"
    Then the Plant Catalog should list "Peace Lily"
    And the header should show the Guest links
    When I open the plant details for "Peace Lily" from the catalog
    Then "plant-name" should show "Peace Lily"
    When I click "buy-button"
    Then I should be on the page "/client/login"
    And the URL query param "returnTo" should equal "/client/plants/{plant:Peace Lily}/buy"

  @M2-UI-15
  Scenario: M2-UI-15 Reactivation preserves purchase history but requires a fresh login
    Given these Clients are registered in this order:
      | username | password  | full name    | email          |
      | nimal_01 | Nimal@123 | Nimal Perera | nimal@test.com |
    And main category "Indoor" exists
    And sub-category "Fern" exists under "Indoor"
    And these plants exist:
      | name       | category | price | quantity |
      | Peace Lily | Fern     | 30.00 | 5        |
    And "nimal_01" with password "Nimal@123" made a purchase of 1 "Peace Lily"
    And I am logged in to the Client App as "nimal_01" with password "Nimal@123"
    And I am logged in to the Admin App
    When I open the page "/admin/users"
    And I click "Deactivate" in the "nimal_01" row
    Then "confirm-ok" should show "Deactivate"
    When I confirm the dialog
    Then I should see the message "User deactivated successfully."
    When I open the page "/admin/sales"
    And I enter "nimal_01" in "sale-search"
    And I click "sale-search-button"
    Then the "sales-table" should list only these transactions:
      | plant      | customer |
      | Peace Lily | nimal_01 |
    When I open the page "/admin/users"
    And I click "Activate" in the "nimal_01" row
    Then I should see the message "User activated successfully."
    When I open the page "/client/purchases"
    Then I should be on the Client login page with return page "/client/purchases"
    Given I am logged in to the Client App as "nimal_01" with password "Nimal@123"
    When I open the page "/client/purchases"
    Then the "purchases-table" should list only these transactions:
      | plant      | quantity | total |
      | Peace Lily | 1        | 30.00 |

  @M2-UI-16
  Scenario: M2-UI-16 Eleven Clients appear newest first across two pages
    Given these Clients are registered in this order:
      | username | password   | full name    | email             |
      | client01 | Client@123 | Client One   | client01@test.com |
      | client02 | Client@123 | Client Two   | client02@test.com |
      | client03 | Client@123 | Client Three | client03@test.com |
      | client04 | Client@123 | Client Four  | client04@test.com |
      | client05 | Client@123 | Client Five  | client05@test.com |
      | client06 | Client@123 | Client Six   | client06@test.com |
      | client07 | Client@123 | Client Seven | client07@test.com |
      | client08 | Client@123 | Client Eight | client08@test.com |
      | client09 | Client@123 | Client Nine  | client09@test.com |
      | client10 | Client@123 | Client Ten   | client10@test.com |
    And I am logged in to the Admin App
    When I open the page "/admin/users"
    Then the list should show only these "Username" values in this order:
      | client10 |
      | client09 |
      | client08 |
      | client07 |
      | client06 |
      | client05 |
      | client04 |
      | client03 |
      | client02 |
      | client01 |
    When I go to page 2
    Then the list should show only these "Username" values in this order:
      | user |

  @M2-UI-17
  Scenario: M2-UI-17 Username sorts ascending and then descending
    Given these Clients are registered in this order:
      | username | password  | full name      | email          |
      | nimal_01 | Nimal@123 | Nimal Perera   | nimal@test.com |
      | kamal_02 | Kamal@123 | Kamal Silva    | kamal@test.com |
      | sunil_03 | Sunil@123 | Sunil Fernando | sunil@shop.lk  |
    And I am logged in to the Admin App
    When I open the page "/admin/users"
    And I click the column header "Username"
    Then the list should show only these "Username" values in this order:
      | kamal_02 |
      | nimal_01 |
      | sunil_03 |
      | user     |
    When I click the column header "Username"
    Then the list should show only these "Username" values in this order:
      | user     |
      | sunil_03 |
      | nimal_01 |
      | kamal_02 |
