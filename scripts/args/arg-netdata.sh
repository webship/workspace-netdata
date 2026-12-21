#!/usr/bin/env bash

argparse "$@" <<ARGEOF || exit 1
parser.add_argument('PROJECT_NAME',
                    help='The name of the project: its folder, its DDEV project and its host name.')
parser.add_argument('-i', '--install',
                    action='store_true',
                    default=False,
                    help='Give the agent the test settings of the step pack: the node name webship-node, the host labels environment=test and role=webship-test, and three alerts on the system\'s uptime (webship_test_raised always a warning, webship_test_critical always critical, webship_test_clear always clear). Without it the node is named after the project and has the stock alerts only.')
parser.add_argument('-a', '--add-users',
                    action='store_true',
                    default=False,
                    help='The agent has no accounts (its dashboard is opened without signing in): nothing is added.')
parser.add_argument('-l', '--launch',
                    action='store_true',
                    default=False,
                    help='Open the dashboard in a browser when it is ready.')
ARGEOF
