@api @M1
Feature: M1 User Roles and Access Control (API)

  @M1-API-01
  Scenario: M1-API-01 A Guest cannot list categories without a token
    Given main category "Indoor" exists
    And I use no token
    When I send a GET request to "/api/admin/categories"
    Then the response status should be 401
    And the response should contain:
      | success | false                   |
      | message | Authentication required |
    And the response field "data" should not be present

  @M1-API-02
  Scenario: M1-API-02 An Admin API rejects a malformed token
    Given I use the token "abc.def.ghi"
    When I send a GET request to "/api/admin/plants"
    Then the response status should be 401
    And the response should contain:
      | success | false                    |
      | message | Invalid or expired token |
    And the response field "data" should not be present

  @M1-API-03
  Scenario: M1-API-03 A Client Protected API rejects a malformed token
    Given I use the token "abc.def.ghi"
    When I send a GET request to "/api/client/purchases"
    Then the response status should be 401
    And the response should contain:
      | success | false                    |
      | message | Invalid or expired token |
    And the response field "data" should not be present

  @M1-API-04
  Scenario: M1-API-04 An Admin token cannot read Client account details
    Given I use an Admin token
    When I send a GET request to "/api/client/me"
    Then the response status should be 403
    And the response should contain:
      | success | false                                              |
      | message | You do not have permission to access this resource |
    And the response field "data" should not be present

  @M1-API-05
  Scenario: M1-API-05 A Client reads only their own account details
    Given Client "nimal_01" exists with password "Nimal@123"
    And I use a Client token
    When I send a GET request to "/api/client/me"
    Then the response status should be 200
    And the response should contain:
      | success       | true                                   |
      | message       | Account details retrieved successfully |
      | data.username | user                                   |
      | data.role     | CLIENT                                 |
      | data.status   | ACTIVE                                 |
    And the response timestamp "data.registeredAt" should be UTC
    And the response field "data.password" should not be present

  @M1-API-06
  Scenario: M1-API-06 The public plant list ignores a malformed token
    Given main category "Indoor" exists
    And sub-category "Succulent" exists under "Indoor"
    And these plants exist:
      | name      | category  | price | quantity |
      | Aloe Vera | Succulent | 12.50 | 10       |
    And I use the token "abc.def.ghi"
    When I send a GET request to "/api/client/public/plants?search=Aloe%20Vera"
    Then the response status should be 200
    And the response should contain:
      | success                     | true                          |
      | message                     | Plants retrieved successfully |
      | data.totalElements          | 1                             |
      | data.content.0.categoryPath | Indoor > Succulent            |
    And the response list "data.content" should have "name" in this order:
      | Aloe Vera |

  @M1-API-07
  Scenario: M1-API-07 The public category list accepts an Admin token
    Given main category "Indoor" exists
    And sub-category "Succulent" exists under "Indoor"
    And I use an Admin token
    When I send a GET request to "/api/client/public/categories"
    Then the response status should be 200
    And the response should contain:
      | success | true                              |
      | message | Categories retrieved successfully |
    And the response list "data" should have "name" in this order:
      | Indoor |
    And the response list "data.0.subCategories" should have "name" in this order:
      | Succulent |

  @M1-API-08
  Scenario: M1-API-08 The public plant details accept a Client token
    Given main category "Indoor" exists
    And sub-category "Succulent" exists under "Indoor"
    And these plants exist:
      | name      | category  | price | quantity |
      | Aloe Vera | Succulent | 12.50 | 10       |
    And I use a Client token
    When I send a GET request to "/api/client/public/plants/{plant:Aloe Vera}"
    Then the response status should be 200
    And the response should contain:
      | success           | true               |
      | data.id           | {plant:Aloe Vera}  |
      | data.name         | Aloe Vera          |
      | data.categoryPath | Indoor > Succulent |

  @M1-API-09
  Scenario: M1-API-09 An API address that does not exist returns 404
    Given I use no token
    When I send a GET request to "/api/client/public/unknown"
    Then the response status should be 404
    And the response should contain:
      | success | false              |
      | message | Resource not found |
    And the response field "data" should not be present

  @M1-API-10
  Scenario: M1-API-10 The dashboard summary does not support DELETE
    Given I use an Admin token
    When I send a DELETE request to "/api/admin/dashboard/summary"
    Then the response status should be 405
    And the response should contain:
      | success | false                                            |
      | message | Method DELETE is not supported for this endpoint |
    And the response field "data" should not be present

  @M1-API-11
  Scenario: M1-API-11 A plant cannot be created through the public plant list
    Given main category "Indoor" exists
    And sub-category "Succulent" exists under "Indoor"
    And I use no token
    When I send a POST request to "/api/client/public/plants" with body:
      """
      { "name": "Mint", "categoryId": {category:Succulent}, "price": 5.00, "quantity": 10 }
      """
    Then the response status should be 405
    And the response should contain:
      | success | false                                          |
      | message | Method POST is not supported for this endpoint |
    When I send a GET request to "/api/client/public/plants?search=Mint"
    Then the response status should be 200
    And the response should contain:
      | success            | true |
      | data.totalElements | 0    |

  @M1-API-12
  Scenario: M1-API-12 A category sent as plain text is rejected
    Given I use an Admin token
    When I send a POST request to "/api/admin/categories" with "text/plain" text:
      """
      Herbs
      """
    Then the response status should be 415
    And the response should contain:
      | success | false                                 |
      | message | Content-Type must be application/json |
    When I send a GET request to "/api/admin/categories?search=Herbs"
    Then the response status should be 200
    And the response should contain:
      | data.totalElements | 0 |

  @M1-API-13
  Scenario: M1-API-13 A category sent as malformed JSON is rejected
    Given I use an Admin token
    When I send a POST request to "/api/admin/categories" with "application/json" text:
      """
      {"name":"Herbs",
      """
    Then the response status should be 400
    And the response should contain:
      | success | false                  |
      | message | Malformed request body |
    When I send a GET request to "/api/admin/categories?search=Herbs"
    Then the response status should be 200
    And the response should contain:
      | data.totalElements | 0 |

  @M1-API-14
  Scenario: M1-API-14 A page after the last page returns an empty list
    Given main category "Indoor" exists
    And I use an Admin token
    When I send a GET request to "/api/admin/categories?page=3"
    Then the response status should be 200
    And the response should contain:
      | success            | true |
      | data.content       | []   |
      | data.page          | 3    |
      | data.totalElements | 1    |
      | data.totalPages    | 1    |

  @M1-API-15
  Scenario: M1-API-15 The health check works without a token
    Given I use no token
    When I send a GET request to "/api/health"
    Then the response status should be 200
    And the response should contain:
      | success       | true                   |
      | message       | Application is running |
      | data.status   | UP                     |
      | data.database | UP                     |

  @M1-API-16
  Scenario: M1-API-16 Categories with the same name are listed in ID order
    Given main category "Outdoor" exists
    And main category "Indoor" exists
    And sub-category "Cactus" exists under "Outdoor"
    And I use an Admin token
    When I send a POST request to "/api/admin/categories" with body:
      """
      { "name": "Cactus", "parentId": {category:Indoor} }
      """
    Then the response status should be 201
    And I save the response field "data.id" as "indoorCactusId"
    When I send a GET request to "/api/admin/categories?sortBy=name&sortDir=asc"
    Then the response status should be 200
    And the response should contain:
      | success | true |
    And the response list "data.content" should have "name" in this order:
      | Cactus  |
      | Cactus  |
      | Indoor  |
      | Outdoor |
    And the response list "data.content" should have "id" in this order:
      | {category:Cactus}  |
      | {indoorCactusId}   |
      | {category:Indoor}  |
      | {category:Outdoor} |

  @M1-API-17
  Scenario: M1-API-17 The category list has the default paging fields and no errors
    Given main category "Indoor" exists
    And I use an Admin token
    When I send a GET request to "/api/admin/categories"
    Then the response status should be 200
    And the response should contain:
      | success            | true                              |
      | message            | Categories retrieved successfully |
      | data.page          | 1                                 |
      | data.size          | 10                                |
      | data.totalElements | 1                                 |
      | data.totalPages    | 1                                 |
      | data.first         | true                              |
      | data.last          | true                              |
    And the response list "data.content" should have "name" in this order:
      | Indoor |
    And the response field "errors" should not be present
