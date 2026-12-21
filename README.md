# @webship.co/workspace-netdata

<!-- links:start -->
**Links:** [npm](https://www.npmjs.com/package/@webship.co/workspace-netdata) · [GitHub](https://github.com/webship/workspace-netdata) · [Issues](https://github.com/webship/workspace-netdata/issues) · [Releases](https://github.com/webship/workspace-netdata/releases) · [Webship Workspace](https://webship.co/docs/webship-workspace/1.0.x)
<!-- links:end -->

Netdata for the [Webship Workspace](https://github.com/webship/workspace) dashboard: a builder that makes a real
Netdata monitoring agent in containers (from its official image, monitoring its own container only, never claimed),
with its console page, the local dashboard it ships and its API at the project's address; the test settings of the
step pack; a tool that reads the agent's API, its raised alerts, its log and what it holds; the
[Netdata step pack](https://github.com/webship/netdata-steps) wired into the workspace's testing setup; and its AI
items (two agents, a skill, a command and two prompts), each listed in the workspace folder of its kind.

The workspace is container-based (DDEV by default): an agent is a row like any other, so the row menus the core draws
(start, stop, launch, clone, remove, tests) work on it unchanged. The plugin claims its agents with a file of its own
(`.ddev/config.netdata.yaml`). The agent has no accounts, so the Tests menu's test users find an empty list.

It is made from the reference platform plugin, `@webship.co/workspace-wordpress`.

## Install

```bash
cd ~/workspace
bash core/scripts/plugins.sh --require @webship.co/workspace-netdata --with-needs   # npm install into the dashboard
bash core/scripts/plugins.sh --activate netdata --with-needs                        # plugins.netdata in settings.yml
bash core/scripts/plugins.sh --install netdata                                      # commands, functions, args, AI items
bash core/scripts/plugins.sh --configure netdata                                    # nothing to configure: it has no settings file
```

Or the same steps with the core's command line, from the workspace: `webship-workspace plugin require netdata --with-needs`, then `plugin activate`, `plugin install` (and `plugin configure`) with the same name.

The same four steps are buttons on the dashboard's **Settings → Plugins** page. `--install` is idempotent.
`--uninstall` removes what it placed; an AI item you edited stays. `--remove netdata` then takes the package out of the
dashboard.

Everything the plugin carries lands in the folder it belongs to, when that folder is an active workspace folder:

| What | Lands in |
| --- | --- |
| `cmd-netdata-project.sh`, `cmd-tools-netdata-cli.sh` | every active sites folder: `dev/`, `test/`, `sandboxes/`, `demos/` |
| The agents `netdata-site-builder`, `netdata-tester` | `ai-agents/` |
| The skill `netdata-scenarios` | `ai-skills/` |
| The command `/netdata-test` | `ai-commands/` |
| The prompts `netdata-build-and-test`, `netdata-scenarios-for-an-area` | `ai-prompts/` |

There they are listed like any other item of the folder, and installed into Claude Code from there.

## What it needs

A workspace starts empty, so the manifest says what else this plugin needs (`needs`):

- one sites folder, for the builder and the tool: `dev`, `test`, `sandboxes`, `demos` (`dev` is the one added when none is there). The folder also carries `cmd-tools-testing.sh`, which this plugin's testing hook answers to.
- `ai-agents`, `ai-skills`, `ai-commands` and `ai-prompts`: the AI folders its agents, its skill, its command and its prompts are placed in.

`--require` says so, `--activate` and `--install` stop until the workspace has them, and `--with-needs` adds what is missing first:

```bash
bash core/scripts/plugins.sh --activate netdata --with-needs   # dev and the four AI folders are required, activated and installed first
bash core/scripts/plugins.sh --install netdata
```

Everything the builder runs for an agent runs in containers, through the container tool the workspace already needs:
the agent is a service of the project, and every call to its API runs in the web container. The plugin asks for no
command of its own on the machine. Its agents run on DDEV, the workspace's default runtime; the builder does not offer
the other runtimes of the workspace yet.

An agent is two containers, each capped at 1 GB: the web container (nginx in front of the agent) and `netdata` (the
agent, about 125 MB in use). Nothing is published on the machine.

## The agent monitors its own container, and stays off the cloud

- **None of the machine's `/proc`, `/sys`, `/etc/os-release` or Docker socket is mounted.** The agent sees its own
  processes and the totals the kernel does not separate per container (CPU, memory, disks), as its `/proc` shows them;
  it cannot see or touch a container of the machine.
- **It is never claimed.** No claim token is given, so it never connects to the vendor's cloud service.
  `DO_NOT_TRACK=1` turns its anonymous statistics off, and it is its own registry: a browser that opens it announces it
  to the agent itself, not to the public registry.
- Its database is a volume of the project, removed with it.

## What the package holds

| File | What it is |
| --- | --- |
| `commands/cmd-netdata-project.sh` | The builder, in the Build list as **Netdata (the local dashboard of a monitoring agent)**, installed in every sites folder |
| `commands/cmd-tools-netdata-cli.sh` | The run of an agent: what it is, a path of its API, its raised alerts, a restart, its log, what it holds |
| `scripts/functions/fun-netdata.sh` | The functions both call, and the hooks the core's tools look for (`set_netdata_users`, `add_netdata_users`, `cancel_netdata_users`, `testing_configure_netdata`) |
| `scripts/args/arg-netdata.sh`, `scripts/args/arg-netdata-cli.sh` | Their arguments |
| `testing/site.feature` | The first feature an agent gets when testing is set up |
| `ai/agents/`, `ai/skills/`, `ai/commands/`, `ai/prompts/` | The AI items |
| `features/netdata.feature` | The plugin's own webship-js feature, run against a dashboard with the plugin installed |
| `src/index.ts` | What the dashboard's assistant is told about Netdata |
| `i18n/en.json`, `i18n/ar.json` | The strings the plugin draws, and their Arabic |

## What is different from a CMS

| | WordPress (the reference plugin) | Netdata |
| --- | --- | --- |
| Project | `--project-type=wordpress` | `--project-type=php --webserver-type=nginx-fpm`, no database container; nginx sends every request to the agent |
| Recognised by | The DDEV project type | The file `.ddev/config.netdata.yaml`, the plugin's claim on the project (it tells the web container where the agent answers) |
| Getting the code | `wp core download` | The official image `netdata/netdata` at a pinned release (v2.13.1) |
| Install | `wp core install` | None: the agent starts with its settings (`.ddev/netdata/netdata.conf`) and alerts (`.ddev/netdata/health.d/webship.conf`), read-only files of the project |
| Database | MariaDB | None: the agent keeps its metrics in a volume of the project |
| Accounts | WP-CLI | None: the dashboard is opened without signing in |
| Removing it | `ddev delete` | The same; the agent's volumes go with it |

No public domain and no account anywhere: the agent answers at `https://<name>.ddev.site` through the container
tool's router.

## The commands

`bash <command> --help` is always safe.

### Build an agent

```bash
cd ~/workspace/dev
bash cmd-netdata-project.sh netdatasite --install      # with the step pack's test settings
bash cmd-netdata-project.sh netdatabare                # the agent alone, its node named after the project
```

| Flag | What it does |
| --- | --- |
| `--install` | The test settings of the step pack: the node name `webship-node`, the host labels `environment=test` and `role=webship-test`, and three alerts on the system's uptime: `webship_test_raised` (always a warning), `webship_test_critical` (always critical), `webship_test_clear` (always clear) |
| `--add-users` | Nothing: the agent has no accounts |
| `--launch` | Open the dashboard when it is ready |

The agent answers at `https://netdatasite.ddev.site`: its console page at `/` ("Skip and use the dashboard
anonymously." opens the dashboard), the dashboard it ships at `/v3/`, its API at `/api/`. A project of the same name
is deleted first. The first build pulls the image (about 340 MB); a build after that takes about a minute.

### Work on an agent

```bash
bash cmd-tools-netdata-cli.sh netdatasite                     # release, node, test settings, what it holds
bash cmd-tools-netdata-cli.sh netdatasite --api /v1/info      # a path of the agent's API
bash cmd-tools-netdata-cli.sh netdatasite --alerts            # the alerts raised now
bash cmd-tools-netdata-cli.sh netdatasite --restart           # the project's containers restarted
bash cmd-tools-netdata-cli.sh netdatasite --logs              # the end of the agent's log
bash cmd-tools-netdata-cli.sh netdatasite --counts            # node, claim, host labels, test alerts
```

### Test an agent

```bash
bash cmd-tools-testing.sh netdatasite                  # webship-js, the step pack, its settings, a first feature
bash cmd-tools-testing.sh netdatasite --run            # run the suite in the container
bash cmd-tools-testing.sh netdatasite --run --path tests/features/site.feature
```

`cmd-tools-testing.sh` is the workspace's own. For a Netdata agent it also adds `@webship-js/netdata-steps` to
`package.json`, lists its step definitions in `cucumber.js` after webship-js's own, writes the pack's settings (the
node the steps read, the browser kept on the agent's address), the tags that keep the pack's assertions that must fail
out of a normal run, and the agent's address in place of the starter's `http://localhost:8080`. It places
`tests/features/site.feature` when the project has none. Run it again and it adds what is missing and keeps what you
changed.

A scenario of your own reads like this one, from the step pack's phrases (the skill `netdata-scenarios` lists them by
area):

```gherkin
Feature: The test alerts
  Scenario: A raised alert on its chart and its own page
    Given I am on the dashboard
    When I jump to the chart "system.uptime"
    Then the chart "System Uptime" should show the raised alert "webship_test_raised"
    When I open the alert "webship_test_raised"
    Then the alert page should show the state "warning"
```

`tests/features/site.feature` and the features of the step pack pass on an agent built with `--install`.

## The AI items

`ai/` in the package holds one folder per kind, the manifest's `ai` block names each item, and `--install` places it
in the workspace folder of that kind.

| Kind | Item | Use it to |
| --- | --- | --- |
| Agent | `netdata-site-builder` | Build, maintain or remove an agent with the commands above, in containers only |
| Agent | `netdata-tester` | Set the testing stack up, look at the dashboard in the Playwright MCP browser first, write scenarios from the pack's steps and run them; a suite only reads the agent and never writes a platform name into a step phrase |
| Skill | `netdata-scenarios` | Write a scenario from phrases that exist: the pack's steps by area, the test settings of the build, the traps found on a real agent, and five features that pass on an agent with the test settings |
| Command | `/netdata-test <site> [feature or @tag]` | Run the suite of an agent from inside a session: set up when missing, match every step, run, report what failed and why |
| Prompt | `netdata-build-and-test` | Start a session that builds an agent, says what it is, sets the testing stack up and runs the first feature |
| Prompt | `netdata-scenarios-for-an-area` | Start a session that writes and runs the scenarios of one area of the dashboard |

After `--install` each is in its folder on the dashboard. **Install** there puts an agent, a skill or a command into
Claude Code (`~/.claude/agents`, `~/.claude/skills`, `~/.claude/commands`), or from the command line:

```bash
cd ~/workspace/ai-agents   && bash cmd-tools-ai-items.sh netdata-tester --install
cd ~/workspace/ai-skills   && bash cmd-tools-ai-items.sh netdata-scenarios --install
cd ~/workspace/ai-commands && bash cmd-tools-ai-items.sh netdata-test --install
```

A prompt is not installed: it is the whole `claude …` launch command of a new session, and the dashboard's
**New screen** form lists it as a template. By hand, fill the placeholders in and run the command of the file from the
folder it names.

The items are written for any AI CLI, with Claude Code as the default shape: the frontmatter and the file layout are
Claude Code's, the body of each item is plain Markdown that names no tool or feature of one CLI, a command says in
words what its arguments are, and the text between the triple quotes of a prompt can be given to another AI CLI as it
is.

Every step phrase the items show is checked against the definitions of the step pack and of webship-js
(`tests/fixtures/step-definitions.txt`), and every command and flag against the plugin's own.

## Develop it

```bash
npm install     # builds dist/ (TypeScript)
npm run lint
npm test        # the manifest, the commands, the AI items, the functions against a scaffolded project
```

CI runs the same on Node.js 24 and 26, parses every shell script, and runs the plugin's `features/netdata.feature`
against a dashboard with this plugin installed (`webship/workspace/.github/workflows/plugin-browser-suite.yml`).

## Languages

The strings this plugin draws are in `i18n/en.json`, written from the sources by the core's extractor, and translated in `i18n/ar.json`, which the manifest's `translations` ships. On a dashboard drawn in Arabic the plugin's menus, pages and settings labels are in Arabic; an older dashboard shows the English text.

After changing a text a person reads, run `WORKSPACE_APP=<core>/core/workspace-app npm run i18n` and add its translation to each catalog: `npm test` fails on a string that is not in the catalogs.

## Licence

The plugin is under the ISC licence. Netdata (the agent) is under GPL-3.0; the dashboard it ships is under its vendor's
own UI licence, which allows its use with the agent. The plugin holds none of their code: the builder runs the official
image.

## Sponsor

Webship-js, its step packs, Webship Workspace and its plugins are free and open source. If they help your team, please [sponsor Webship](https://webship.co/sponsor). Sponsorship keeps them working with every new release of the platforms they test.
