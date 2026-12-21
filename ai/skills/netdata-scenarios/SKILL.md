---
name: netdata-scenarios
description: Write webship-js scenarios for the local dashboard of a Netdata monitoring agent in the Webship Workspace from phrases that exist — the step pack's steps by area (the agent's console page and the way into the dashboard without signing in, the main menu and its alert counters, live or paused, the time range, the metric sections, jumping to a chart and reading its card, the list of nodes, the list of raised alerts and an alert's page, the agent's own API), the test settings of the build, the traps found on a real agent, and five features that pass on an agent built with the test settings. Use when writing or fixing a scenario for the agent, choosing a step for a chart or an alert, or turning a manual check of the dashboard into a feature.
---

# netdata-scenarios

Scenarios for an agent built with the Netdata plugin (`bash cmd-netdata-project.sh <site> --install`: the agent in a
container of its own, its console page, the dashboard it ships and its API at the project's address, the step pack's
test settings) in a container-based workspace (DDEV by default), tested with webship-js and
`@webship-js/netdata-steps` once `bash cmd-tools-testing.sh <site>` set the project up. Every phrase below exists in
the pack or in webship-js; a scenario names no platform.

## What the build gives the agent

No accounts: the dashboard is opened without signing in. With `--install`: the node name `webship-node`, the host
labels `environment=test` and `role=webship-test`, and three alerts on the system's uptime whose state never changes:
`webship_test_raised` (always a warning), `webship_test_critical` (always critical), `webship_test_clear` (always
clear). A suite only reads the agent; it never changes its settings.

## The console page and the frame

```gherkin
Given I am on the agent console
Then the agent console should show the node "webship-node"
When I open the "System" tab of the agent console
When I skip the sign-in
Given I am on the dashboard
When I open "Alerts" from the menu
Then the menu should offer "Metrics"
Then the menu should count 1 warning alert
Then the menu should count 1 critical alert
When I pause the live refresh
When I resume the live refresh
Then the dashboard should be live
When I choose the time range "Last 1 hour"
Then the time range should be "1 hour"
When I open the "Memory" section
Then the sections should not include "Kubernetes"
```

## Charts

```gherkin
When I jump to the chart "system.uptime"
Then the chart "System Uptime" should be shown
Then the chart "system.cpu" should show the dimension "user"
Then the chart "System Uptime" should show data
Then the chart "System Uptime" should show the raised alert "webship_test_raised"
```

## Lists

```gherkin
Then the node "webship-node" should be listed
Then the node "webship-node" should show "1" in the "Alerts" column
Then the alert "webship_test_raised" should be raised as "warning"
Then the alert "webship_test_clear" should not be raised
When I open the alert "webship_test_raised"
Then the alert page should show the state "warning"
```

## The agent's own API

```gherkin
Then the agent should not be claimed
Then the agent should report the node "webship-node"
Then the agent should have the host label "role" set to "webship-test"
Then the agent should have the chart "system.uptime"
Then the agent should have data for the chart "system.cpu"
Then the agent should report the alert "webship_test_clear" as "CLEAR"
```

## Traps found on a real agent

- The dashboard draws only the charts near the view: jump to a chart far down the page before a step reads it.
- With the cloud service reachable the browser loads the vendor's newest dashboard instead of the agent's copy:
  keep `monitoring.offline` on (the default), and open `Given I am on the dashboard` (the agent's `/v3/`).
- The list of raised alerts writes an alert's name with spaces for its underscores; the steps read either spelling.
- The "Alerts" column of the list of nodes shows two badges (critical, then warning): one of each reads "1 1".
- Logs, Live (processes) and the other functions show only on a claimed agent: leave them out.
- The time range and the live refresh live in the browser: a scenario changes nothing on the agent.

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
- **For Netdata.** Start with `ch07-waiting-dynamic-content.md` (waiting on the app's own signals, never on the clock)
  and `ch11-api-testing-recipes.md` (the agent's own API).

## Examples

Five features that pass on an agent built with `--install`, in `examples/`: `examples/console.feature`,
`examples/dashboard.feature`, `examples/charts.feature`, `examples/alerts.feature`, `examples/api.feature`.
