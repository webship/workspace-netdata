/**
 * Netdata for Webship Workspace: a platform plugin.
 *
 * What the package carries is placed by the installer from the manifest: the builder and the CLI tool in the sites
 * folders, their functions and argparse under core/scripts/plugins/netdata/ (with the first feature of an app),
 * and its AI items (ai/ in this package) in the folder of their kind: the agents in AI Agents, the skill in AI Skills,
 * the command in AI Commands, the prompts in AI Prompts. The dashboard needs nothing drawn for it: the builder is in
 * the Build list because it is a cmd-*-project.sh, the row menus are the core's, the AI items are listed like any
 * other. What register() adds is what the assistant is told.
 *
 * Everything the dashboard is asked for goes through `api`; this package requires nothing from the dashboard's own
 * files, so it can be installed from npm and removed without a trace.
 */

import type { PluginApi } from '@webship.co/workspace-plugin-api';

/**
 * The plugin's name. A Netdata agent is a DDEV project of type php (nginx in front of the agent): the plugin claims
 * it with .ddev/config.netdata.yaml, and the core's tools call its functions under netdata.
 */
export const PLATFORM = 'netdata';

/** The commands the installer places in every sites folder. */
export const COMMANDS = ['cmd-netdata-project.sh', 'cmd-tools-netdata-cli.sh'];

/** The agents the installer places in the AI Agents folder. */
export const AGENTS = ['netdata-site-builder', 'netdata-tester'];

/** The skill the installer places in the AI Skills folder (a folder each, with its SKILL.md). */
export const SKILLS = ['netdata-scenarios'];

/** The slash command the installer places in the AI Commands folder. */
export const AI_COMMANDS = ['netdata-test'];

/** The prompts the installer places in the AI Prompts folder: each a whole launch command for a new session. */
export const PROMPTS = ['netdata-build-and-test', 'netdata-scenarios-for-an-area'];

/** What the assistant is told about Netdata in this workspace. */
export function assistantContext(): string {
  return [
    'Netdata (a plugin, @webship.co/workspace-netdata): a monitoring agent is built with',
    '`bash cmd-netdata-project.sh <name> --install` from a sites folder (dev, test, sandboxes, demos):',
    'a DDEV project of type php with no database container, whose nginx sends https://',
    '<name>.ddev.site to the agent (the official netdata/netdata image at a pinned release): its console page, the local dashboard it ships (/v3/) and its API.',
    'The agent monitors its own container only: none of the host\'s /proc, /sys or Docker socket is mounted; it is never claimed and never connects to a cloud service; each container is capped at 1 GB.',
    'The agent has no accounts: its dashboard is opened without signing in.',
    '`--install` gives it the test settings of the step pack @webship-js/netdata-steps (the node webship-node, the host labels environment=test and role=webship-test, and the alerts webship_test_raised, webship_test_critical and webship_test_clear).',
    '`bash cmd-tools-netdata-cli.sh <name>',
    '` says what the agent is; `--api',
    ' <path>` reads a path of its API, `--alerts` lists the raised alerts,',
    '`--restart` restarts the project, `--logs` shows the agent\'s log, `--counts` says what it holds that a test run could change.',
    '`bash cmd-tools-testing.sh <name>',
    '` sets up webship-js with the Netdata step pack; `--run` runs the suite.',
    `For Netdata work, hand over to the agents ${AGENTS.map((a) => `\`${a}\``).join(' and ')}.`,
    `The plugin also places the skill ${SKILLS.map((a) => `\`${a}\``).join(', ')} (the step pack's phrases, by area) in ai-skills/,`,
    `the command ${AI_COMMANDS.map((a) => `\`/${a} <site>\``).join(', ')} in ai-commands/ and the prompts ${PROMPTS.map((a) => `\`${a}\``).join(' and ')} in ai-prompts/.`,
    'Never sign in to the vendor\'s cloud service and never claim the agent.',
  ].join(' ');
}

export function register(api: PluginApi): void {
  api.addAssistantContext(assistantContext);
}
