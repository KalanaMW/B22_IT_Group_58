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
