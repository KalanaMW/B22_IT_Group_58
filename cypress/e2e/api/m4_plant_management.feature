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
