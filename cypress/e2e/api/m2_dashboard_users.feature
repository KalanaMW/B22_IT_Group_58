@api @M2
Feature: M2 Dashboard and User Management (API)

  @M2-API-01
  Scenario: M2-API-01 Dashboard totals include both sale types and exclude the Admin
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
      | Money Plant | Palm     | 30.25 | 13       |
    And an Admin sale of 1 "Snake Plant" exists
    And "nimal_01" with password "Nimal@123" made a purchase of 1 "Money Plant"
    And I use an Admin token
    When I send a GET request to "/api/admin/dashboard/summary"
    Then the response status should be 200
    And the response should contain:
      | success                        | true                                     |
      | message                        | Dashboard summary retrieved successfully |
      | data.categories.mainCategories | 2                                        |
      | data.categories.subCategories  | 3                                        |
      | data.plants.total              | 4                                        |
      | data.plants.lowStock           | 2                                        |
      | data.sales.total               | 2                                        |
      | data.sales.revenue             | 55.75                                    |
      | data.users.total               | 3                                        |
      | data.users.active              | 2                                        |
      | data.users.inactive            | 1                                        |

  @M2-API-02
  Scenario: M2-API-02 A Client cannot read the dashboard
    Given I use a Client token
    When I send a GET request to "/api/admin/dashboard/summary"
    Then the response status should be 403
    And the response should contain:
      | success | false                                              |
      | message | You do not have permission to access this resource |
    And the response field "data" should not be present

  @M2-API-03
  Scenario: M2-API-03 A Client cannot deactivate another Client
    Given these Clients are registered in this order:
      | username | password  | full name    | email          |
      | nimal_01 | Nimal@123 | Nimal Perera | nimal@test.com |
    And I use a Client token
    When I send a PATCH request to "/api/admin/users/{user:nimal_01}/deactivate"
    Then the response status should be 403
    And the response should contain:
      | success | false                                              |
      | message | You do not have permission to access this resource |
    Given I use an Admin token
    When I send a GET request to "/api/admin/users?search=nimal_01"
    Then the response status should be 200
    And the response list "data.content" should contain these items in order:
      | username | status |
      | nimal_01 | ACTIVE |

  @M2-API-04
  Scenario: M2-API-04 Sorting by username ascending returns only Clients
    Given these Clients are registered in this order:
      | username | password  | full name      | email          |
      | nimal_01 | Nimal@123 | Nimal Perera   | nimal@test.com |
      | kamal_02 | Kamal@123 | Kamal Silva    | kamal@test.com |
      | sunil_03 | Sunil@123 | Sunil Fernando | sunil@shop.lk  |
    And Client "kamal_02" is deactivated
    And I use an Admin token
    When I send a GET request to "/api/admin/users?sortBy=username&sortDir=asc"
    Then the response status should be 200
    And the response should contain:
      | success            | true |
      | data.page          | 1    |
      | data.size          | 10   |
      | data.totalElements | 4    |
    And the response list "data.content" should contain these items in order:
      | username | role   |
      | kamal_02 | CLIENT |
      | nimal_01 | CLIENT |
      | sunil_03 | CLIENT |
      | user     | CLIENT |

  @M2-API-05
  Scenario: M2-API-05 Email search ignores case and combines with Active status
    Given these Clients are registered in this order:
      | username | password  | full name      | email          |
      | nimal_01 | Nimal@123 | Nimal Perera   | nimal@test.com |
      | kamal_02 | Kamal@123 | Kamal Silva    | kamal@test.com |
      | sunil_03 | Sunil@123 | Sunil Fernando | sunil@shop.lk  |
    And Client "kamal_02" is deactivated
    And I use an Admin token
    When I send a GET request to "/api/admin/users?search=TEST.COM&status=ACTIVE"
    Then the response status should be 200
    And the response should contain:
      | success            | true |
      | data.totalElements | 1    |
    And the response list "data.content" should contain these items in order:
      | username | email          | status |
      | nimal_01 | nimal@test.com | ACTIVE |

  @M2-API-06
  Scenario: M2-API-06 Page size above 100 is rejected
    Given I use an Admin token
    When I send a GET request to "/api/admin/users?size=101"
    Then the response status should be 400
    And the response should contain:
      | success | false                          |
      | message | Size must be between 1 and 100 |
    And the response field "data" should not be present

  @M2-API-07
  Scenario: M2-API-07 Sorting by email is rejected with both allowed fields
    Given I use an Admin token
    When I send a GET request to "/api/admin/users?sortBy=email"
    Then the response status should be 400
    And the response should contain:
      | success | false |
    And the user sort error should name registeredDate and username
    And the response field "data" should not be present

  @M2-API-08
  Scenario: M2-API-08 Admin deactivates an Active Client
    Given these Clients are registered in this order:
      | username | password  | full name    | email          |
      | nimal_01 | Nimal@123 | Nimal Perera | nimal@test.com |
    And I use an Admin token
    When I send a PATCH request to "/api/admin/users/{user:nimal_01}/deactivate"
    Then the response status should be 200
    And the response should contain:
      | success | true                           |
      | message | User deactivated successfully. |
    When I send a GET request to "/api/admin/users?search=nimal_01"
    Then the response status should be 200
    And the response list "data.content" should contain these items in order:
      | username | status   |
      | nimal_01 | INACTIVE |

  @M2-API-09
  Scenario: M2-API-09 Repeated deactivation leaves the Client Inactive
    Given these Clients are registered in this order:
      | username | password  | full name   | email          |
      | kamal_02 | Kamal@123 | Kamal Silva | kamal@test.com |
    And Client "kamal_02" is deactivated
    And I use an Admin token
    When I send a PATCH request to "/api/admin/users/{user:kamal_02}/deactivate"
    Then the response status should be 409
    And the response should contain:
      | success | false                    |
      | message | User is already inactive |
    When I send a GET request to "/api/admin/users?search=kamal_02"
    Then the response status should be 200
    And the response list "data.content" should contain these items in order:
      | username | status   |
      | kamal_02 | INACTIVE |

  @M2-API-10
  Scenario: M2-API-10 Admin activates an Inactive Client
    Given these Clients are registered in this order:
      | username | password  | full name   | email          |
      | kamal_02 | Kamal@123 | Kamal Silva | kamal@test.com |
    And Client "kamal_02" is deactivated
    And I use an Admin token
    When I send a PATCH request to "/api/admin/users/{user:kamal_02}/activate"
    Then the response status should be 200
    And the response should contain:
      | success | true                         |
      | message | User activated successfully. |
    When I send a GET request to "/api/admin/users?search=kamal_02"
    Then the response status should be 200
    And the response list "data.content" should contain these items in order:
      | username | status |
      | kamal_02 | ACTIVE |

  @M2-API-11
  Scenario: M2-API-11 Repeated activation leaves the Client Active
    Given these Clients are registered in this order:
      | username | password  | full name    | email          |
      | nimal_01 | Nimal@123 | Nimal Perera | nimal@test.com |
    And I use an Admin token
    When I send a PATCH request to "/api/admin/users/{user:nimal_01}/activate"
    Then the response status should be 409
    And the response should contain:
      | success | false                  |
      | message | User is already active |
    When I send a GET request to "/api/admin/users?search=nimal_01"
    Then the response status should be 200
    And the response list "data.content" should contain these items in order:
      | username | status |
      | nimal_01 | ACTIVE |

  @M2-API-12
  Scenario: M2-API-12 The Admin account cannot be deactivated and its token still works
    When I send a POST request to "/api/admin/auth/login" with body:
      """
      { "username": "admin", "password": "Admin@123" }
      """
    Then the response status should be 200
    And I save the response field "data.token" as "T1"
    And I save the response field "data.user.id" as "adminId"
    Given I use the saved token "T1"
    When I send a PATCH request to "/api/admin/users/{adminId}/deactivate"
    Then the response status should be 404
    And the response should contain:
      | success | false          |
      | message | User not found |
    When I send a GET request to "/api/admin/dashboard/summary"
    Then the response status should be 200
    And the response should contain:
      | success | true |

  @M2-API-13
  Scenario: M2-API-13 Activation rejects a missing user
    Given I use an Admin token
    When I send a PATCH request to "/api/admin/users/99999/activate"
    Then the response status should be 404
    And the response should contain:
      | success | false          |
      | message | User not found |
    And the response field "data" should not be present

  @M2-API-14
  Scenario: M2-API-14 Deactivation blocks a previously working Client token
    Given these Clients are registered in this order:
      | username | password  | full name    | email          |
      | nimal_01 | Nimal@123 | Nimal Perera | nimal@test.com |
    When I send a POST request to "/api/client/public/auth/login" with body:
      """
      { "username": "nimal_01", "password": "Nimal@123" }
      """
    Then the response status should be 200
    And I save the response field "data.token" as "T1"
    Given I use the saved token "T1"
    When I send a GET request to "/api/client/me"
    Then the response status should be 200
    And the response should contain:
      | data.username | nimal_01 |
    Given I use an Admin token
    When I send a PATCH request to "/api/admin/users/{user:nimal_01}/deactivate"
    Then the response status should be 200
    And the response should contain:
      | success | true                           |
      | message | User deactivated successfully. |
    Given I use the saved token "T1"
    When I send a GET request to "/api/client/me"
    Then the response status should be 401
    And the response should contain:
      | success | false                                             |
      | message | Your account is inactive. Please contact support. |

  @M2-API-15
  Scenario: M2-API-15 Reactivation does not restore the old Client token
    Given these Clients are registered in this order:
      | username | password  | full name    | email          |
      | nimal_01 | Nimal@123 | Nimal Perera | nimal@test.com |
    When I send a POST request to "/api/client/public/auth/login" with body:
      """
      { "username": "nimal_01", "password": "Nimal@123" }
      """
    Then the response status should be 200
    And I save the response field "data.token" as "T1"
    Given I use an Admin token
    When I send a PATCH request to "/api/admin/users/{user:nimal_01}/deactivate"
    Then the response status should be 200
    And the response should contain:
      | success | true                           |
      | message | User deactivated successfully. |
    When I send a PATCH request to "/api/admin/users/{user:nimal_01}/activate"
    Then the response status should be 200
    And the response should contain:
      | success | true                         |
      | message | User activated successfully. |
    Given I use the saved token "T1"
    When I send a GET request to "/api/client/me"
    Then the response status should be 401
    And the response should contain:
      | success | false                    |
      | message | Invalid or expired token |

  @M2-API-16
  Scenario: M2-API-16 The default list shows the newest registrations first
    Given these Clients are registered in this order:
      | username | password  | full name    | email          |
      | nimal_01 | Nimal@123 | Nimal Perera | nimal@test.com |
      | kamal_02 | Kamal@123 | Kamal Silva  | kamal@test.com |
    And I use an Admin token
    When I send a GET request to "/api/admin/users"
    Then the response status should be 200
    And the response should contain:
      | success            | true |
      | data.page          | 1    |
      | data.size          | 10   |
      | data.totalElements | 3    |
    And the response list "data.content" should contain these items in order:
      | username |
      | kamal_02 |
      | nimal_01 |
      | user     |

  @M2-API-17
  Scenario: M2-API-17 The Inactive filter excludes Active Clients
    Given these Clients are registered in this order:
      | username | password  | full name    | email          |
      | nimal_01 | Nimal@123 | Nimal Perera | nimal@test.com |
      | kamal_02 | Kamal@123 | Kamal Silva  | kamal@test.com |
    And Client "kamal_02" is deactivated
    And I use an Admin token
    When I send a GET request to "/api/admin/users?status=INACTIVE"
    Then the response status should be 200
    And the response should contain:
      | success            | true |
      | data.totalElements | 1    |
    And the response list "data.content" should contain these items in order:
      | username | status   |
      | kamal_02 | INACTIVE |
