@ui @M5
Feature: M5 Client Registration, Plant Catalog and Plant Details (UI)

  @M5-UI-01
  Scenario: M5-UI-01 Guest sees registration form details and registers successfully
    Given I use the Client App as a Guest
    When I open the page "/client/register"
    Then the registration form should show its title, mandatory markers, hints and login link
    And "register-password" should be a masked password field
    And "register-confirm-password" should be a masked password field
    When I enter "Kasun Silva" in "register-full-name"
    And I enter "kasun01@test.com" in "register-email"
    And I enter "kasun_01" in "register-username"
    And I enter "Kasun@123" in "register-password"
    And I enter "Kasun@123" in "register-confirm-password"
    And I click "register-submit"
    Then I should be on the page "/client/login"
    And I should see the alert message "Registration successful. Please log in." in "login-alert"
    And the Client header should show Guest actions

  @M5-UI-02
  Scenario: M5-UI-02 Submitting an empty registration form shows all required errors
    Given I use the Client App as a Guest
    When I open the page "/client/register"
    And I click "register-submit"
    Then I should be on the page "/client/register"
    And I should see the error "Full name is required" below "register-full-name"
    And I should see the error "Email is required" below "register-email"
    And I should see the error "Username is required" below "register-username"
    And I should see the error "Password is required" below "register-password"
    And I should see the error "Please confirm your password" below "register-confirm-password"

  @M5-UI-03
  Scenario: M5-UI-03 Registration rejects values below minimum length after trimming
    Given I use the Client App as a Guest
    When I open the page "/client/register"
    And I enter "  N  " in "register-full-name"
    And I enter "kasun03@test.com" in "register-email"
    And I enter "nim" in "register-username"
    And I enter "Kasun@1" in "register-password"
    And I enter "Kasun@1" in "register-confirm-password"
    And I click "register-submit"
    Then I should be on the page "/client/register"
    And I should see the error "Full name must be between 2 and 50 characters" below "register-full-name"
    And I should see the error "Username must be between 4 and 20 characters" below "register-username"
    And I should see the error "Password must be between 8 and 20 characters" below "register-password"
    And I should see no error below "register-email"
    And I should see no error below "register-confirm-password"

  @M5-UI-04
  Scenario: M5-UI-04 Registration rejects usernames with spaces or hyphens
    Given I use the Client App as a Guest
    When I open the page "/client/register"
    And I enter "Kasun Silva" in "register-full-name"
    And I enter "kasun04@test.com" in "register-email"
    And I enter "Kasun@123" in "register-password"
    And I enter "Kasun@123" in "register-confirm-password"
    And I enter "kasun 04" in "register-username"
    And I click "register-submit"
    Then I should see the error "Username can only contain letters, numbers and underscores" below "register-username"
    And I should see no error below "register-full-name"
    And I should see no error below "register-email"
    And I should see no error below "register-password"
    And I should see no error below "register-confirm-password"
    When I enter "kasun-04" in "register-username"
    And I click "register-submit"
    Then I should see the error "Username can only contain letters, numbers and underscores" below "register-username"
    And I should see no error below "register-full-name"
    And I should see no error below "register-email"
    And I should see no error below "register-password"
    And I should see no error below "register-confirm-password"

  @M5-UI-05
  Scenario: M5-UI-05 Registration rejects passwords missing a number or a lowercase letter
    Given I use the Client App as a Guest
    When I open the page "/client/register"
    And I enter "Kasun Silva" in "register-full-name"
    And I enter "kasun05@test.com" in "register-email"
    And I enter "kasun_05" in "register-username"
    And I enter "Kasun@abc" in "register-password"
    And I enter "Kasun@abc" in "register-confirm-password"
    And I click "register-submit"
    Then I should see the error "Password must contain at least one uppercase letter, one lowercase letter and one number" below "register-password"
    When I enter "KASUN@123" in "register-password"
    And I enter "KASUN@123" in "register-confirm-password"
    And I click "register-submit"
    Then I should see the error "Password must contain at least one uppercase letter, one lowercase letter and one number" below "register-password"

  @M5-UI-06
  Scenario: M5-UI-06 Registration does not trim passwords and reports mismatch
    Given I use the Client App as a Guest
    When I open the page "/client/register"
    And I enter "Kasun Silva" in "register-full-name"
    And I enter "kasun06@test.com" in "register-email"
    And I enter "kasun_06" in "register-username"
    And I enter "Kasun@123 " in "register-password"
    And I enter "Kasun@123" in "register-confirm-password"
    And I click "register-submit"
    Then I should see the error "Passwords do not match" below "register-confirm-password"
    And I should see no error below "register-password"

  @M5-UI-07
  Scenario: M5-UI-07 Registration rejects duplicate email belonging to a deactivated Client
    Given Client "kamal_01" exists with password "Kamal@123"
    And Client "kamal_01" is deactivated
    And I use the Client App as a Guest
    When I open the page "/client/register"
    And I enter "Kasun Silva" in "register-full-name"
    And I enter "  KAMAL01@TEST.COM  " in "register-email"
    And I enter "kasun_07" in "register-username"
    And I enter "Kasun@123" in "register-password"
    And I enter "Kasun@123" in "register-confirm-password"
    And I click "register-submit"
    Then I should be on the page "/client/register"
    And I should see the error "Email is already registered" below "register-email"

  @M5-UI-08
  Scenario: M5-UI-08 Logged-in Client opening register page is redirected to the catalog
    Given I am logged in to the Client App
    When I open the page "/client/register"
    Then I should be on the page "/client/plants"
    And "register-form" should not exist on the page
    And the Client header should show logged-in user "user"

  @M5-UI-09
  Scenario: M5-UI-09 Plant catalog shows 12 formatted cards on page 1 and 13th plant on page 2
    Given main category "Indoor" exists
    And sub-category "Succulent" exists under "Indoor"
    And these plants exist:
      | name            | category  | price   | quantity |
      | Aloe Vera       | Succulent | 12.50   | 10       |
      | Areca Palm      | Succulent | 18.00   | 10       |
      | Boston Fern     | Succulent | 15.75   | 10       |
      | Cactus Mini     | Succulent | 6.00    | 10       |
      | Calathea        | Succulent | 22.00   | 10       |
      | Fiddle Leaf Fig | Succulent | 45.00   | 10       |
      | Jade Plant      | Succulent | 8.00    | 10       |
      | Money Plant     | Succulent | 10.00   | 10       |
      | Peace Lily      | Succulent | 20.00   | 10       |
      | Pothos          | Succulent | 9.50    | 10       |
      | Rose Bush       | Succulent | 25.00   | 10       |
      | Snake Plant     | Succulent | 1500.00 | 10       |
      | ZZ Plant        | Succulent | 30.00   | 10       |
    And I use the Client App as a Guest
    When I open the page "/client/plants"
    Then the catalog should show only these plants in this order:
      | Aloe Vera       |
      | Areca Palm      |
      | Boston Fern     |
      | Cactus Mini     |
      | Calathea        |
      | Fiddle Leaf Fig |
      | Jade Plant      |
      | Money Plant     |
      | Peace Lily      |
      | Pothos          |
      | Rose Bush       |
      | Snake Plant     |
    And every plant card should show its name, category, price, stock badge and Buy button
    And the plant card for "Aloe Vera" should show price "12.50"
    And the plant card for "Snake Plant" should show price "1,500.00"
    When I go to page 2
    Then the catalog should show only these plants in this order:
      | ZZ Plant |

  @M5-UI-10
  Scenario: M5-UI-10 Case-insensitive partial search filters the catalog
    Given main category "Indoor" exists
    And sub-category "Succulent" exists under "Indoor"
    And these plants exist:
      | name        | category  | price | quantity |
      | Aloe Vera   | Succulent | 12.50 | 10       |
      | Jade Plant  | Succulent | 8.00  | 10       |
      | Boston Fern | Succulent | 15.75 | 10       |
      | Rose Bush   | Succulent | 20.00 | 10       |
    And I am logged in to the Client App
    When I open the page "/client/plants"
    And I enter "lOE" in "catalog-search"
    And I click "catalog-search-button"
    Then the catalog should show only these plants in this order:
      | Aloe Vera |

  @M5-UI-11
  Scenario: M5-UI-11 Searching SQL wildcard characters shows no plants found
    Given main category "Indoor" exists
    And sub-category "Succulent" exists under "Indoor"
    And these plants exist:
      | name        | category  | price | quantity |
      | Aloe Vera   | Succulent | 12.50 | 10       |
      | Jade Plant  | Succulent | 8.00  | 10       |
      | Boston Fern | Succulent | 15.75 | 10       |
      | Rose Bush   | Succulent | 20.00 | 10       |
    And I use the Client App as a Guest
    When I open the page "/client/plants"
    And I enter "%" in "catalog-search"
    And I click "catalog-search-button"
    Then the catalog should show no plants and the empty message "No plants found"
    When I enter "_" in "catalog-search"
    And I click "catalog-search-button"
    Then the catalog should show no plants and the empty message "No plants found"

  # Real app bug in catalog.js: OUT_OF_STOCK plants are overridden to IN_STOCK with Buy enabled on the catalog page
  @M5-UI-12 @known-bug @BUG-005
  Scenario: M5-UI-12 Plant catalog displays correct stock badges and Buy button states
    Given main category "Indoor" exists
    And sub-category "Succulent" exists under "Indoor"
    And these plants exist:
      | name        | category  | price | quantity |
      | Jade Plant  | Succulent | 8.00  | 0        |
      | Cactus Mini | Succulent | 6.00  | 1        |
      | Aloe Vera   | Succulent | 12.50 | 4        |
      | Snake Plant | Succulent | 15.00 | 5        |
    And I use the Client App as a Guest
    When I open the page "/client/plants"
    Then the plant card for "Jade Plant" should have badge "Out of Stock" with class "text-bg-danger" and Buy disabled
    And the plant card for "Cactus Mini" should have badge "Only 1 left" with class "badge-orange" and Buy enabled
    And the plant card for "Aloe Vera" should have badge "Only 4 left" with class "badge-orange" and Buy enabled
    And the plant card for "Snake Plant" should have badge "In Stock" with class "text-bg-success" and Buy enabled

  @M5-UI-13
  Scenario: M5-UI-13 Guest clicking Buy is sent to login with returnTo and continues to Buy page
    Given main category "Indoor" exists
    And sub-category "Succulent" exists under "Indoor"
    And these plants exist:
      | name      | category  | price | quantity |
      | Aloe Vera | Succulent | 12.50 | 4        |
    And I use the Client App as a Guest
    When I open the page "/client/plants"
    And I click Buy on the plant card for "Aloe Vera"
    Then I should be on the page "/client/login"
    And the URL query param "returnTo" should equal "/client/plants/{plant:Aloe Vera}/buy"
    And "buy-card" should not exist on the page
    When I enter "user" in "login-username"
    And I enter "User@123" in "login-password"
    And I click "login-submit"
    Then I should be on the page "/client/plants/{plant:Aloe Vera}/buy"

  @M5-UI-14
  Scenario: M5-UI-14 Plant details displays plant info and Back to Catalog preserves catalog filters
    Given main category "Indoor" exists
    And sub-category "Succulent" exists under "Indoor"
    And these plants exist:
      | name       | category  | price | quantity |
      | AA Vera 01 | Succulent | 20.00 | 10       |
      | AA Vera 02 | Succulent | 20.00 | 10       |
      | AA Vera 03 | Succulent | 20.00 | 10       |
      | AA Vera 04 | Succulent | 20.00 | 10       |
      | AA Vera 05 | Succulent | 20.00 | 10       |
      | AA Vera 06 | Succulent | 20.00 | 10       |
      | AA Vera 07 | Succulent | 20.00 | 10       |
      | AA Vera 08 | Succulent | 20.00 | 10       |
      | AA Vera 09 | Succulent | 20.00 | 10       |
      | AA Vera 10 | Succulent | 20.00 | 10       |
      | AA Vera 11 | Succulent | 20.00 | 10       |
      | AA Vera 12 | Succulent | 20.00 | 10       |
      | Aloe Vera  | Succulent | 12.50 | 3        |
    And I use the Client App as a Guest
    When I open the page "/client/plants"
    And I enter "Vera" in "catalog-search"
    And I select "All Indoor" in "catalog-category-filter"
    And I select "Price (high to low)" in "catalog-sort"
    And I go to page 2
    And I open the plant details for "Aloe Vera" from the catalog
    Then I should be on the page "/client/plants/{plant:Aloe Vera}"
    And "plant-name" should show "Aloe Vera"
    And "plant-category" should show "Indoor > Succulent"
    And "plant-price" should show "12.50"
    And the plant details should show badge "Only 3 left" with class "badge-orange" and enabled Buy button
    When I click "back-to-catalog"
    Then I should be on the page "/client/plants"
    And the catalog URL should preserve search "Vera", category "Indoor", sort "price-desc" and page 2

  @M5-UI-15
  Scenario: M5-UI-15 Non-existent plant details URL shows Plant not found message
    Given I use the Client App as a Guest
    When I open the page "/client/plants/999999"
    Then the plant not found card should show "Plant not found" and "The plant may have been removed or the link is incorrect."
    And "plant-details" should not be visible

  @M5-UI-16
  Scenario: M5-UI-16 Selecting All Indoor shows plants from all Indoor sub-categories
    Given main category "Indoor" exists
    And sub-category "Succulent" exists under "Indoor"
    And sub-category "Fern" exists under "Indoor"
    And main category "Outdoor" exists
    And sub-category "Flowering" exists under "Outdoor"
    And these plants exist:
      | name        | category  | price | quantity |
      | Aloe Vera   | Succulent | 12.50 | 10       |
      | Boston Fern | Fern      | 15.75 | 10       |
      | Rose Bush   | Flowering | 20.00 | 10       |
    And I use the Client App as a Guest
    When I open the page "/client/plants"
    And I select "All Indoor" in "catalog-category-filter"
    Then the catalog should show only these plants in this order:
      | Aloe Vera   |
      | Boston Fern |

  @M5-UI-17
  Scenario: M5-UI-17 Sorting by Price (high to low) orders plants from highest to lowest price
    Given main category "Indoor" exists
    And sub-category "Succulent" exists under "Indoor"
    And these plants exist:
      | name        | category  | price | quantity |
      | Aloe Vera   | Succulent | 12.50 | 10       |
      | Boston Fern | Succulent | 15.75 | 10       |
      | Rose Bush   | Succulent | 20.00 | 10       |
    And I use the Client App as a Guest
    When I open the page "/client/plants"
    And I select "Price (high to low)" in "catalog-sort"
    Then the catalog should show only these plants in this order:
      | Rose Bush   |
      | Boston Fern |
      | Aloe Vera   |
    And the plant card for "Rose Bush" should show price "20.00"
    And the plant card for "Boston Fern" should show price "15.75"
    And the plant card for "Aloe Vera" should show price "12.50"
