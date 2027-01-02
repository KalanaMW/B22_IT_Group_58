@api @M6
Feature: M6 Sales and Purchases (API)

  Background:
    Given main category "Indoor" exists
    And sub-category "Foliage" exists under "Indoor"

  @M6-API-01
  Scenario: M6-API-01 Sell the exact stock as Admin
    Given these plants exist:
      | name        | category | price | quantity |
      | Snake Plant | Foliage  | 15.00 | 5        |
    And I use an Admin token
    When I send a POST request to "/api/admin/sales" with body:
      """
      {"plantId":{plant:Snake Plant},"quantity":5}
      """
    Then the response status should be 201
    And the response should contain:
      | success           | true                        |
      | message           | Sale completed successfully |
      | data.plantName    | Snake Plant                 |
      | data.quantity     | 5                           |
      | data.unitPrice    | 15                          |
      | data.totalPrice   | 75                          |
      | data.customer     | Admin                       |
      | data.customerType | ADMIN                       |
    And the response timestamp "data.soldDate" should be UTC
    When I send a GET request to "/api/admin/plants/{plant:Snake Plant}"
    Then the response status should be 200
    And the response should contain:
      | data.quantity | 0 |

  @M6-API-02
  Scenario: M6-API-02 Reject a sale above available stock
    Given these plants exist:
      | name        | category | price | quantity |
      | Snake Plant | Foliage  | 15.00 | 5        |
    And I use an Admin token
    When I send a POST request to "/api/admin/sales" with body:
      """
      {"plantId":{plant:Snake Plant},"quantity":6}
      """
    Then the response status should be 400
    And the response should contain:
      | success         | false                           |
      | message         | Validation failed               |
      | errors.quantity | Only 5 items available in stock |
    And "Snake Plant" should still have stock 5 with no sales recorded

  @M6-API-03
  Scenario: M6-API-03 Reject a sale quantity of zero
    Given these plants exist:
      | name        | category | price | quantity |
      | Snake Plant | Foliage  | 15.00 | 5        |
    And I use an Admin token
    When I send a POST request to "/api/admin/sales" with body:
      """
      {"plantId":{plant:Snake Plant},"quantity":0}
      """
    Then the response status should be 400
    And the response should contain:
      | success         | false                          |
      | message         | Validation failed              |
      | errors.quantity | Quantity must be greater than 0 |
    And "Snake Plant" should still have stock 5 with no sales recorded

  @M6-API-04
  Scenario: M6-API-04 Report only the wrong-type plant ID
    Given I use an Admin token
    When I send a POST request to "/api/admin/sales" with body:
      """
      {"plantId":"abc"}
      """
    Then the response status should be 400
    And the response should contain:
      | success | false             |
      | message | Validation failed |
    And the response should have only these errors:
      | plantId | Plant must be a valid plant ID |
    When I send a GET request to "/api/admin/sales"
    Then the response status should be 200
    And the response should contain:
      | data.totalElements | 0 |

  @M6-API-05
  Scenario: M6-API-05 Reject a sale for an unknown plant
    Given I use an Admin token
    When I send a POST request to "/api/admin/sales" with body:
      """
      {"plantId":99999,"quantity":1}
      """
    Then the response status should be 400
    And the response should contain:
      | success        | false             |
      | message        | Validation failed |
      | errors.plantId | Plant not found   |
    When I send a GET request to "/api/admin/sales"
    Then the response status should be 200
    And the response should contain:
      | data.totalElements | 0 |

  @M6-API-06
  Scenario: M6-API-06 Reject a sale of an out-of-stock plant
    Given these plants exist:
      | name       | category | price | quantity |
      | Peace Lily | Foliage  | 20.00 | 0        |
    And I use an Admin token
    When I send a POST request to "/api/admin/sales" with body:
      """
      {"plantId":{plant:Peace Lily},"quantity":1}
      """
    Then the response status should be 409
    And the response should contain:
      | success | false                      |
      | message | This plant is out of stock |
    And "Peace Lily" should still have stock 0 with no sales recorded

  @M6-API-07 @known-bug @BUG-001
  Scenario: M6-API-07 Deleting a purchase removes it and restores stock
    Given these plants exist:
      | name        | category | price | quantity |
      | Snake Plant | Foliage  | 15.00 | 5        |
    And the default Client has bought 2 "Snake Plant"
    And I use an Admin token
    When I send a DELETE request to "/api/admin/sales/{lastPurchase}"
    Then the response status should be 200
    And the response should contain:
      | success | true                      |
      | message | Sale deleted successfully |
    And the response field "data" should not be present
    Given I use a Client token
    When I send a GET request to "/api/client/purchases"
    Then the response status should be 200
    And the response should contain:
      | data.totalElements | 0  |
      | data.content       | [] |
    Given I use an Admin token
    When I send a GET request to "/api/admin/plants/{plant:Snake Plant}"
    Then the response status should be 200
    And the response should contain:
      | data.quantity | 5 |

  @M6-API-08
  Scenario: M6-API-08 Deleting an unknown sale returns not found
    Given I use an Admin token
    When I send a DELETE request to "/api/admin/sales/99999"
    Then the response status should be 404
    And the response should contain:
      | success | false          |
      | message | Sale not found |

  @M6-API-09
  Scenario: M6-API-09 Reject a reversed sold date range
    Given I use an Admin token
    When I send a GET request to "/api/admin/sales?soldFrom=2026-11-20&soldTo=2026-11-10"
    Then the response status should be 400
    And the response should contain:
      | success | false                                |
      | message | soldFrom must be on or before soldTo |
    And the response field "data" should not be present

  @M6-API-10 @known-bug @BUG-001
  Scenario: M6-API-10 A successful purchase appears in Sales and reduces stock
    Given these plants exist:
      | name      | category | price | quantity |
      | Aloe Vera | Foliage  | 8.50  | 12       |
    And I use a Client token
    When I send a POST request to "/api/client/purchases" with body:
      """
      {"plantId":{plant:Aloe Vera},"quantity":4}
      """
    Then the response status should be 201
    And the response should contain:
      | success         | true                             |
      | message         | Purchase completed successfully. |
      | data.plantName  | Aloe Vera                        |
      | data.quantity   | 4                                |
      | data.unitPrice  | 8.50                             |
      | data.totalPrice | 34.00                            |
    And the response timestamp "data.purchaseDate" should be UTC
    And I save the response field "data.id" as "saleId"
    Given I use an Admin token
    When I send a GET request to "/api/admin/sales?customerType=CLIENT"
    Then the response status should be 200
    And the response should contain:
      | data.content.0.id           | {saleId}  |
      | data.content.0.plantName    | Aloe Vera |
      | data.content.0.quantity     | 4         |
      | data.content.0.customer     | user      |
      | data.content.0.customerType | CLIENT    |
    When I send a GET request to "/api/admin/plants/{plant:Aloe Vera}"
    Then the response status should be 200
    And the response should contain:
      | data.quantity | 8 |

  @M6-API-11
  Scenario: M6-API-11 Reject a fractional purchase quantity
    Given these plants exist:
      | name        | category | price | quantity |
      | Snake Plant | Foliage  | 15.00 | 5        |
    And I use a Client token
    When I send a POST request to "/api/client/purchases" with body:
      """
      {"plantId":{plant:Snake Plant},"quantity":2.5}
      """
    Then the response status should be 400
    And the response should contain:
      | success         | false                           |
      | message         | Validation failed               |
      | errors.quantity | Quantity must be a whole number |
    When I send a GET request to "/api/client/plants/{plant:Snake Plant}/buy-info"
    Then the response status should be 200
    And the response should contain:
      | data.availableStock | 5 |
    When I send a GET request to "/api/client/purchases"
    Then the response status should be 200
    And the response should contain:
      | data.totalElements | 0 |

  @M6-API-12
  Scenario: M6-API-12 Guests cannot purchase
    Given these plants exist:
      | name        | category | price | quantity |
      | Snake Plant | Foliage  | 15.00 | 5        |
    And I use no token
    When I send a POST request to "/api/client/purchases" with body:
      """
      {"plantId":{plant:Snake Plant},"quantity":1}
      """
    Then the response status should be 401
    And the response should contain:
      | success | false                   |
      | message | Authentication required |
    And "Snake Plant" should still have stock 5 with no sales recorded

  @M6-API-13
  Scenario: M6-API-13 Buy information shows exact stock and price
    Given these plants exist:
      | name      | category | price | quantity |
      | Aloe Vera | Foliage  | 8.50  | 12       |
    And I use a Client token
    When I send a GET request to "/api/client/plants/{plant:Aloe Vera}/buy-info"
    Then the response status should be 200
    And the response should contain:
      | success             | true              |
      | data.plantId        | {plant:Aloe Vera} |
      | data.plantName      | Aloe Vera         |
      | data.unitPrice      | 8.50              |
      | data.availableStock | 12                |
      | data.outOfStock     | false             |

  @M6-API-14 @known-bug @BUG-002
  Scenario: M6-API-14 List only the Client's own purchases, newest first by default
    Given these plants exist:
      | name        | category | price | quantity |
      | Snake Plant | Foliage  | 15.00 | 5        |
      | Aloe Vera   | Foliage  | 8.50  | 12       |
    And the default Client has bought 1 "Snake Plant"
    And the last purchase was recorded at "2026-11-26T04:10:00Z"
    And I remember the last purchase as "olderPurchase"
    And the default Client has bought 3 "Aloe Vera"
    And the last purchase was recorded at "2026-11-26T04:12:00Z"
    And I remember the last purchase as "newerPurchase"
    And Client "nimal01" exists with password "Nimal@123"
    And Client "nimal01" with password "Nimal@123" has bought 2 "Snake Plant"
    And I use a Client token
    When I send a GET request to "/api/client/purchases"
    Then the response status should be 200
    And the response list "data.content" should have "plantName" in this order:
      | Aloe Vera   |
      | Snake Plant |
    And the response should contain:
      | success                   | true            |
      | data.totalElements        | 2               |
      | data.content.0.id         | {newerPurchase} |
      | data.content.0.quantity   | 3               |
      | data.content.0.unitPrice  | 8.50            |
      | data.content.0.totalPrice | 25.50           |
      | data.content.1.id         | {olderPurchase} |
      | data.content.1.quantity   | 1               |
      | data.content.1.unitPrice  | 15              |
      | data.content.1.totalPrice | 15              |

  @M6-API-15
  Scenario: M6-API-15 Admin role cannot open the Client purchase history
    Given I use an Admin token
    When I send a GET request to "/api/client/purchases"
    Then the response status should be 403
    And the response should contain:
      | success | false                                              |
      | message | You do not have permission to access this resource |
    And the response field "data" should not be present

  @M6-API-16 @known-bug @BUG-001
  Scenario: M6-API-16 Only one Client can buy the last item
    Given these plants exist:
      | name        | category | price | quantity |
      | Snake Plant | Foliage  | 15.00 | 1        |
    And Client "nimal_01" exists with password "Nimal@123"
    When the default Client and "nimal_01" with password "Nimal@123" buy the last "Snake Plant" together
    Then exactly one purchase should succeed and one should be refused as out of stock
    Given I use an Admin token
    When I send a GET request to "/api/admin/plants/{plant:Snake Plant}"
    Then the response status should be 200
    And the response should contain:
      | data.quantity | 0 |
    When I send a GET request to "/api/admin/sales"
    Then the response status should be 200
    And the response should contain:
      | data.totalElements | 1 |

  @M6-API-17
  Scenario: M6-API-17 Filter sales using inclusive Sri Lanka calendar days
    Given these plants exist:
      | name        | category | price | quantity |
      | Snake Plant | Foliage  | 15.00 | 5        |
    And these Admin sales of "Snake Plant" exist:
      | utc                  |
      | 2026-11-25T18:29:00Z |
      | 2026-11-25T19:00:00Z |
      | 2026-11-26T18:29:00Z |
      | 2026-11-26T18:30:00Z |
    And I use an Admin token
    When I send a GET request to "/api/admin/sales?soldFrom=2026-11-26&soldTo=2026-11-26"
    Then the response status should be 200
    And the response should contain:
      | data.totalElements | 2 |
    And the response list "data.content" should have "soldDate" in this order:
      | 2026-11-26T18:29:00Z |
      | 2026-11-25T19:00:00Z |
