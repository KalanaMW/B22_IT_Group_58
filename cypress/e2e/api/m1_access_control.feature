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
