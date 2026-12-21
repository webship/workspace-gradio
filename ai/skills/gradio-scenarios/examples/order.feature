@order
Feature: The order form
  Every input is found by its label; the outputs are read once the event of the button has finished.

  Background:
    Given I open the app

  Scenario: Price an order with every input
    When I fill in "Name" with "Ada"
    And I fill in "Quantity" with "2"
    And I set the "Discount (%)" slider to "10"
    And I choose "Cocoa" from the "Product" drop-down
    And I check "Gift wrap"
    And I pick "Express" for "Delivery"
    And I press "Price the order"
    Then the "Summary" box should read "Ada: 2 x Cocoa, 10% off, gift wrapped, Express delivery."
    And the "Total" box should read "13.3"

  Scenario: An order with no name is refused
    When I press "Price the order"
    Then the app should show the error message "Please enter a name."
    And the "Summary" output should show an error

  Scenario: An example fills the inputs
    When I use the example "Grace" of "Sample orders"
    Then the "Product" drop-down should show "Espresso"
    And "Pickup" should be picked for "Delivery"
    And the "Discount (%)" slider should be at "0"

  Scenario: The price list is a closed section
    Then the "Price list" section should be closed
    When I open the "Price list" section
    Then the "Products" table should have 4 rows
    And the "Products" table should have the columns "Product, Kind, Price"
