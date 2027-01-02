@ui @M1
Feature: M1 User Roles and Access Control (UI)

  @M1-UI-01
  Scenario: M1-UI-01 A Guest who opens Categories is sent to the Admin login page
    Given I use the Client App as a Guest
    When I open the page "/admin/categories"
    Then I should be on the page "/admin/login"
    And "login-title" should show "Admin Login"
    And I should not see "categories-table"

  @M1-UI-02
  Scenario: M1-UI-02 A Guest who opens Sell Plant is sent to the Admin login page
    Given I use the Client App as a Guest
    When I open the page "/admin/sales/new"
    Then I should be on the page "/admin/login"
    And "login-title" should show "Admin Login"
    And I should not see "sell-form"

  @M1-UI-03
  Scenario: M1-UI-03 A Client who opens the Dashboard is sent to the Admin login page and stays logged in to the Client App
    Given I am logged in to the Client App
    When I open the page "/admin/dashboard"
    Then I should be on the page "/admin/login"
    And "login-title" should show "Admin Login"
    And I should not see "dashboard-main-categories"
    When I open the page "/client/plants"
    Then the header should show the Client "user"

  @M1-UI-04
  Scenario: M1-UI-04 A Client who opens Users is sent to the Admin login page
    Given I am logged in to the Client App
    When I open the page "/admin/users"
    Then I should be on the page "/admin/login"
    And "login-title" should show "Admin Login"
    And I should not see "users-table"

  @M1-UI-05
  Scenario: M1-UI-05 An Admin who opens My Purchases is sent to the Client login page
    Given I am logged in to the Admin App
    When I open the page "/client/purchases"
    Then I should be on the Client login page with return page "/client/purchases"
    And "login-title" should show "Login"
    And I should not see "purchases-table"
    And the header should show the Guest links

  @M1-UI-06
  Scenario: M1-UI-06 An Admin sees the Plant Catalog with the Guest header
    Given main category "Indoor" exists
    And sub-category "Succulent" exists under "Indoor"
    And these plants exist:
      | name      | category  | price | quantity |
      | Aloe Vera | Succulent | 12.50 | 10       |
    And I am logged in to the Admin App
    When I open the page "/client/plants"
    Then "page-title" should show "Plant Catalog"
    And the Plant Catalog should list "Aloe Vera"
    And the header should show the Guest links

  @M1-UI-07
  Scenario: M1-UI-07 A Guest who opens My Purchases is sent to the Client login page
    Given I use the Client App as a Guest
    When I open the page "/client/purchases"
    Then I should be on the Client login page with return page "/client/purchases"
    And "login-title" should show "Login"
    And I should not see "purchases-table"

  @M1-UI-08
  Scenario: M1-UI-08 A Guest who opens Edit Plant is sent to the Admin login page
    Given main category "Indoor" exists
    And sub-category "Foliage" exists under "Indoor"
    And these plants exist:
      | name        | category | price | quantity |
      | Snake Plant | Foliage  | 15.00 | 10       |
    And I use the Client App as a Guest
    When I open the page "/admin/plants/edit/{plant:Snake Plant}"
    Then I should be on the page "/admin/login"
    And "login-title" should show "Admin Login"
    And I should not see "plant-form"

  @M1-UI-09
  Scenario: M1-UI-09 An Admin opens every page from the navigation menu and only the open page is highlighted
    Given I am logged in to the Admin App
    When I click "Categories" in the navigation menu
    Then I should be on the page "/admin/categories"
    And only "Categories" should be highlighted in the navigation menu
    When I click "Plants" in the navigation menu
    Then I should be on the page "/admin/plants"
    And only "Plants" should be highlighted in the navigation menu
    When I click "Sales" in the navigation menu
    Then I should be on the page "/admin/sales"
    And only "Sales" should be highlighted in the navigation menu
    When I click "Users" in the navigation menu
    Then I should be on the page "/admin/users"
    And only "Users" should be highlighted in the navigation menu

  @M1-UI-10
  Scenario: M1-UI-10 An Admin and a Client stay logged in to their own apps in the same browser
    Given I am logged in to the Admin App
    And I am logged in to the Client App
    When I open the page "/admin/dashboard"
    Then I should be on the page "/admin/dashboard"
    And "page-title" should show "Dashboard"
    When I open the page "/client/plants"
    Then the header should show the Client "user"
    When I open the page "/admin/users"
    Then I should be on the page "/admin/users"
    And "page-title" should show "Users"
    When I open the page "/client/purchases"
    Then I should be on the page "/client/purchases"
    And "page-title" should show "My Purchases"
    And the header should show the Client "user"

  @M1-UI-11
  Scenario: M1-UI-11 A Guest who opens /client is sent to the Plant Catalog with the Guest header
    Given I use the Client App as a Guest
    When I open the page "/client"
    Then I should be on the page "/client/plants"
    And "page-title" should show "Plant Catalog"
    And the header should show the Guest links

  @M1-UI-12
  Scenario: M1-UI-12 A Client sees the Client header on the Plant Catalog, Plant Details and My Purchases pages
    Given main category "Indoor" exists
    And sub-category "Succulent" exists under "Indoor"
    And these plants exist:
      | name      | category  | price | quantity |
      | Aloe Vera | Succulent | 12.50 | 10       |
    And I am logged in to the Client App
    When I open the page "/client/plants"
    Then "page-title" should show "Plant Catalog"
    And the header should show the Client "user"
    When I open the page "/client/plants/{plant:Aloe Vera}"
    Then "plant-name" should show "Aloe Vera"
    And the header should show the Client "user"
    When I open the page "/client/purchases"
    Then "page-title" should show "My Purchases"
    And the header should show the Client "user"

  @M1-UI-13
  Scenario: M1-UI-13 A Guest opens the Registration page from the Plant Details header
    Given main category "Indoor" exists
    And sub-category "Succulent" exists under "Indoor"
    And these plants exist:
      | name      | category  | price | quantity |
      | Aloe Vera | Succulent | 12.50 | 10       |
    And I use the Client App as a Guest
    When I open the page "/client/plants/{plant:Aloe Vera}"
    Then "plant-name" should show "Aloe Vera"
    And the header should show the Guest links
    When I click "header-register"
    Then I should be on the page "/client/register"
    And "register-title" should show "Create an account"
    And the header should show the Guest links

  @M1-UI-14
  Scenario: M1-UI-14 A Client opens My Purchases from the Plant Details header and sees their own purchase
    Given main category "Indoor" exists
    And sub-category "Succulent" exists under "Indoor"
    And these plants exist:
      | name      | category  | price | quantity |
      | Aloe Vera | Succulent | 12.50 | 10       |
    And the default Client has bought 1 "Aloe Vera"
    And I am logged in to the Client App
    When I open the page "/client/plants/{plant:Aloe Vera}"
    And I click "header-my-purchases"
    Then I should be on the page "/client/purchases"
    And the "purchases-table" should list only these transactions:
      | plant     | quantity | unit price | total |
      | Aloe Vera | 1        | 12.50      | 12.50 |

  @M1-UI-15
  Scenario: M1-UI-15 A Client who opens Add Plant is sent to the Admin login page
    Given I am logged in to the Client App
    When I open the page "/admin/plants/add"
    Then I should be on the page "/admin/login"
    And "login-title" should show "Admin Login"
    And I should not see "plant-form"

  @M1-UI-16
  Scenario: M1-UI-16 A Guest sees the Plant Details page without logging in
    Given main category "Indoor" exists
    And sub-category "Succulent" exists under "Indoor"
    And these plants exist:
      | name      | category  | price | quantity |
      | Aloe Vera | Succulent | 12.50 | 10       |
    And I use the Client App as a Guest
    When I open the page "/client/plants/{plant:Aloe Vera}"
    Then "plant-name" should show "Aloe Vera"
    And "plant-category" should show "Indoor > Succulent"
    And "plant-price" should show "12.50"
    And I should be on the page "/client/plants/{plant:Aloe Vera}"
    And the header should show the Guest links

  @M1-UI-17
  Scenario: M1-UI-17 A Client who opens /client is sent to the Plant Catalog with the Client header
    Given I am logged in to the Client App
    When I open the page "/client"
    Then I should be on the page "/client/plants"
    And "page-title" should show "Plant Catalog"
    And the header should show the Client "user"
