Feature: The app answers, its form, chat and slow job work
  As the owner of the app
  I want its inputs, its chat and its slow job to work
  So that a build that came out broken is caught before anything else is tested

  # Placed by the workspace's testing setup as a starting point: it is yours to change.
  # The app has no accounts: a scenario opens it. It passes on an app built with --install (the test app of the step
  # pack); for your own app, change the labels, buttons and texts.

  @critical
  Scenario: The app answers and prices an order
    Given I open the app
    Then the "Order" tab should be open
    When I fill in "Name" with "Ada"
    And I set the "Discount (%)" slider to "10"
    And I choose "Black tea" from the "Product" drop-down
    And I pick "Express" for "Delivery"
    And I press "Price the order"
    Then the "Summary" box should read "Ada: 1 x Black tea, 10% off, Express delivery."
    And the app should not show the error message "The quantity must be at least 1."

  Scenario: The chat answers
    Given I open the app
    When I open the "Chat" tab
    And I send "Hello" in the chat
    Then the chat should answer "You said: Hello"
    And the chat should hold 2 messages

  Scenario: A slow job shows its progress, then its result
    Given I open the app
    When I open the "Report" tab
    And I press "Run the report"
    Then the "Report status" output should show the progress "Reading rows"
    When I wait for the app to finish
    Then the "Report status" box should read "Done: 5 rows read."
    And the "Results" table should have 5 rows
