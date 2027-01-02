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
