@api @M5
Feature: M5 Client Registration, Plant Catalog and Plant Details (API)

  @M5-API-01 @known-bug @BUG-003
  Scenario: M5-API-01 Guest registers a valid Client account that can log in
    Given I use no token
    When I send a POST request to "/api/client/public/auth/register" with body:
      """
      {
        "fullName": "Nimal Perera",
        "email": "nimal01@test.com",
        "username": "nimal_01",
        "password": "Nimal@123",
        "confirmPassword": "Nimal@123"
      }
      """
    Then the response status should be 201
    And the response should contain:
      | success       | true                                    |
      | message       | Registration successful. Please log in. |
      | data.fullName | Nimal Perera                            |
      | data.email    | nimal01@test.com                        |
      | data.username | nimal_01                                |
      | data.role     | CLIENT                                  |
      | data.status   | ACTIVE                                  |
    And the response field "token" should not be present
    And the response field "data.token" should not be present
    And the response field "data.password" should not be present
    Given I use an Admin token
    When I send a GET request to "/api/admin/users?search=nimal_01"
    Then the response status should be 200
    And the response should contain:
      | data.totalElements     | 1        |
      | data.content.0.username | nimal_01 |
      | data.content.0.status  | ACTIVE   |
    # SRS v2.2: verify the newly registered account is actually usable (exposes BUG-003)
    Then the newly registered Client "nimal_01" with password "Nimal@123" should be able to log in and access "/api/client/me"

  @M5-API-02
  Scenario: M5-API-02 Guest registration ignores an extra role ADMIN field
    Given I use no token
    When I send a POST request to "/api/client/public/auth/register" with body:
      """
      {
        "fullName": "Nimal Perera",
        "email": "nimal02@test.com",
        "username": "nimal_02",
        "password": "Nimal@123",
        "confirmPassword": "Nimal@123",
        "role": "ADMIN"
      }
      """
    Then the response status should be 201
    And the response should contain:
      | data.role   | CLIENT |
      | data.status | ACTIVE |
    Given I use an Admin token
    When I send a GET request to "/api/admin/users?search=nimal_02"
    Then the response status should be 200
    And the response should contain:
      | data.totalElements  | 1      |
      | data.content.0.role | CLIENT |

  @M5-API-03
  Scenario: M5-API-03 Guest registers with maximum allowed field lengths (50/100/20/20)
    Given I use no token
    When I send a POST request to "/api/client/public/auth/register" with body:
      """
      {
        "fullName": "Nimal Kumara Perera Wickramasinghe Jayasuriya Dias",
        "email": "nimalkumarapererawickramasinghejayasuriya@qatrainingplantstoreclientregistrationboundarytesting1.com",
        "username": "nimal_perera_1234567",
        "password": "NimalPerera@12345678",
        "confirmPassword": "NimalPerera@12345678"
      }
      """
    Then the response status should be 201
    And the response should contain:
      | success       | true                                                                                                 |
      | data.fullName | Nimal Kumara Perera Wickramasinghe Jayasuriya Dias                                                   |
      | data.email    | nimalkumarapererawickramasinghejayasuriya@qatrainingplantstoreclientregistrationboundarytesting1.com |
      | data.username | nimal_perera_1234567                                                                                 |
      | data.role     | CLIENT                                                                                               |
      | data.status   | ACTIVE                                                                                               |

  @M5-API-04
  Scenario: M5-API-04 Guest registration rejects fields over maximum length (51/101/21/21)
    Given I use no token
    When I send a POST request to "/api/client/public/auth/register" with body:
      """
      {
        "fullName": "Nimal Kumara Perera Wickramasinghe Jayasuriya Silva",
        "email": "nimalkumarapererawickramasinghejayasuriya@qatrainingplantstoreclientregistrationboundarytesting12.com",
        "username": "nimal_perera_12345678",
        "password": "NimalPerera@123456789",
        "confirmPassword": "NimalPerera@123456789"
      }
      """
    Then the response status should be 400
    And the response should contain:
      | success | false             |
      | message | Validation failed |
    And the response should have only these errors:
      | fullName | Full name must be between 2 and 50 characters |
      | email    | Email must not exceed 100 characters          |
      | username | Username must be between 4 and 20 characters  |
      | password | Password must be between 8 and 20 characters  |
    And the response field "errors.confirmPassword" should not be present
    Given I use an Admin token
    When I send a GET request to "/api/admin/users?search=nimal_perera_12345678"
    Then the response status should be 200
    And the response should contain:
      | data.totalElements | 0 |

  @M5-API-05
  Scenario: M5-API-05 Guest registration rejects invalid email formats
    Given I use no token
    When I send a POST request to "/api/client/public/auth/register" with body:
      """
      { "fullName": "Nimal Perera", "email": "nimaltest.com", "username": "nimal_05", "password": "Nimal@123", "confirmPassword": "Nimal@123" }
      """
    Then the response status should be 400
    And the response should contain:
      | success | false             |
      | message | Validation failed |
    And the response should have only these errors:
      | email | Please enter a valid email address |
    When I send a POST request to "/api/client/public/auth/register" with body:
      """
      { "fullName": "Nimal Perera", "email": "nimal@test", "username": "nimal_05", "password": "Nimal@123", "confirmPassword": "Nimal@123" }
      """
    Then the response status should be 400
    And the response should contain:
      | success | false             |
      | message | Validation failed |
    And the response should have only these errors:
      | email | Please enter a valid email address |
    When I send a POST request to "/api/client/public/auth/register" with body:
      """
      { "fullName": "Nimal Perera", "email": "nimal@test.c", "username": "nimal_05", "password": "Nimal@123", "confirmPassword": "Nimal@123" }
      """
    Then the response status should be 400
    And the response should contain:
      | success | false             |
      | message | Validation failed |
    And the response should have only these errors:
      | email | Please enter a valid email address |
    Given I use an Admin token
    When I send a GET request to "/api/admin/users?search=nimal_05"
    Then the response status should be 200
    And the response should contain:
      | data.totalElements | 0 |

  @M5-API-06
  Scenario: M5-API-06 Guest registration rejects duplicate Admin username with spaces and uppercase
    Given I use no token
    When I send a POST request to "/api/client/public/auth/register" with body:
      """
      {
        "fullName": "Nimal Perera",
        "email": "nimal06@test.com",
        "username": "  ADMIN  ",
        "password": "Nimal@123",
        "confirmPassword": "Nimal@123"
      }
      """
    Then the response status should be 409
    And the response should contain:
      | success | false |
    And the response should have only these errors:
      | username | Username is already taken |
    Given I use an Admin token
    When I send a GET request to "/api/admin/users?search=nimal06@test.com"
    Then the response status should be 200
    And the response should contain:
      | data.totalElements | 0 |

  @M5-API-07
  Scenario: M5-API-07 Guest registration rejects password without an uppercase letter
    Given I use no token
    When I send a POST request to "/api/client/public/auth/register" with body:
      """
      {
        "fullName": "Nimal Perera",
        "email": "nimal07@test.com",
        "username": "nimal_07",
        "password": "nimal@123",
        "confirmPassword": "nimal@123"
      }
      """
    Then the response status should be 400
    And the response should contain:
      | success | false             |
      | message | Validation failed |
    And the response should have only these errors:
      | password | Password must contain at least one uppercase letter, one lowercase letter and one number |
    And the response field "errors.confirmPassword" should not be present
    Given I use an Admin token
    When I send a GET request to "/api/admin/users?search=nimal_07"
    Then the response status should be 200
    And the response should contain:
      | data.totalElements | 0 |

  @M5-API-08
  Scenario: M5-API-08 Default public catalog returns page 1 with 12 plants sorted A to Z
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
    And I use no token
    When I send a GET request to "/api/client/public/plants"
    Then the response status should be 200
    And the response should contain:
      | success            | true |
      | data.page          | 1    |
      | data.size          | 12   |
      | data.totalElements | 13   |
      | data.totalPages    | 2    |
    And the response list "data.content" should have "name" in this order:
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

  @M5-API-09
  Scenario: M5-API-09 Public catalog returns correct stock statuses and hides raw quantity
    Given main category "Indoor" exists
    And sub-category "Succulent" exists under "Indoor"
    And these plants exist:
      | name        | category  | price | quantity |
      | Jade Plant  | Succulent | 8.00  | 0        |
      | Cactus Mini | Succulent | 6.00  | 1        |
      | Aloe Vera   | Succulent | 12.50 | 4        |
      | Snake Plant | Succulent | 15.00 | 5        |
    And I use no token
    When I send a GET request to "/api/client/public/plants?sortBy=name&sortDir=asc&size=20"
    Then the response status should be 200
    And the response list "data.content" should contain these items in order:
      | name        | stockStatus  | availableQuantity | canBuy |
      | Aloe Vera   | LOW_STOCK    | 4                 | true   |
      | Cactus Mini | LOW_STOCK    | 1                 | true   |
      | Jade Plant  | OUT_OF_STOCK | null              | false  |
      | Snake Plant | IN_STOCK     | null              | true   |
    And the response list "data.content" should have no "quantity" field

  @M5-API-10
  Scenario: M5-API-10 Filtering by main category includes sub-categories and sorts by price descending
    Given main category "Indoor" exists
    And sub-category "Succulent" exists under "Indoor"
    And sub-category "Fern" exists under "Indoor"
    And main category "Outdoor" exists
    And sub-category "Flowering" exists under "Outdoor"
    And these plants exist:
      | name        | category  | price | quantity |
      | Aloe Vera   | Succulent | 12.50 | 10       |
      | Jade Plant  | Succulent | 8.00  | 10       |
      | Boston Fern | Fern      | 15.75 | 10       |
      | Rose Bush   | Flowering | 20.00 | 10       |
    And I use no token
    When I send a GET request to "/api/client/public/plants?categoryId={category:Indoor}&sortBy=price&sortDir=desc"
    Then the response status should be 200
    And the response should contain:
      | data.totalElements | 3 |
    And the response list "data.content" should contain these items in order:
      | name        | price |
      | Boston Fern | 15.75 |
      | Aloe Vera   | 12.50 |
      | Jade Plant  | 8.00  |

  @M5-API-11
  Scenario: M5-API-11 Public catalog rejects invalid sortBy value
    Given main category "Indoor" exists
    And sub-category "Succulent" exists under "Indoor"
    And these plants exist:
      | name      | category  | price | quantity |
      | Aloe Vera | Succulent | 12.50 | 10       |
    And I use no token
    When I send a GET request to "/api/client/public/plants?sortBy=quantity"
    Then the response status should be 400
    And the response should contain:
      | success | false                                      |
      | message | Invalid sortBy value. Allowed: name, price |
    And the response field "data" should not be present

  @M5-API-12
  Scenario: M5-API-12 Public catalog rejects invalid size and page values
    Given main category "Indoor" exists
    And sub-category "Succulent" exists under "Indoor"
    And these plants exist:
      | name      | category  | price | quantity |
      | Aloe Vera | Succulent | 12.50 | 10       |
    And I use no token
    When I send a GET request to "/api/client/public/plants?size=101"
    Then the response status should be 400
    And the response should contain:
      | success | false                            |
      | message | Size must be between 1 and 100   |
    And the response field "data" should not be present
    When I send a GET request to "/api/client/public/plants?page=0"
    Then the response status should be 400
    And the response should contain:
      | success | false                        |
      | message | Page must be 1 or greater    |
    And the response field "data" should not be present

  @M5-API-13
  Scenario: M5-API-13 Public categories returns main categories and sub-categories sorted alphabetically
    Given main category "Outdoor" exists
    And sub-category "Flowering" exists under "Outdoor"
    And main category "Indoor" exists
    And sub-category "Succulent" exists under "Indoor"
    And sub-category "Fern" exists under "Indoor"
    And I use no token
    When I send a GET request to "/api/client/public/categories"
    Then the response status should be 200
    And the response should contain:
      | success | true                              |
      | message | Categories retrieved successfully |
    And the response category tree should be:
      | main    | subCategories   |
      | Indoor  | Fern, Succulent |
      | Outdoor | Flowering       |

  @M5-API-14
  Scenario: M5-API-14 Public plant details returns full plant info without raw quantity
    Given main category "Indoor" exists
    And sub-category "Succulent" exists under "Indoor"
    And these plants exist:
      | name      | category  | price | quantity |
      | Aloe Vera | Succulent | 12.50 | 3        |
    And I use no token
    When I send a GET request to "/api/client/public/plants/{plant:Aloe Vera}"
    Then the response status should be 200
    And the response should contain:
      | success                | true               |
      | data.id                | {plant:Aloe Vera}  |
      | data.name              | Aloe Vera          |
      | data.categoryPath      | Indoor > Succulent |
      | data.price             | 12.50              |
      | data.stockStatus       | LOW_STOCK          |
      | data.availableQuantity | 3                  |
      | data.canBuy            | true               |
    And the response field "data.quantity" should not be present

  @M5-API-15
  Scenario: M5-API-15 Public plant details returns 404 for a non-existent plant
    Given I use no token
    When I send a GET request to "/api/client/public/plants/999999"
    Then the response status should be 404
    And the response should contain:
      | success | false           |
      | message | Plant not found |
    And the response field "data" should not be present

  @M5-API-16
  Scenario: M5-API-16 Guest registration rejects duplicate email in different letter case
    Given Client "nimal_01" exists with password "Nimal@123"
    And I use no token
    When I send a POST request to "/api/client/public/auth/register" with body:
      """
      {
        "fullName": "Nimal Silva",
        "email": "NIMAL01@TEST.COM",
        "username": "nimal_16",
        "password": "Nimal@123",
        "confirmPassword": "Nimal@123"
      }
      """
    Then the response status should be 409
    And the response should contain:
      | success | false |
    And the response should have only these errors:
      | email | Email is already registered |
    Given I use an Admin token
    When I send a GET request to "/api/admin/users?search=nimal_16"
    Then the response status should be 200
    And the response should contain:
      | data.totalElements | 0 |

  @M5-API-17
  Scenario: M5-API-17 Public catalog page 2 returns only the 13th plant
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
    And I use no token
    When I send a GET request to "/api/client/public/plants?page=2"
    Then the response status should be 200
    And the response should contain:
      | data.page          | 2  |
      | data.size          | 12 |
      | data.totalElements | 13 |
      | data.totalPages    | 2  |
    And the response list "data.content" should have "name" in this order:
      | ZZ Plant |
