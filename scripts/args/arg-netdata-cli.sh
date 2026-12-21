#!/usr/bin/env bash

argparse "$@" <<ARGEOF || exit 1
parser.add_argument('PROJECT_NAME',
                    help='The Netdata project in this workspace.')
parser.add_argument('--api',
                    default="_none_",
                    help='Read a path of the agent\'s API (under /api) and print the answer. Example: --api /v1/info')
parser.add_argument('--alerts',
                    action='store_true',
                    default=False,
                    help='List the alerts that are raised now (warning or critical).')
parser.add_argument('-r', '--restart',
                    action='store_true',
                    default=False,
                    help='Restart the project\'s containers (the agent and nginx).')
parser.add_argument('--logs',
                    action='store_true',
                    default=False,
                    help='Show the end of the agent\'s log.')
parser.add_argument('--counts',
                    action='store_true',
                    default=False,
                    help='Say what the agent holds that a test run could change (its node, its claim, its host labels, the test alerts), to compare test runs.')
ARGEOF
