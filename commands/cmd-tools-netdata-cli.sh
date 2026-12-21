#!/usr/bin/env bash

# Installed by the Netdata plugin (plugins.sh --install netdata); __WORKSPACE__ is the workspace it was
# installed into.
#
# The tools of a Netdata agent of this workspace, in its containers: what the agent is, a path of its API, its raised
# alerts, a restart, its log, and what it holds that a test run could change.

# Bootstrap.
WORKSPACE_SCRIPTS="${WORKSPACE_SCRIPTS:-$(cd "$(dirname "${BASH_SOURCE[0]}")/../core/scripts" && pwd)}";
source ${WORKSPACE_SCRIPTS}/bootstrap.sh || exit 1 ;

# Load workspace settings.
eval $(parse_yaml ${WORKSPACE_CONFIG}/workspace.__WORKSPACE__.settings.yml);

distribution_name="netdata";

ARGPARSE_DESCRIPTION="The tools of a Netdata agent of __WORKSPACE__: status, its API, its raised alerts, a restart, the log, the counts"
source ${WORKSPACE_SCRIPTS}/plugins/netdata/args/arg-netdata-cli.sh || exit 1 ;

shift $#;

netdata_cli_tool ;
