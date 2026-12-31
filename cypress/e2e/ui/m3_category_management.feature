@ui @M3
Feature: M3 Category Management (UI)

  @M3-UI-01
  Scenario: M3-UI-01 Category list shows 10 categories per page sorted by ID ascending
    Given main category "Indoor" exists
    And main category "Outdoor" exists
    And main category "Herbs" exists
    And sub-category "Ferns" exists under "Indoor"
    And sub-category "Aloe" exists under "Indoor"
    And sub-category "Ivy" exists under "Indoor"
    And sub-category "Cactus" exists under "Outdoor"
    And sub-category "Palms" exists under "Outdoor"
    And sub-category "Trees" exists under "Outdoor"
    And sub-category "Mint" exists under "Herbs"
    And sub-category "Basil" exists under "Herbs"
    And sub-category "Thyme" exists under "Herbs"
    And I am logged in to the Admin App
    When I open the page "/admin/categories"
    Then the list should have these columns:
      | ID      |
      | Name    |
      | Parent  |
      | Actions |
    And "add-category" should show "Add Category"
    And "list-summary" should show "Showing 1–10 of 12 categories"
    And the list should show only these "ID" values in this order:
      | {category:Indoor}  |
      | {category:Outdoor} |
      | {category:Herbs}   |
      | {category:Ferns}   |
      | {category:Aloe}    |
      | {category:Ivy}     |
      | {category:Cactus}  |
      | {category:Palms}   |
      | {category:Trees}   |
      | {category:Mint}    |
    And the list should show only these "Name" values in this order:
      | Indoor  |
      | Outdoor |
      | Herbs   |
      | Ferns   |
      | Aloe    |
      | Ivy     |
      | Cactus  |
      | Palms   |
      | Trees   |
      | Mint    |
    And every row in the list should have the buttons "Edit" and "Delete"
    When I go to page 2
    Then "list-summary" should show "Showing 11–12 of 12 categories"
    And the list should show only these "ID" values in this order:
      | {category:Basil} |
      | {category:Thyme} |
    And the list should show only these "Name" values in this order:
      | Basil |
      | Thyme |

  @M3-UI-02
  Scenario: M3-UI-02 Searching categories is partial and case-insensitive
    Given main category "Indoor" exists
    And main category "Outdoor" exists
    And sub-category "Palms" exists under "Outdoor"
    And sub-category "Cactus" exists under "Outdoor"
    And sub-category "Cacti Mix" exists under "Indoor"
    And I am logged in to the Admin App
    When I open the page "/admin/categories"
    Then "list-summary" should show "Showing 1–5 of 5 categories"
    When I enter "cAC" in "category-search"
    And I click "category-search-button"
    Then the list should show only these "Name" values in this order:
      | Cactus    |
      | Cacti Mix |

  @M3-UI-03
  Scenario: M3-UI-03 Filtering categories by parent shows only its sub-categories
    Given main category "Outdoor" exists
    And sub-category "Cactus" exists under "Outdoor"
    And sub-category "Palms" exists under "Outdoor"
    And main category "Indoor" exists
    And sub-category "Ferns" exists under "Indoor"
    And I am logged in to the Admin App
    When I open the page "/admin/categories"
    Then "list-summary" should show "Showing 1–5 of 5 categories"
    When I select "Outdoor" in "category-parent-filter"
    Then the list should show only these "Name" values in this order:
      | Cactus |
      | Palms  |
    And the list should show these rows:
      | Name   | Parent  |
      | Cactus | Outdoor |
      | Palms  | Outdoor |

  @M3-UI-04
  Scenario: M3-UI-04 Sorting categories by Parent puts main categories first ascending and last descending
    Given main category "Outdoor" exists
    And main category "Indoor" exists
    And sub-category "Palms" exists under "Outdoor"
    And sub-category "Ferns" exists under "Indoor"
    And I am logged in to the Admin App
    When I open the page "/admin/categories"
    Then "list-summary" should show "Showing 1–4 of 4 categories"
    When I click the column header "Parent"
    Then the list should show only these "Name" values in this order:
      | Outdoor |
      | Indoor  |
      | Ferns   |
      | Palms   |
    When I click the column header "Parent"
    Then the list should show only these "Name" values in this order:
      | Palms   |
      | Ferns   |
      | Outdoor |
      | Indoor  |

  @M3-UI-05
  Scenario: M3-UI-05 Searching with no matching category displays "No category found"
    Given main category "Indoor" exists
    And main category "Outdoor" exists
    And sub-category "Cactus" exists under "Outdoor"
    And I am logged in to the Admin App
    When I open the page "/admin/categories"
    Then "list-summary" should show "Showing 1–3 of 3 categories"
    When I enter "Zzz" in "category-search"
    And I click "category-search-button"
    Then "categories-empty" should show "No category found"

  @M3-UI-06
  Scenario: M3-UI-06 Admin adds a main category with surrounding spaces trimmed
    Given I am logged in to the Admin App
    When I open the page "/admin/categories"
    And I click "add-category"
    Then I should be on the page "/admin/categories/add"
    When I enter "  Fern  " in "category-name"
    And I click "category-save"
    Then I should be on the page "/admin/categories"
    And I should see the message "Category created successfully"
    And the list should show these rows:
      | Name | Parent |
      | Fern | —      |

  @M3-UI-07
  Scenario: M3-UI-07 Parent dropdown lists only main categories when adding a 3-character sub-category
    Given main category "Indoor" exists
    And main category "Outdoor" exists
    And sub-category "Cactus" exists under "Outdoor"
    And I am logged in to the Admin App
    When I open the page "/admin/categories/add"
    Then the options in "category-parent" should be:
      | None (main category) |
      | Indoor               |
      | Outdoor              |
    When I enter "Ivy" in "category-name"
    And I select "Outdoor" in "category-parent"
    And I click "category-save"
    Then I should be on the page "/admin/categories"
    And I should see the message "Category created successfully"
    And the list should show these rows:
      | Name | Parent  |
      | Ivy  | Outdoor |

  @M3-UI-08
  Scenario: M3-UI-08 Adding a 2-character category name shows a length validation error
    Given I am logged in to the Admin App
    When I open the page "/admin/categories/add"
    And I enter "Ab" in "category-name"
    And I click "category-save"
    Then I should see the error "Category name must be between 3 and 10 characters" below "category-name"
    And I should be on the page "/admin/categories/add"

  @M3-UI-09
  Scenario: M3-UI-09 Edit Category excludes the category being edited from Parent dropdown and saves a 10-character name
    Given main category "Indoor" exists
    And main category "Outdoor" exists
    And main category "Herbs" exists
    And I am logged in to the Admin App
    When I open the page "/admin/categories"
    And I click "Edit" in the "Indoor" row
    Then I should be on the page "/admin/categories/edit/{category:Indoor}"
    And the options in "category-parent" should be:
      | None (main category) |
      | Herbs                |
      | Outdoor              |
    When I enter "Houseplant" in "category-name"
    And I click "category-save"
    Then I should be on the page "/admin/categories"
    And I should see the message "Category updated successfully"
    And the list should show only these "ID" values in this order:
      | {category:Indoor}  |
      | {category:Outdoor} |
      | {category:Herbs}   |
    And the list should show only these "Name" values in this order:
      | Houseplant |
      | Outdoor    |
      | Herbs      |
    And the list should show these rows:
      | Name       | Parent |
      | Houseplant | —      |

  @M3-UI-10
  Scenario: M3-UI-10 Moving a main category that has sub-categories under another category is rejected
    Given main category "Outdoor" exists
    And sub-category "Cactus" exists under "Outdoor"
    And main category "Indoor" exists
    And I am logged in to the Admin App
    When I open the page "/admin/categories/edit/{category:Outdoor}"
    And I select "Indoor" in "category-parent"
    And I click "category-save"
    Then I should see the error "A category with sub-categories cannot be moved under another category" below "category-parent"
    And I should be on the page "/admin/categories/edit/{category:Outdoor}"
    When I open the page "/admin/categories"
    Then the list should show these rows:
      | Name    | Parent |
      | Outdoor | —      |

  @M3-UI-11
  Scenario: M3-UI-11 Turning a sub-category that has plants into a main category is rejected
    Given main category "Outdoor" exists
    And sub-category "Cactus" exists under "Outdoor"
    And these plants exist:
      | name          | category | price | quantity |
      | Barrel Cactus | Cactus   | 10.00 | 5        |
    And I am logged in to the Admin App
    When I open the page "/admin/categories/edit/{category:Cactus}"
    And I select "None (main category)" in "category-parent"
    And I click "category-save"
    Then I should see the error "A category with plants must stay a sub-category" below "category-parent"
    And I should be on the page "/admin/categories/edit/{category:Cactus}"
    When I open the page "/admin/categories"
    Then the list should show these rows:
      | Name   | Parent  |
      | Cactus | Outdoor |

  @M3-UI-12
  Scenario: M3-UI-12 Opening the Edit page for a non-existent category ID shows "Category not found"
    Given I am logged in to the Admin App
    When I open the page "/admin/categories/edit/999999"
    Then "category-not-found" should show "Category not found"
    And "back-to-categories" should show "Back to Categories"
    And "category-form" should not be visible

  @M3-UI-13
  Scenario: M3-UI-13 Admin deletes an unused sub-category after confirming the prompt
    Given main category "Outdoor" exists
    And sub-category "Palms" exists under "Outdoor"
    And I am logged in to the Admin App
    When I open the page "/admin/categories"
    And I click "Delete" in the "Palms" row
    Then the dialog should show 'Are you sure you want to delete the category "Palms"?'
    When I confirm the dialog
    Then I should see the message "Category deleted successfully"
    And the list should show only these "Name" values in this order:
      | Outdoor |

  @M3-UI-14
  Scenario: M3-UI-14 Deleting a sub-category with 2 plants shows plural plants error
    Given main category "Outdoor" exists
    And sub-category "Cactus" exists under "Outdoor"
    And these plants exist:
      | name          | category | price | quantity |
      | Barrel Cactus | Cactus   | 10.00 | 5        |
      | Golden Cactus | Cactus   | 12.00 | 5        |
    And I am logged in to the Admin App
    When I open the page "/admin/categories"
    And I click "Delete" in the "Cactus" row
    And I confirm the dialog
    Then I should see the message "Category cannot be deleted because it has 2 plants."
    And the list should show these rows:
      | Name   | Parent  |
      | Cactus | Outdoor |

  # Fails because of BUG-014: delete message mentions only the 2 sub-categories, not the 1 plant in a sub-category
  @M3-UI-15 @known-bug @BUG-014
  Scenario: M3-UI-15 Deleting a main category with 2 sub-categories and 1 plant in a sub-category mentions both
    Given main category "Outdoor" exists
    And sub-category "Cactus" exists under "Outdoor"
    And sub-category "Palms" exists under "Outdoor"
    And these plants exist:
      | name          | category | price | quantity |
      | Barrel Cactus | Cactus   | 10.00 | 5        |
    And I am logged in to the Admin App
    When I open the page "/admin/categories"
    And I click "Delete" in the "Outdoor" row
    And I confirm the dialog
    Then I should see the message "Category cannot be deleted because it has 2 sub-categories and 1 plant."
    And the list should show only these "Name" values in this order:
      | Outdoor |
      | Cactus  |
      | Palms   |

  @M3-UI-16
  Scenario: M3-UI-16 Cancelling Edit Category returns to the list without saving changes
    Given main category "Indoor" exists
    And I am logged in to the Admin App
    When I open the page "/admin/categories/edit/{category:Indoor}"
    And I enter "Plants" in "category-name"
    And I click "category-cancel"
    Then I should be on the page "/admin/categories"
    And I should see no message
    And the list should show only these "Name" values in this order:
      | Indoor |

  @M3-UI-17
  Scenario: M3-UI-17 Cancelling the delete prompt keeps the sub-category in the list
    Given main category "Outdoor" exists
    And sub-category "Palms" exists under "Outdoor"
    And I am logged in to the Admin App
    When I open the page "/admin/categories"
    And I click "Delete" in the "Palms" row
    Then the dialog should show 'Are you sure you want to delete the category "Palms"?'
    When I cancel the dialog
    Then I should see no message
    And the list should show these rows:
      | Name  | Parent  |
      | Palms | Outdoor |
