@api @M3
Feature: M3 Category Management (API)

  @M3-API-01
  Scenario: M3-API-01 Admin creates a main category
    Given I use an Admin token
    When I send a POST request to "/api/admin/categories" with body:
      """
      { "name": "Herbs", "parentId": null }
      """
    Then the response status should be 201
    And the response should contain:
      | success       | true                          |
      | message       | Category created successfully |
      | data.name     | Herbs                         |
      | data.parentId | null                          |
    And the response field "errors" should not be present
    And I save the response field "data.id" as "herbsId"
    When I send a GET request to "/api/admin/categories/{herbsId}"
    Then the response status should be 200
    And the response should contain:
      | data.id       | {herbsId} |
      | data.name     | Herbs     |
      | data.parentId | null      |

  @M3-API-02
  Scenario: M3-API-02 Admin creates a sub-category with a name already used under another parent
    Given main category "Outdoor" exists
    And main category "Indoor" exists
    And sub-category "Cactus" exists under "Indoor"
    And I use an Admin token
    When I send a POST request to "/api/admin/categories" with body:
      """
      { "name": "Cactus", "parentId": {category:Outdoor} }
      """
    Then the response status should be 201
    And the response should contain:
      | success         | true                          |
      | message         | Category created successfully |
      | data.name       | Cactus                        |
      | data.parentId   | {category:Outdoor}            |
      | data.parentName | Outdoor                       |
    When I send a GET request to "/api/admin/categories/{category:Cactus}"
    Then the response status should be 200
    And the response should contain:
      | data.name     | Cactus            |
      | data.parentId | {category:Indoor} |

  @M3-API-03
  Scenario: M3-API-03 Admin moves an unused sub-category to another main category
    Given main category "Outdoor" exists
    And main category "Indoor" exists
    And sub-category "Palms" exists under "Outdoor"
    And I use an Admin token
    When I send a PUT request to "/api/admin/categories/{category:Palms}" with body:
      """
      { "name": "Palms", "parentId": {category:Indoor} }
      """
    Then the response status should be 200
    And the response should contain:
      | success         | true                          |
      | message         | Category updated successfully |
      | data.id         | {category:Palms}              |
      | data.name       | Palms                         |
      | data.parentId   | {category:Indoor}             |
      | data.parentName | Indoor                        |

  @M3-API-04
  Scenario: M3-API-04 Main-category list excludes the requested category and all sub-categories
    Given main category "Outdoor" exists
    And main category "Indoor" exists
    And main category "Herbs" exists
    And sub-category "Cactus" exists under "Outdoor"
    And I use an Admin token
    When I send a GET request to "/api/admin/categories/main?excludeId={category:Outdoor}"
    Then the response status should be 200
    And the response should contain:
      | success          | true                                 |
      | message          | Main categories retrieved successfully |
      | data.0.parentId  | null                                 |
      | data.1.parentId  | null                                 |
    And the response list "data" should have "name" in this order:
      | Herbs  |
      | Indoor |

  @M3-API-05
  Scenario: M3-API-05 Sub-category list returns only sub-categories sorted by parent name then name
    Given main category "Outdoor" exists
    And sub-category "Palms" exists under "Outdoor"
    And sub-category "Cactus" exists under "Outdoor"
    And main category "Indoor" exists
    And sub-category "Ferns" exists under "Indoor"
    And sub-category "Aloe" exists under "Indoor"
    And main category "Herbs" exists
    And I use an Admin token
    When I send a GET request to "/api/admin/categories/sub"
    Then the response status should be 200
    And the response should contain:
      | success | true                                |
      | message | Sub-categories retrieved successfully |
    And the response list "data" should have "name" in this order:
      | Aloe   |
      | Ferns  |
      | Cactus |
      | Palms  |
    And the response list "data" should have "parentName" in this order:
      | Indoor  |
      | Indoor  |
      | Outdoor |
      | Outdoor |

  @M3-API-06
  Scenario: M3-API-06 Creating a category with an 11-character name is rejected
    Given I use an Admin token
    When I send a POST request to "/api/admin/categories" with body:
      """
      { "name": "Succulents1", "parentId": null }
      """
    Then the response status should be 400
    And the response should contain:
      | success | false             |
      | message | Validation failed |
    And the response should have only these errors:
      | name | Category name must be between 3 and 10 characters |
    When I send a GET request to "/api/admin/categories?search=Succulents1"
    Then the response status should be 200
    And the response should contain:
      | data.totalElements | 0 |

  @M3-API-07
  Scenario: M3-API-07 Creating a category with spaces only fails the required rule
    Given I use an Admin token
    When I send a GET request to "/api/admin/categories"
    Then the response status should be 200
    And the response should contain:
      | data.totalElements | 0 |
    When I send a POST request to "/api/admin/categories" with body:
      """
      { "name": "   ", "parentId": null }
      """
    Then the response status should be 400
    And the response should contain:
      | success | false             |
      | message | Validation failed |
    And the response should have only these errors:
      | name | Category name is required |
    When I send a GET request to "/api/admin/categories"
    Then the response status should be 200
    And the response should contain:
      | data.totalElements | 0 |

  @M3-API-08
  Scenario: M3-API-08 Creating a duplicate sub-category name under the same parent is rejected regardless of case
    Given main category "Outdoor" exists
    And sub-category "Cactus" exists under "Outdoor"
    And I use an Admin token
    When I send a POST request to "/api/admin/categories" with body:
      """
      { "name": "CACTUS", "parentId": {category:Outdoor} }
      """
    Then the response status should be 409
    And the response should contain:
      | success | false |
    And the response should have only these errors:
      | name | Category name already exists |
    When I send a GET request to "/api/admin/categories?parentId={category:Outdoor}&search=cactus"
    Then the response status should be 200
    And the response should contain:
      | data.totalElements | 1 |

  @M3-API-09
  Scenario: M3-API-09 Creating a category with a non-existent parent ID is rejected
    Given I use an Admin token
    When I send a POST request to "/api/admin/categories" with body:
      """
      { "name": "Orchids", "parentId": 999999 }
      """
    Then the response status should be 400
    And the response should contain:
      | success | false             |
      | message | Validation failed |
    And the response should have only these errors:
      | parentId | Parent category not found |
    When I send a GET request to "/api/admin/categories?search=Orchids"
    Then the response status should be 200
    And the response should contain:
      | data.totalElements | 0 |

  @M3-API-10
  Scenario: M3-API-10 Creating a category under a sub-category is rejected
    Given main category "Outdoor" exists
    And sub-category "Cactus" exists under "Outdoor"
    And I use an Admin token
    When I send a POST request to "/api/admin/categories" with body:
      """
      { "name": "Mini", "parentId": {category:Cactus} }
      """
    Then the response status should be 400
    And the response should contain:
      | success | false             |
      | message | Validation failed |
    And the response should have only these errors:
      | parentId | Parent category must be a main category |
    When I send a GET request to "/api/admin/categories?search=Mini"
    Then the response status should be 200
    And the response should contain:
      | data.totalElements | 0 |

  @M3-API-11
  Scenario: M3-API-11 Editing a category to be its own parent is rejected
    Given main category "Herbs" exists
    And I use an Admin token
    When I send a PUT request to "/api/admin/categories/{category:Herbs}" with body:
      """
      { "name": "Herbs", "parentId": {category:Herbs} }
      """
    Then the response status should be 400
    And the response should contain:
      | success | false             |
      | message | Validation failed |
    And the response should have only these errors:
      | parentId | A category cannot be its own parent |
    When I send a GET request to "/api/admin/categories/{category:Herbs}"
    Then the response status should be 200
    And the response should contain:
      | data.parentId | null |

  @M3-API-12
  Scenario: M3-API-12 Deleting a main category with 1 sub-category is rejected with singular wording
    Given main category "Outdoor" exists
    And sub-category "Palms" exists under "Outdoor"
    And I use an Admin token
    When I send a DELETE request to "/api/admin/categories/{category:Outdoor}"
    Then the response status should be 409
    And the response should contain:
      | success | false                                                      |
      | message | Category cannot be deleted because it has 1 sub-category. |
    When I send a GET request to "/api/admin/categories/{category:Outdoor}"
    Then the response status should be 200
    And the response should contain:
      | data.name | Outdoor |
    When I send a GET request to "/api/admin/categories?parentId={category:Outdoor}"
    Then the response status should be 200
    And the response should contain:
      | data.totalElements        | 1       |
      | data.content.0.name       | Palms   |
      | data.content.0.parentName | Outdoor |

  @M3-API-13
  Scenario: M3-API-13 Editing a non-existent category ID returns 404
    Given I use an Admin token
    When I send a PUT request to "/api/admin/categories/999999" with body:
      """
      { "name": "Orchids", "parentId": null }
      """
    Then the response status should be 404
    And the response should contain:
      | success | false              |
      | message | Category not found |
    And the response field "errors" should not be present
    When I send a GET request to "/api/admin/categories?search=Orchids"
    Then the response status should be 200
    And the response should contain:
      | data.totalElements | 0 |

  @M3-API-14
  Scenario: M3-API-14 Listing categories with an unsupported sortBy field is rejected
    Given main category "Indoor" exists
    And I use an Admin token
    When I send a GET request to "/api/admin/categories?sortBy=price&sortDir=asc"
    Then the response status should be 400
    And the response should contain:
      | success | false                                             |
      | message | Invalid sortBy value. Allowed: id, name, parent |
    And the response field "data" should not be present

  @M3-API-15
  Scenario: M3-API-15 Client token is forbidden from creating a category
    Given I use a Client token
    When I send a POST request to "/api/admin/categories" with body:
      """
      { "name": "Shrubs", "parentId": null }
      """
    Then the response status should be 403
    And the response should contain:
      | success | false                                              |
      | message | You do not have permission to access this resource |
    Given I use an Admin token
    When I send a GET request to "/api/admin/categories?search=Shrubs"
    Then the response status should be 200
    And the response should contain:
      | data.totalElements | 0 |

  @M3-API-16
  Scenario: M3-API-16 Admin deletes an unused sub-category
    Given main category "Outdoor" exists
    And sub-category "Palms" exists under "Outdoor"
    And I use an Admin token
    When I send a DELETE request to "/api/admin/categories/{category:Palms}"
    Then the response status should be 200
    And the response should contain:
      | success | true                          |
      | message | Category deleted successfully |
    And the response field "data" should not be present
    When I send a GET request to "/api/admin/categories/{category:Palms}"
    Then the response status should be 404
    And the response should contain:
      | success | false              |
      | message | Category not found |

  @M3-API-17
  Scenario: M3-API-17 Renaming a sub-category to a duplicate name under the same parent is rejected regardless of case
    Given main category "Outdoor" exists
    And sub-category "Cactus" exists under "Outdoor"
    And sub-category "Palms" exists under "Outdoor"
    And I use an Admin token
    When I send a PUT request to "/api/admin/categories/{category:Palms}" with body:
      """
      { "name": "cactus", "parentId": {category:Outdoor} }
      """
    Then the response status should be 409
    And the response should contain:
      | success | false |
    And the response should have only these errors:
      | name | Category name already exists |
    When I send a GET request to "/api/admin/categories/{category:Palms}"
    Then the response status should be 200
    And the response should contain:
      | data.name | Palms |
