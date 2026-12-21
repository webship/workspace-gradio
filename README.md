<p align="center"><img src="https://raw.githubusercontent.com/webship/gradio-steps/2.0.x/assets/logo.svg" alt="Gradio logo" width="120"></p>

# @webship.co/workspace-gradio

<!-- links:start -->
**Links:** [npm](https://www.npmjs.com/package/@webship.co/workspace-gradio) · [GitHub](https://github.com/webship/workspace-gradio) · [Issues](https://github.com/webship/workspace-gradio/issues) · [Releases](https://github.com/webship/workspace-gradio/releases) · [Webship Workspace](https://webship.co/docs/webship-workspace/1.0.x)
<!-- links:end -->

Gradio for the [Webship Workspace](https://github.com/webship/workspace) dashboard: a builder that makes a real
Python demo app in containers (the framework at a pinned release on its own Python, and the test app of the step pack:
a tea shop desk with made-up data and plain Python functions, no model and no network call: a form of every common
input, examples, a table, a file upload and download, an echo chat, and a slow report with its progress and the
queue), a tool that runs pip, Python, a restart and the log of an app, the
[Gradio step pack](https://github.com/webship/gradio-steps) wired into the workspace's testing setup, and its
AI items (two agents, a skill, a command and two prompts), each listed in the workspace folder of its kind.

The workspace is container-based (DDEV by default): an app is a row like any other, so the row menus the core draws
(start, stop, launch, clone, remove, tests) work on it unchanged. The plugin claims its apps with a file of its own
(`.ddev/config.gradio.yaml`), so the Tests menu of the row asks the plugin for its test users, and an app has
none (see [No accounts](#no-accounts)).

It is made from the reference platform plugin, `@webship.co/workspace-wordpress`. Each app brings its own language in
its containers: the builder puts uv (one binary) in the project folder, uv fetches a standalone Python there and
installs the app's packages in `.venv/`, and the web container of a generic project runs the app as a daemon. No image
is built and nothing is added to the web image.

## Install

```bash
cd ~/workspace
bash core/scripts/plugins.sh --require @webship.co/workspace-gradio --with-needs   # npm install into the dashboard
bash core/scripts/plugins.sh --activate gradio --with-needs                        # plugins.gradio in settings.yml
bash core/scripts/plugins.sh --install gradio                                      # commands, functions, args, AI items
bash core/scripts/plugins.sh --configure gradio                                    # nothing to configure: it has no settings file
```

Or the same steps with the core's command line, from the workspace: `webship-workspace plugin require gradio --with-needs`, then `plugin activate`, `plugin install` (and `plugin configure`) with the same name.

The same four steps are buttons on the dashboard's **Settings → Plugins** page. `--install` is idempotent.
`--uninstall` removes what it placed; an AI item you edited stays. `--remove gradio` then takes the package out of
the dashboard.

Everything the plugin carries lands in the folder it belongs to, when that folder is an active workspace folder:

| What | Lands in |
| --- | --- |
| `cmd-gradio-project.sh`, `cmd-tools-gradio-cli.sh` | every active sites folder: `dev/`, `test/`, `sandboxes/`, `demos/` |
| The agents `gradio-site-builder`, `gradio-tester` | `ai-agents/` |
| The skill `gradio-scenarios` | `ai-skills/` |
| The command `/gradio-test` | `ai-commands/` |
| The prompts `gradio-build-and-test`, `gradio-scenarios-for-an-area` | `ai-prompts/` |

There they are listed like any other item of the folder, and installed into Claude Code from there.

## What it needs

A workspace starts empty, so the manifest says what else this plugin needs (`needs`):

- one sites folder, for the builder and the tool: `dev`, `test`, `sandboxes`, `demos` (`dev` is the one added when none is there). The folder also carries `cmd-tools-testing.sh` and the Users tools this plugin's hooks answer to.
- `ai-agents`, `ai-skills`, `ai-commands` and `ai-prompts`: the AI folders its agents, its skill, its command and its prompts are placed in.

`--require` says so, `--activate` and `--install` stop until the workspace has them, and `--with-needs` adds what is missing first:

```bash
bash core/scripts/plugins.sh --activate gradio --with-needs   # dev and the four AI folders are required, activated and installed first
bash core/scripts/plugins.sh --install gradio
```

Everything the builder runs for an app runs in containers, through the container tool the workspace already needs:
uv, Python, pip and the app run in the web container, and npm there fetches the test app from the step pack's package.
The plugin asks for no command of its own on the machine (no Python on the host). Its apps run on DDEV, the workspace's
default runtime; the builder does not offer the other runtimes of the workspace yet.

An app is one web container, capped at 1 GB (the app takes about 200 MB), and no database container. Its Python and
packages (about 500 MB) live in the project folder (`.uv/`, `.python/`, `.venv/`) and go with it when it is removed.

## What the package holds

| Path | What it is |
| --- | --- |
| `commands/cmd-gradio-project.sh` | The builder, in the Build list as **Gradio (a Python demo app, with the test app)**, installed into every sites folder |
| `commands/cmd-tools-gradio-cli.sh` | The run of an app: what it is, pip and Python with its own Python, a restart, its log, its files |
| `scripts/functions/fun-gradio.sh` | The bash functions behind both, sourced by bootstrap once installed; the names the core's tools look for (`set_gradio_users`, `add_gradio_users`, `cancel_gradio_users`, `testing_configure_gradio`) |
| `scripts/args/arg-gradio.sh`, `arg-gradio-cli.sh` | Their argparse; the Build form draws the builder's flags from the first |
| `testing/site.feature` | The first feature an app gets when testing is set up |
| `ai/agents/gradio-site-builder.md` | The agent that builds and maintains apps with these commands |
| `ai/agents/gradio-tester.md` | The agent that writes and runs scenarios with the Gradio step pack |
| `ai/skills/gradio-scenarios/` | The skill: the step pack's phrases by area, the traps found on a real app, three example features |
| `ai/commands/gradio-test.md` | The slash command `/gradio-test <site>`: set up, match every step, run, report |
| `ai/prompts/gradio-build-and-test.md`, `gradio-scenarios-for-an-area.md` | Two prompts: whole launch commands for a new session |
| `src/index.ts` | `register(api)`: what the assistant is told about Gradio here |
| `features/gradio.feature` | Scenarios for the dashboard's own browser suite |

The test app itself (`app/` of `@webship-js/gradio-steps`) is not copied here: the builder takes it from the step
pack's package at the release line it pins (`^2.0.0`), so the app the workspace builds is the one the pack's CI proves.
`GRADIO_STEPS_SOURCE=<a package tarball or a checkout of the pack>` takes it from there instead.

The `workspacePlugin` block in `package.json` is the manifest the installer reads.

## What is different from a CMS

A demo app ships no fixed content and has no accounts, and DDEV has no project type for it. The plugin keeps the shape
of the reference and changes only this:

| | WordPress (the reference) | Gradio |
| --- | --- | --- |
| Project | `--project-type=wordpress` | `--project-type=generic --webserver-type=generic`, no database container |
| Recognised by | The DDEV project type | The file `.ddev/config.gradio.yaml`: the app as a daemon of the web container, the router's port, the release, uv's folders, and the plugin's claim on the project |
| Language | PHP of the web image | The app's own Python, fetched by uv into the project folder (3.12 by default, `--python-version`) |
| Getting the code | `wp core download` | The test app of the step pack (`app.py` with `--install`, else a first app of its own), the framework pinned in `requirements.txt`, installed by uv in `.venv/` |
| Install | `wp core install` | Nothing more: the app runs (`python app.py`) on port 7860, analytics off, its uploads in `/tmp/gradio` of the container |
| Database | MariaDB | None |
| Accounts | WP-CLI | None: the app has no accounts |
| Removing it | `ddev delete` | The same (its Python goes with the folder) |
| Tests menu of the row | Reads the project type | The plugin's claim: the core asks the plugin's list (`gradio`), which is empty |

No public domain and no account anywhere: the app answers at `https://<name>.ddev.site` through the container tool's
router. Gradio is under the Apache-2.0 licence.

## No accounts

The app has no accounts: nobody signs in. `set_gradio_users` gives an empty list, so **Add the test users** and
**Cancel the test users** of the row's Tests menu (and `bash cmd-tools-add-users.sh gradiosite gradio`) say so
and change nothing. `--add-users` of the builder is accepted for the Build form and adds nothing.

## The commands

Run them from a sites folder. `--help` is safe on both.

### Build an app

```bash
cd ~/workspace/dev
bash cmd-gradio-project.sh gradiosite --install                                # the test app, the current release (6.34.0)
bash cmd-gradio-project.sh gradiosite --gradio-version 6.34.0 --install        # a release named
bash cmd-gradio-project.sh gradiosite --python-version 3.13 --install          # another Python
bash cmd-gradio-project.sh gradiobare                                          # a first app only: make yours in app.py
```

| Flag | What it does |
| --- | --- |
| `--install` | The test app of the step pack: the "Tea shop desk" with the tabs Order, Files, Chat and Report. Without it the same settings with a first app of its own |
| `--gradio-version <X.Y.Z>` | The release of the framework, `6.34.0` (the current one) by default |
| `--python-version <3.N>` | The Python uv fetches into the project, `3.12` by default |
| `--add-users` | Accepted, and adds nothing: the app has no accounts |
| `--launch` | Open the app when it is ready |

The app answers at `https://gradiosite.ddev.site`. A project of the same name is deleted first. A build takes about
a minute (uv fetches Python and the packages).

### Work on an app

```bash
bash cmd-tools-gradio-cli.sh gradiosite                          # release, Python, address, answering
bash cmd-tools-gradio-cli.sh gradiosite --pip "list"             # pip with the app's own Python, in the web container
bash cmd-tools-gradio-cli.sh gradiosite --python="--version"     # the app's own Python
bash cmd-tools-gradio-cli.sh gradiosite --restart                # the app started again
bash cmd-tools-gradio-cli.sh gradiosite --logs                   # the end of the web container's log
bash cmd-tools-gradio-cli.sh gradiosite --files                  # the app's files with checksums, to compare runs
```

A value of `--pip` or `--python` that starts with a dash is joined to the flag with `=` (`--python="--version"`), or
the tool takes it for an option of its own.

### Test an app

```bash
bash cmd-tools-testing.sh gradiosite                  # webship-js, the step pack, the address, a first feature
bash cmd-tools-testing.sh gradiosite --run            # run the suite in the container
bash cmd-tools-testing.sh gradiosite --run --path tests/features/site.feature
```

`cmd-tools-testing.sh` is the workspace's own. For an app of this plugin it also adds `@webship-js/gradio-steps` to
`package.json`, lists its step definitions in `cucumber.js` after webship-js's own, writes an empty users registry, the
tags that keep the pack's assertions that must fail out of a normal run, the pack's two waits (`gradio.wait` and
`gradio.jobWait`, in seconds), and the app's address in place of the starter's `http://localhost:8080`. It places `tests/features/site.feature` when the project has none. Run it again and it
adds what is missing and keeps what you changed.

A scenario of your own reads like this one, from the step pack's phrases (the skill `gradio-scenarios` lists them
by area):

```gherkin
Feature: The order form
  Scenario: Price an order
    Given I open the app
    When I fill in "Name" with "Ada"
    And I choose "Black tea" from the "Product" drop-down
    And I pick "Express" for "Delivery"
    And I press "Price the order"
    Then the "Summary" box should read "Ada: 1 x Black tea, 0% off, Express delivery."
```

`tests/features/site.feature` and the features of the step pack pass on an app built with `--install`.

## The AI items

`ai/` in the package holds one folder per kind, the manifest's `ai` block names each item, and `--install` places
it in the workspace folder of that kind.

| Kind | Item | Use it to |
| --- | --- | --- |
| Agent | `gradio-site-builder` | Build, maintain or remove an app with the commands above, in containers only |
| Agent | `gradio-tester` | Set the testing stack up, look at the app in the Playwright MCP browser first, write scenarios from the pack's steps and run them; it never writes a platform name into a step phrase |
| Skill | `gradio-scenarios` | Write a scenario from phrases that exist: the pack's steps by area, the traps found on a real app, and three features that pass on an app with the test app |
| Command | `/gradio-test <site> [feature or @tag]` | Run the suite of an app from inside a session: set up when missing, match every step, run, report what failed and why |
| Prompt | `gradio-build-and-test` | Start a session that builds an app, says what it is, sets the testing stack up and runs the first feature |
| Prompt | `gradio-scenarios-for-an-area` | Start a session that writes and runs the scenarios of one area of an app |

After `--install` each is in its folder on the dashboard. **Install** there puts an agent, a skill or a command
into Claude Code (`~/.claude/agents`, `~/.claude/skills`, `~/.claude/commands`), or from the command line:

```bash
cd ~/workspace/ai-agents   && bash cmd-tools-ai-items.sh gradio-tester --install
cd ~/workspace/ai-skills   && bash cmd-tools-ai-items.sh gradio-scenarios --install
cd ~/workspace/ai-commands && bash cmd-tools-ai-items.sh gradio-test --install
```

A prompt is not installed: it is the whole `claude …` launch command of a new session, and the dashboard's
**New screen** form lists it as a template. By hand, fill the placeholders in and run the command of the file from
the folder it names.

The items are written for any AI CLI, with Claude Code as the default shape: the frontmatter and the file layout
are Claude Code's, the body of each item is plain Markdown that names no tool or feature of one CLI, a command says
in words what its arguments are, and the text between the triple quotes of a prompt can be given to another AI CLI
as it is.

Every step phrase the items show is checked against the definitions of the step pack and of webship-js
(`tests/fixtures/step-definitions.txt`), and every command and flag against the plugin's own.

## Develop it

```bash
npm install     # builds dist/ (TypeScript)
npm run lint
npm test        # the manifest, the commands, the AI items, the functions against a scaffolded project
```

CI runs the same on Node.js 24 and 26, parses every shell script, and runs the plugin's `features/gradio.feature`
against a dashboard with this plugin installed (`webship/workspace/.github/workflows/plugin-browser-suite.yml`).

## Languages

The strings this plugin draws are in `i18n/en.json`, written from the sources by the core's extractor, and translated in `i18n/ar.json`, which the manifest's `translations` ships. On a dashboard drawn in Arabic the plugin's menus, pages and settings labels are in Arabic; an older dashboard shows the English text.

After changing a text a person reads, run `WORKSPACE_APP=<core>/core/workspace-app npm run i18n` and add its translation to each catalog: `npm test` fails on a string that is not in the catalogs.

## Sponsor

Webship-js, its step packs, Webship Workspace and its plugins are free and open source. If they help your team, please [sponsor Webship](https://webship.co/sponsor). Sponsorship keeps them working with every new release of the platforms they test.
