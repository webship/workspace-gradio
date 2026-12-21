@report
Feature: A slow event, its progress and the queue
  The report reads its rows one by one and shows how far it is; a second event waits in the queue.

  Background:
    Given I open the app
    And I open the "Report" tab

  Scenario: The report shows its progress, then its rows
    When I set the "Rows" slider to "6"
    And I press "Run the report"
    Then the "Report status" output should show the progress "Reading rows"
    When I wait for the "Report status" output to finish
    Then the "Report status" box should read "Done: 6 rows read."
    And the "Results" table should have 6 rows

  Scenario: A second event waits for the first
    When I press "Warm up"
    And I press "Run the report"
    Then the "Report status" output should be waiting in the queue
    When I wait for the app to finish
    Then the "Warm-up status" box should read "Warm."
    And the "Report status" box should read "Done: 5 rows read."
