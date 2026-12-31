@api @M4
Feature: M4 Plant Management (API)

  Background:
    Given main category "Indoor" exists
    And sub-category "Foliage" exists under "Indoor"
    And sub-category "Succulent" exists under "Indoor"

  @M4-API-01
  Scenario: M4-API-01 Admin creates a plant with a valid price and quantity
    Given I use an Admin token
    When I send a POST request to "/api/admin/plants" with body:
      """
      { "name": "Snake Plant", "categoryId": {category:Foliage}, "price": 12.50, "quantity": 10 }
      """
    Then the response status should be 201
    And the response should contain:
      | success                 | true                       |
      | message                 | Plant created successfully |
      | data.name               | Snake Plant                |
      | data.categoryId         | {category:Foliage}         |
      | data.categoryName       | Foliage                    |
      | data.parentCategoryName | Indoor                     |
      | data.price              | 12.50                      |
      | data.quantity           | 10                         |
      | data.lowStock           | false                      |
    And I save the response field "data.id" as "plantId"
    # Check that the plant was really saved
    When I send a GET request to "/api/admin/plants/{plantId}"
    Then the response status should be 200
    And the response should contain:
      | data.name     | Snake Plant |
      | data.price    | 12.50       |
      | data.quantity | 10          |

  @M4-API-02
  Scenario: M4-API-02 Admin creates a plant with price and quantity sent as text
    Given I use an Admin token
    When I send a POST request to "/api/admin/plants" with body:
      """
      { "name": "Aloe Vera", "categoryId": {category:Succulent}, "price": "7.00", "quantity": "3" }
      """
    Then the response status should be 201
    And the response should contain:
      | success       | true                       |
      | message       | Plant created successfully |
      | data.name     | Aloe Vera                  |
      | data.price    | 7.00                       |
      | data.quantity | 3                          |
      | data.lowStock | true                       |
    And the response field "errors" should not be present

  @M4-API-03
  Scenario: M4-API-03 Trailing zeros in the price are not counted as decimal places
    Given I use an Admin token
    When I send a POST request to "/api/admin/plants" with raw JSON:
      """
      {"name":"Peace Lily","categoryId":{category:Foliage},"price":10.500,"quantity":8}
      """
    Then the response status should be 201
    And the response should contain:
      | success       | true                       |
      | message       | Plant created successfully |
      | data.name     | Peace Lily                 |
      | data.price    | 10.50                      |
      | data.quantity | 8                          |
    And the response field "errors" should not be present
    And I save the response field "data.id" as "plantId"
    When I send a GET request to "/api/admin/plants/{plantId}"
    Then the response status should be 200
    And the response should contain:
      | data.price | 10.50 |

  @M4-API-04
  Scenario: M4-API-04 A name of 26 characters and a price above the maximum are rejected
    Given I use an Admin token
    When I send a POST request to "/api/admin/plants" with body:
      """
      { "name": "Fiddle Leaf Fig Variegated", "categoryId": {category:Foliage}, "price": 10000.01, "quantity": 2 }
      """
    Then the response status should be 400
    And the response should contain:
      | success | false             |
      | message | Validation failed |
    And the response should have only these errors:
      | name  | Plant name must be between 3 and 25 characters |
      | price | Price cannot exceed 10000.00                   |
    # Check that no plant was created
    When I send a GET request to "/api/admin/plants?search=Fiddle%20Leaf%20Fig%20Variegated"
    Then the response status should be 200
    And the response should contain:
      | data.totalElements | 0 |

  @M4-API-05
  Scenario: M4-API-05 A price with 3 decimal places is rejected
    Given I use an Admin token
    When I send a POST request to "/api/admin/plants" with body:
      """
      { "name": "Rubber Plant", "categoryId": {category:Foliage}, "price": 12.345, "quantity": 6 }
      """
    Then the response status should be 400
    And the response should contain:
      | success | false             |
      | message | Validation failed |
    And the response should have only these errors:
      | price | Price can have at most 2 decimal places |
    # Check that no plant was created
    When I send a GET request to "/api/admin/plants?search=Rubber%20Plant"
    Then the response status should be 200
    And the response should contain:
      | data.totalElements | 0 |

  # The type of the price is checked first, so the name "Ti" gets no error yet
  @M4-API-06
  Scenario: M4-API-06 A text price returns only the error "Price must be a number"
    Given I use an Admin token
    When I send a POST request to "/api/admin/plants" with body:
      """
      { "name": "Ti", "categoryId": {category:Foliage}, "price": "abc", "quantity": 5 }
      """
    Then the response status should be 400
    And the response should contain:
      | success | false             |
      | message | Validation failed |
    And the response should have only these errors:
      | price | Price must be a number |
    # Check that no plant was created
    When I send a GET request to "/api/admin/plants"
    Then the response status should be 200
    And the response should contain:
      | data.totalElements | 0 |

  @M4-API-07
  Scenario: M4-API-07 A plant cannot be created in a main category
    Given I use an Admin token
    When I send a POST request to "/api/admin/plants" with body:
      """
      { "name": "Spider Plant", "categoryId": {category:Indoor}, "price": 9.99, "quantity": 12 }
      """
    Then the response status should be 400
    And the response should contain:
      | success           | false                           |
      | message           | Validation failed               |
      | errors.categoryId | Category must be a sub-category |
    # Check that no plant was created
    When I send a GET request to "/api/admin/plants?search=Spider%20Plant"
    Then the response status should be 200
    And the response should contain:
      | data.totalElements | 0 |

  @M4-API-08
  Scenario: M4-API-08 A plant cannot be created in a category that does not exist
    Given I use an Admin token
    When I send a POST request to "/api/admin/plants" with body:
      """
      { "name": "Spider Plant", "categoryId": 999999, "price": 9.99, "quantity": 12 }
      """
    Then the response status should be 400
    And the response should contain:
      | success           | false              |
      | message           | Validation failed  |
      | errors.categoryId | Category not found |
    # Check that no plant was created
    When I send a GET request to "/api/admin/plants?search=Spider%20Plant"
    Then the response status should be 200
    And the response should contain:
      | data.totalElements | 0 |

  @M4-API-09
  Scenario: M4-API-09 A plant cannot be renamed to an existing name in another letter case
    Given these plants exist:
      | name        | category  | price | quantity |
      | Snake Plant | Foliage   | 12.50 | 10       |
      | Aloe Vera   | Succulent | 7.00  | 3        |
    And I use an Admin token
    When I send a PUT request to "/api/admin/plants/{plant:Aloe Vera}" with body:
      """
      { "name": "snake plant", "categoryId": {category:Succulent}, "price": 7.00, "quantity": 3 }
      """
    Then the response status should be 409
    And the response should contain:
      | success     | false                     |
      | errors.name | Plant name already exists |
    # Check that the plant was not changed
    When I send a GET request to "/api/admin/plants/{plant:Aloe Vera}"
    Then the response status should be 200
    And the response should contain:
      | data.name | Aloe Vera |

  @M4-API-10
  Scenario: M4-API-10 Getting a plant that does not exist returns 404
    Given I use an Admin token
    When I send a GET request to "/api/admin/plants/999999"
    Then the response status should be 404
    And the response should contain:
      | success | false           |
      | message | Plant not found |
    And the response field "data" should not be present

  @M4-API-11
  Scenario: M4-API-11 A plant with a sales record cannot be deleted
    Given these plants exist:
      | name        | category | price | quantity |
      | Snake Plant | Foliage  | 12.50 | 10       |
    And an Admin sale of 2 "Snake Plant" exists
    And I use an Admin token
    When I send a DELETE request to "/api/admin/plants/{plant:Snake Plant}"
    Then the response status should be 409
    And the response should contain:
      | success | false                                                |
      | message | Plant cannot be deleted because it has sales records. |
    # Check that the plant still exists
    When I send a GET request to "/api/admin/plants/{plant:Snake Plant}"
    Then the response status should be 200
    And the response should contain:
      | data.name | Snake Plant |

  @M4-API-12
  Scenario: M4-API-12 Filtering by a main category lists the plants of all its sub-categories
    Given main category "Outdoor" exists
    And sub-category "Palms" exists under "Outdoor"
    And these plants exist:
      | name        | category  | price | quantity |
      | Aloe Vera   | Succulent | 7.00  | 3        |
      | Snake Plant | Foliage   | 12.50 | 10       |
      | Areca Palm  | Palms     | 25.00 | 6        |
    And I use an Admin token
    When I send a GET request to "/api/admin/plants?categoryId={category:Indoor}&sortBy=price&sortDir=desc"
    Then the response status should be 200
    And the response list "data.content" should have "name" in this order:
      | Snake Plant |
      | Aloe Vera   |
    And the response should contain:
      | success              | true  |
      | data.content.0.price | 12.50 |
      | data.content.1.price | 7.00  |
      | data.totalElements   | 2     |
      | data.page            | 1     |
      | data.size            | 10    |

  @M4-API-13
  Scenario: M4-API-13 The in-stock list has only plants in stock, sorted by name and labelled with the stock
    Given these plants exist:
      | name        | category  | price | quantity |
      | Snake Plant | Foliage   | 12.50 | 10       |
      | Aloe Vera   | Succulent | 7.00  | 3        |
      | Jade Plant  | Succulent | 15.00 | 0        |
    And I use an Admin token
    When I send a GET request to "/api/admin/plants/in-stock"
    Then the response status should be 200
    And the response should contain:
      | success | true |
    And the response list "data" should have "label" in this order:
      | Aloe Vera (Stock: 3)    |
      | Snake Plant (Stock: 10) |

  @M4-API-14
  Scenario: M4-API-14 An invalid sort direction is rejected
    Given these plants exist:
      | name        | category | price | quantity |
      | Snake Plant | Foliage  | 12.50 | 10       |
    And I use an Admin token
    When I send a GET request to "/api/admin/plants?sortBy=name&sortDir=up"
    Then the response status should be 400
    And the response should contain:
      | success | false                                      |
      | message | Invalid sortDir value. Allowed: asc, desc |
    And the response field "data" should not be present

  @M4-API-15
  Scenario: M4-API-15 A Client cannot create a plant
    Given I use a Client token
    When I send a POST request to "/api/admin/plants" with body:
      """
      { "name": "Money Tree", "categoryId": {category:Foliage}, "price": 9.99, "quantity": 12 }
      """
    Then the response status should be 403
    And the response should contain:
      | success | false                                              |
      | message | You do not have permission to access this resource |
    # Check that no plant was created
    Given I use an Admin token
    When I send a GET request to "/api/admin/plants?search=Money%20Tree"
    Then the response status should be 200
    And the response should contain:
      | data.totalElements | 0 |

  @M4-API-16
  Scenario: M4-API-16 Admin deletes a plant that has no sales
    Given main category "Outdoor" exists
    And sub-category "Palms" exists under "Outdoor"
    And these plants exist:
      | name       | category | price | quantity |
      | Areca Palm | Palms    | 25.00 | 6        |
    And I use an Admin token
    When I send a DELETE request to "/api/admin/plants/{plant:Areca Palm}"
    Then the response status should be 200
    And the response should contain:
      | success | true                       |
      | message | Plant deleted successfully |
    And the response field "data" should not be present
    # Check that the plant is gone
    When I send a GET request to "/api/admin/plants/{plant:Areca Palm}"
    Then the response status should be 404
    And the response should contain:
      | success | false           |
      | message | Plant not found |

  @M4-API-17
  Scenario: M4-API-17 Admin updates the price and quantity of a plant
    Given these plants exist:
      | name        | category | price | quantity |
      | Snake Plant | Foliage  | 12.50 | 10       |
    And I use an Admin token
    When I send a PUT request to "/api/admin/plants/{plant:Snake Plant}" with body:
      """
      { "name": "Snake Plant", "categoryId": {category:Foliage}, "price": 15.75, "quantity": 4 }
      """
    Then the response status should be 200
    And the response should contain:
      | success       | true                       |
      | message       | Plant updated successfully |
      | data.name     | Snake Plant                |
      | data.price    | 15.75                      |
      | data.quantity | 4                          |
      | data.lowStock | true                       |
