Build a Netdata monitoring agent with the step pack's test settings in a sites folder and prove it with its first webship-js feature.

The launch command below is for Claude Code, the default; the text between the triple quotes can be given to another AI CLI as it is.

```
claude --permission-mode bypassPermissions """
Build the Netdata agent named <name> with the step pack's test settings in this sites folder and test it with webship-js
# ~/workspace/<dev|test|sandboxes|demos> · https://<name>.ddev.site · container-based (DDEV by default)
# the builder deletes a project of the same name first: stop if <name> is an agent somebody still needs
# two containers, each capped at 1 GB: check free -g and df -h / first, build one agent at a time
# the agent monitors its own container only: never mount the host's /proc, /sys or Docker socket, never claim it, no sign-in to any vendor service
# a feature to write or a run to read: the book Automated Functional Testing Recipes first (its README.md, then the matching chapter), from .claude/automated-functional-testing-recipes/ in the project, ~/.claude/automated-functional-testing-recipes/ or https://github.com/webship/webship-js-ai-agent/tree/2.0.x/automated-functional-testing-recipes

1. bash cmd-netdata-project.sh <name> --install
   (the agent, the node webship-node, its host labels and three test alerts)
2. bash cmd-tools-netdata-cli.sh <name>
   tell me the release, the node and what it holds
3. bash cmd-tools-testing.sh <name>
   webship-js, the step pack, its settings and tests/features/site.feature
4. bash cmd-tools-testing.sh <name> --dry-run --path tests/features/site.feature
5. bash cmd-tools-testing.sh <name> --run --path tests/features/site.feature

If a command fails, show the line that failed and stop. Do not retry with other flags.
When the feature is green: the address, the release, how many scenarios and steps passed.
Then ask me whether to keep the agent or remove it with: bash cmd-tools-remove.sh <name>
"""
```
