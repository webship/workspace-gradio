---
name: gradio-scenarios
description: Write webship-js scenarios for a Python demo app of the Gradio framework in the Webship Workspace from phrases that exist — the step pack's steps by area (the events of the app with their queue, progress and errors, the message boxes, inputs found by their labels, outputs, tabs, closed sections, examples, tables, a file upload and download, a chat), the traps found on a real app, and three features that pass on an app built with the test app. Use when writing or fixing a scenario for such an app, choosing a step for an input or an output, or turning a manual check of the app into a feature.
---

# gradio-scenarios

Scenarios for an app built with the Gradio plugin (`bash cmd-gradio-project.sh <site> --install`, the test app
of the step pack) in a container-based workspace (DDEV by default), tested with webship-js and
`@webship-js/gradio-steps` once `bash cmd-tools-testing.sh <site>` set the project up. Every phrase below exists
in the pack or in webship-js; a scenario names no platform.

## No accounts

The test app has no accounts: a scenario opens it (`Given I open the app`). Never create an account in a suite.

## The events of the app

A click or a change runs a Python function: its event may wait in the queue behind another one, shows its progress
over its outputs, and leaves "Error" there when the function fails. The pack's steps wait for the event; after a
step of webship-js that presses a button, read an output with the pack (it waits) or wait for the app yourself.

```gherkin
Given I open the app
When I press "Run the report"
Then the "Report status" output should show the progress "Reading rows"
Then the "Report status" output should be waiting in the queue
When I wait for the "Report status" output to finish
When I wait for the app to finish
Then the "Summary" output should show an error
Then the app should show the error message "Please enter a name."
When I close the message "Please enter a name."
```

## Inputs and outputs

```gherkin
When I fill in "Name" with "Ada"
When I check "Gift wrap"
When I set the "Discount (%)" slider to "10"
Then the "Discount (%)" slider should be at "10"
When I choose "Cocoa" from the "Product" drop-down
Then the "Product" drop-down should show "Cocoa"
When I pick "Express" for "Delivery"
Then "Express" should be picked for "Delivery"
When I press "Price the order"
Then the "Summary" box should read "Ada: 1 x Cocoa"
Then the "Counts" box should be empty
```

## Tabs, sections and examples

```gherkin
When I open the "Files" tab
Then the "Order" tab should be open
When I open the "Price list" section
Then the "Price list" section should be closed
When I use the example "Grace"
When I use the example "Cocoa" of "Sample orders"
```

## Tables

```gherkin
Then the "Products" table should have 4 rows
Then the "Products" table should have the columns "Product, Kind, Price"
Then the "Products" table should show a row with "Espresso"
```

## Files and the chat

```gherkin
When I upload "notes.txt" to the "Text file" field
Then the "Report" field should hold the file "report.txt"
When I download the file "report.txt" from the "Report" field
Then the downloaded file name should be "report.txt"
When I clear the "Text file" field
When I send "Hello" in the chat
Then the chat should answer "You said: Hello"
Then the chat should show the message "Hello"
Then the chat should hold 2 messages
When I send the chat example "How are you?"
When I clear the chat
```

## Traps found on a real app

- An event starts a moment after the click: an output read at once can still hold its old value. The pack's
  `the "…" box should read "…"` waits for the new one; webship-js's own `I should see` does not wait for the event.
- One event at a time per queue: a second click waits in the queue ("queue: 1/1") until the first is done, so a
  wait must allow for both. `gradio.jobWait` (or `WEBSHIP_GRADIO_JOB_WAIT`) is that budget.
- A failed function leaves "Error" over its outputs and a red message box; the outputs keep their old values.
- A file's download link is named by the file's size ("35.0 B"), not its name: the pack finds the file by its row.
- A component on a tab that is not open, or in a closed section, is not shown: open the tab or the section first.
- A new page load is a new session: the chat and the outputs start again.

## Examples

- [`examples/order.feature`](examples/order.feature): every input of the order form, its refusals, the examples.
- [`examples/files-and-chat.feature`](examples/files-and-chat.feature): a file upload and download, and the chat.
- [`examples/report.feature`](examples/report.feature): a slow event with its progress and the queue, a table.

Copy them into `tests/features/` of a project of an app built with `--install` and run them:

```bash
bash cmd-tools-testing.sh <site> --run --path tests/features/report.feature
```

## The book

For any automated functional testing in this work (a Gherkin feature, a step definition, choosing a
step, a test run and its failures), read the book *Automated Functional Testing Recipes* first.

- **Where.** Use the first that exists: `.claude/automated-functional-testing-recipes/` in the project,
  `~/.claude/automated-functional-testing-recipes/` (installed by webship/webship-js-ai-agent,
  webship/webship-js-skills or webship/ai-agents), or
  https://github.com/webship/webship-js-ai-agent/tree/2.0.x/automated-functional-testing-recipes
- **How.** Its `README.md` first, then the chapter that matches the task (one file per chapter,
  named by its subject), not the single complete file.
- **Which wins.** The installed webship-js package and the step pack are the source of truth for
  step phrasing. When they differ from the book, follow them and say so.
- **For demo apps.** Start with `ch07-waiting-dynamic-content.md` (waiting on the app's own signals, never on the
  clock), `ch06-form-testing-recipes.md` (inputs and forms) and `ch09-table-list-testing.md` (tables).
