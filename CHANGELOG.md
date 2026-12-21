# Changelog

## 1.0.0 (2026-12-21)

- First release: the builder `cmd-netdata-project.sh` (the monitoring agent v2.13.1 from its official image in a
  DDEV project of its own, monitoring its own container only, never claimed, its console page, local dashboard and
  API at the project's address, each container capped at 1 GB; `--install` gives it the test settings of
  `@webship-js/netdata-steps`), the CLI tool `cmd-tools-netdata-cli.sh` (status, `--api`, `--alerts`, `--restart`,
  `--logs`, `--counts`), the testing hook that wires the step pack into the testing setup, and the AI items: the
  agents `netdata-site-builder` and `netdata-tester`, the skill `netdata-scenarios`, the command `/netdata-test` and
  two prompts.
