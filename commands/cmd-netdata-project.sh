#!/usr/bin/env bash

# workspace-name: Netdata (the local dashboard of a monitoring agent)

# Installed by the Netdata plugin (plugins.sh --install netdata); __WORKSPACE__ is the workspace it was
# installed into.
#
# Build a monitoring agent in a container: Netdata from its official image at https://<name>.ddev.site (its console
# page, the local dashboard it ships and its API), monitoring its own container only (none of the host's /proc, /sys
# or Docker socket is mounted), never claimed, each container capped at 1 GB. With --install the test settings of the
# step pack (the node name, host labels and three test alerts). The agent has no accounts.

# Bootstrap.
# Find the workspace tooling from this script, so a fresh clone needs no setup.
WORKSPACE_SCRIPTS="${WORKSPACE_SCRIPTS:-$(cd "$(dirname "${BASH_SOURCE[0]}")/../core/scripts" && pwd)}";
source ${WORKSPACE_SCRIPTS}/bootstrap.sh || exit 1 ;

# Load workspace settings.
eval $(parse_yaml ${WORKSPACE_CONFIG}/workspace.__WORKSPACE__.settings.yml);

# Distribution.
distribution_name="netdata";
distribution_title="Netdata";
distribution_webroot="public";

ARGPARSE_DESCRIPTION="Build a ${distribution_title} monitoring agent in __WORKSPACE__"
# The args file comes with the plugin: core/scripts/plugins/netdata/ is where plugins.sh --install puts it.
source ${WORKSPACE_SCRIPTS}/plugins/netdata/args/arg-netdata.sh || exit 1 ;

shift $#;

netdata_build ;
