@files @chat
Feature: Files and the chat
  A text file goes in, a report comes out; the chat answers each message.

  Background:
    Given I open the app

  Scenario: Count the words of a file and download the report
    When I open the "Files" tab
    And I upload "notes.txt" to the "Text file" field
    And I press "Count the words"
    Then the "Counts" box should read "3 lines, 12 words"
    And the "Report" field should hold the file "report.txt"
    When I download the file "report.txt" from the "Report" field
    Then the downloaded file name should be "report.txt"

  Scenario: The chat answers, then is cleared
    When I open the "Chat" tab
    And I send "Hello" in the chat
    Then the chat should answer "You said: Hello"
    And the chat should hold 2 messages
    When I clear the chat
    Then the chat should hold 0 messages
