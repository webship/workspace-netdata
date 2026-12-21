#!/usr/bin/env bash

# Netdata for the Webship Workspace: make a monitoring agent (from its official image) in a project of its own, with
# its console page, the local dashboard it ships and its API at the project's address; with --install the test
# settings of the step pack (the node name, host labels and three test alerts); read its API, its raised alerts, its
# log and what it holds; and wire its step pack into the testing setup.
#
# Placed by `plugins.sh --install netdata` in core/scripts/plugins/netdata/functions/, where bootstrap sources it after
# the core's own functions. Everything runs in the project's containers (DDEV by default), never on the host:
#   web      nginx, sending the project's address to the agent;
#   netdata  the agent, from the official image, its database in volumes of the project.
# The agent monitors its own container only: none of the host's /proc, /sys, /etc/os-release or Docker socket is
# mounted. It is never claimed (no claim token is given), so it never connects to a cloud service; its anonymous
# statistics are off (DO_NOT_TRACK); it is its own registry. Each container is capped at 1 GB.
#
# DDEV has no project type for it, so a project is recognised by a file (.ddev/config.netdata.yaml, written by the
# builder), and four names are the ones the core's tools look for:
#   set_netdata_users          the default accounts: none, the agent has no accounts
#   add_netdata_users          nothing to add
#   cancel_netdata_users       nothing to remove
#   testing_configure_netdata  the step pack in the testing stack (cmd-tools-testing.sh <project>)

# The step pack the agent is tested with and the release line it is required at.
readonly NETDATA_STEPS_PACKAGE='@webship-js/netdata-steps';
readonly NETDATA_STEPS_VERSION='^2.0.0';

# The release of the agent's image.
readonly NETDATA_VERSION="${NETDATA_VERSION:-2.13.1}";

# The node name of the step pack's test settings (--install); without them the node is named after the project.
readonly NETDATA_TEST_NODE='webship-node';

# The agent has no accounts: its dashboard is opened without signing in ("Skip and use the dashboard anonymously").
function set_netdata_users() {
  users=();
}

function add_netdata_users() {
  echo "The agent has no accounts (its dashboard is opened without signing in), so there are none to add." ;
}

function cancel_netdata_users() {
  echo "The agent has no accounts (its dashboard is opened without signing in), so there are none to remove." ;
}

# Is this folder a Netdata project? The builder leaves .ddev/config.netdata.yaml in it.
function netdata_is_project() {
  [ -f "${1}/.ddev/config.netdata.yaml" ] ;
}

# Go to the project a tool was asked about, or say why not.
function netdata_enter_project() {
  local project_path="${WORKSPACE_ROOT}/${doc_name}/${PROJECT_NAME}";
  if [ ! -d "${project_path}" ] ; then
    echo "No project ${PROJECT_NAME} in ${WORKSPACE_ROOT}/${doc_name}." ;
    return 1 ;
  fi
  if ! netdata_is_project "${project_path}" ; then
    echo "${doc_name}/${PROJECT_NAME} is not a Netdata project (it has no .ddev/config.netdata.yaml)." ;
    return 1 ;
  fi
  cd "${project_path}" || return 1 ;
}

# The node name of a project: the hostname of its agent's settings.
function netdata_node_name() {
  sed -n 's/^[[:space:]]*hostname[[:space:]]*=[[:space:]]*\([A-Za-z0-9._-]*\).*/\1/p' "${1}/.ddev/netdata/netdata.conf" 2>/dev/null | head -n 1 ;
}

# The files the container tool is told about the project: the agent as a service, nginx in front of it, the agent's
# settings and alerts, the memory caps, and the plugin's claim on the project. $2 is "yes" for the step pack's test
# settings.
function netdata_write_ddev_config() {
  local project_path="$1" install="$2" node labels ;
  if [ "${install}" == 'yes' ] ; then node="${NETDATA_TEST_NODE}" ; else node="${PROJECT_NAME}" ; fi
  mkdir -p "${project_path}/.ddev/nginx_full" "${project_path}/.ddev/netdata/health.d" "${project_path}/public" || return 1 ;
  cat > "${project_path}/.ddev/config.netdata.yaml" <<YAMLEOF
# Netdata in this project. Written by the Netdata builder of the workspace; build again rather than editing by hand.
# The web container serves no files of its own: its nginx sends the project's address to the agent (the "netdata"
# service, .ddev/docker-compose.netdata.yaml). NETDATA_URL is where the agent answers inside the project.
web_environment:
  - NETDATA_URL=http://netdata:19999
YAMLEOF
  cat > "${project_path}/.ddev/docker-compose.netdata.yaml" <<YAMLEOF
# Written by the Netdata builder of the workspace.
#   netdata  the agent, from its official image, with its console page, local dashboard and API on port 19999 (the
#            project's network only; nginx sends the project's address to it). It monitors its own container: none of
#            the host's /proc, /sys or Docker socket is mounted. It is never claimed; DO_NOT_TRACK turns its anonymous
#            statistics off. Its settings and alerts are read-only files of the project, its database volumes.
services:
  web:
    mem_limit: 1g
  netdata:
    image: netdata/netdata:v${NETDATA_VERSION}
    container_name: ddev-\${DDEV_SITENAME}-netdata
    hostname: ${node}
    restart: "no"
    environment:
      DO_NOT_TRACK: "1"
    expose:
      - "19999"
    mem_limit: 1g
    labels:
      com.ddev.site-name: \${DDEV_SITENAME}
      com.ddev.approot: \${DDEV_APPROOT}
    volumes:
      - ./netdata/netdata.conf:/etc/netdata/netdata.conf:ro
      - ./netdata/health.d/webship.conf:/etc/netdata/health.d/webship.conf:ro
      - agent-lib:/var/lib/netdata
      - agent-cache:/var/cache/netdata
volumes:
  agent-lib:
  agent-cache:
YAMLEOF
  labels='' ;
  if [ "${install}" == 'yes' ] ; then
    labels=$'\n[host labels]\n    environment = test\n    role = webship-test' ;
  fi
  cat > "${project_path}/.ddev/netdata/netdata.conf" <<CONFEOF
# The settings of the agent, written by the Netdata builder of the workspace.
[global]
    hostname = ${node}

[registry]
    # The agent is its own registry: a browser that opens the dashboard announces the agent to it, never to the
    # public registry.
    enabled = yes
    registry to announce = https://${PROJECT_NAME}.ddev.site
${labels}
CONFEOF
  if [ "${install}" == 'yes' ] ; then
    cat > "${project_path}/.ddev/netdata/health.d/webship.conf" <<'CONFEOF'
# The three alerts of the step pack's test settings, written by the Netdata builder of the workspace. They watch the
# system's uptime, which only grows, so their state never changes: one is always raised as a warning, one always
# raised as critical, and one is always clear. A suite reads them; it never changes them.

 alarm: webship_test_raised
    on: system.uptime
 class: Utilization
  type: System
component: Uptime
  calc: $uptime
 units: seconds
 every: 10s
  warn: $this > 0
  info: A test alert of the test site, always raised as a warning
    to: silent

 alarm: webship_test_critical
    on: system.uptime
 class: Utilization
  type: System
component: Uptime
  calc: $uptime
 units: seconds
 every: 10s
  crit: $this > 0
  info: A test alert of the test site, always raised as critical
    to: silent

 alarm: webship_test_clear
    on: system.uptime
 class: Utilization
  type: System
component: Uptime
  calc: $uptime
 units: seconds
 every: 10s
  warn: $this < 0
  info: A test alert of the test site, always clear
    to: silent
CONFEOF
  else
    printf '%s\n' '# The alerts of this project (the stock ones of the agent apply). Build with --install for the step pack'"'"'s test alerts.' > "${project_path}/.ddev/netdata/health.d/webship.conf" ;
  fi
  cat > "${project_path}/.ddev/nginx_full/nginx-site.conf" <<'NGINXEOF'
# Written by the Netdata builder of the workspace. Every request goes to the agent (the "netdata" service, its plain
# HTTP port 19999): its console page, its dashboard and its API. DDEV's router ends HTTPS and forwards plain HTTP
# here, so the agent is told the scheme the router forwarded.
map $http_x_forwarded_proto $forwarded_scheme {
    default $http_x_forwarded_proto;
    ''      $scheme;
}
map $http_upgrade $connection_upgrade {
    default upgrade;
    ''      close;
}
server {
    listen 80 default_server;
    listen 443 ssl default_server;
    ssl_certificate /etc/ssl/certs/master.crt;
    ssl_certificate_key /etc/ssl/certs/master.key;
    include /etc/nginx/monitoring.conf;
    error_log /dev/stdout info;
    access_log /var/log/nginx/access.log;
    location / {
        resolver 127.0.0.11 valid=10s ipv6=off;
        set $agent http://netdata:19999;
        proxy_pass $agent;
        proxy_set_header Host $host;
        proxy_set_header X-Forwarded-Proto $forwarded_scheme;
        proxy_set_header X-Forwarded-Host $host;
        proxy_set_header X-Forwarded-For $remote_addr;
        proxy_set_header Upgrade $http_upgrade;
        proxy_set_header Connection $connection_upgrade;
        proxy_http_version 1.1;
        proxy_buffering off;
        proxy_read_timeout 300;
    }
}
NGINXEOF
  printf '%s\n' '<!doctype html><title>Monitoring agent</title><p>Every request of this project goes to the monitoring agent.</p>' > "${project_path}/public/index.html" ;
}

# A command in the web container, with stdin closed: an open stdin pipe keeps some tools waiting for input when a
# builder runs in the background.
function netdata_web() { ddev exec "$*" < /dev/null ; }

# A path of the agent's API (under /api), read from the web container (the agent is not published on the host).
function netdata_api() {
  netdata_web "curl -fsS --max-time 30 'http://netdata:19999/api${1}'" ;
}

function netdata_json() { python3 -c "import json,sys; d=json.load(sys.stdin); $1" ; }

# Wait until the agent answers in the project.
function netdata_wait() {
  local i ;
  for i in $(seq 1 90) ; do
    if netdata_web 'curl -fsS -o /dev/null --max-time 5 http://netdata:19999/api/v1/info' > /dev/null 2>&1 ; then
      return 0 ;
    fi
    sleep 2 ;
  done
  echo "The agent did not answer; the last lines of its log:" ;
  ddev logs -s netdata --tail 20 < /dev/null 2>&1 | tail -20 ;
  return 1 ;
}

# Wait until the agent has given the three test alerts their state (they are evaluated every 10 seconds).
function netdata_wait_alerts() {
  local i ;
  for i in $(seq 1 60) ; do
    if netdata_api '/v1/alarms?all' 2>/dev/null | netdata_json 'import sys; a=d["alarms"]; sys.exit(0 if a.get("system.uptime.webship_test_raised",{}).get("status")=="WARNING" and a.get("system.uptime.webship_test_critical",{}).get("status")=="CRITICAL" and a.get("system.uptime.webship_test_clear",{}).get("status")=="CLEAR" else 1)' 2>/dev/null ; then
      return 0 ;
    fi
    sleep 2 ;
  done
  echo "The agent did not give the test alerts their state (webship_test_raised, webship_test_critical, webship_test_clear)." ;
  return 1 ;
}

# The release of the agent, from its own API.
function netdata_release() {
  netdata_api /v1/info 2>/dev/null | netdata_json 'print(d.get("version","unknown"))' 2>/dev/null || echo 'not answering' ;
}

# Were the step pack's test settings given (--install)? The agent then has the alert webship_test_raised.
function netdata_is_installed() {
  grep -q 'webship_test_raised' "${1:-.}/.ddev/netdata/health.d/webship.conf" 2>/dev/null ;
}

# Build a Netdata project from nothing: the containers, and with --install the step pack's test settings.
function netdata_build() {
  trim_project_name ;
  if ! [[ "${PROJECT_NAME}" =~ ^[a-z0-9]([a-z0-9-]*[a-z0-9])?$ ]] ; then
    echo "The project name \"${PROJECT_NAME}\" must be small letters, digits and dashes: it is the host name of the agent." ;
    exit 1 ;
  fi
  local project_path="${WORKSPACE_ROOT}/${doc_name}/${PROJECT_NAME}" ;

  cd ${WORKSPACE_ROOT}/${doc_name} || exit 1 ;

  drop_database ;
  rm -rf "${PROJECT_NAME}" ;
  mkdir -p "${PROJECT_NAME}" ;
  cd "${project_path}" || exit 1 ;

  # nginx in the web container (in front of the agent), no database container.
  ddev config --project-type=php --docroot=public --webserver-type=nginx-fpm --project-name=${PROJECT_NAME} \
    --omit-containers=db --nodejs-version=$(ddev_nodejs_version) < /dev/null || exit 1 ;
  netdata_write_ddev_config "${project_path}" "${INSTALL}" || exit 1 ;
  ddev_up start -y || exit 1 ;
  netdata_wait || exit 1 ;

  if [ "${INSTALL}" == 'yes' ] ; then
    netdata_wait_alerts || exit 1 ;
    echo "  the test settings of ${NETDATA_STEPS_PACKAGE}: node ${NETDATA_TEST_NODE}, host labels environment=test and role=webship-test, alerts webship_test_raised (warning), webship_test_critical (critical), webship_test_clear (clear)" ;
  fi
  if [ "${ADD_USERS}" == 'yes' ] ; then
    add_netdata_users ;
  fi
  echo "${doc_name} ${PROJECT_NAME} has been built: Netdata $(netdata_release), node $(netdata_node_name "${project_path}"), not claimed." ;
  echo "Go to https://${PROJECT_NAME}.ddev.site (no sign-in: \"Skip and use the dashboard anonymously\"; the dashboard the agent ships is at /v3/)" ;

  if [ "${LAUNCH}" == 'yes' ] ; then
    ddev launch ;
  fi

  cd ${WORKSPACE_ROOT}/${doc_name};
}

# What the agent holds that a test run could change, one line each, to compare test runs.
function netdata_counts() {
  netdata_api /v1/info | netdata_json '
print("node: %s" % d["mirrored_hosts"][0])
print("claimed: %s" % d.get("agent-claimed"))
labels = d.get("host_labels", {})
print("labels: environment=%s role=%s" % (labels.get("environment"), labels.get("role")))' || return 1 ;
  netdata_api '/v1/alarms?all' | netdata_json '
a = d["alarms"]
print("test alerts: " + (" ".join(sorted("%s=%s" % (v["name"], v["status"]) for v in a.values() if v["name"].startswith("webship_"))) or "none"))' ;
}

# The alerts raised now: one line each, its state and name.
function netdata_raised_alerts() {
  netdata_api '/v1/alarms' | netdata_json '
a = sorted(d["alarms"].values(), key=lambda v: (v["status"], v["name"]))
print("\n".join("%-8s %s (%s)" % (v["status"], v["name"], v["chart"]) for v in a) or "No alert is raised.")' ;
}

# What cmd-tools-netdata-cli.sh does: the first of --api, --alerts, --restart, --logs, --counts that was asked for;
# with none of them, what the agent is.
function netdata_cli_tool() {
  trim_project_name ;
  netdata_enter_project || exit 1 ;

  if ! ddev describe -j 2>/dev/null | grep -q '"status":"running"' ; then
    ddev start -y < /dev/null || exit 1 ;
  fi

  if [ ! "${API}" == '_none_' ] ; then
    if ! [[ "${API}" =~ ^/[A-Za-z0-9/_.?=\&%-]*$ ]] ; then
      echo "--api takes a path of the agent's API, such as /v1/info." ;
      exit 1 ;
    fi
    netdata_api "${API}" ;
    exit $? ;
  fi

  if [ "${ALERTS}" == 'yes' ] ; then
    netdata_raised_alerts || exit 1 ;
  elif [ "${RESTART}" == 'yes' ] ; then
    ddev restart < /dev/null || exit 1 ;
    netdata_wait || exit 1 ;
    echo "Netdata $(netdata_release): served again at https://${PROJECT_NAME}.ddev.site" ;
  elif [ "${LOGS}" == 'yes' ] ; then
    ddev logs -s netdata --tail 100 < /dev/null ;
  elif [ "${COUNTS}" == 'yes' ] ; then
    netdata_counts || exit 1 ;
  else
    echo "${doc_name}/${PROJECT_NAME}: Netdata $(netdata_release) at https://${PROJECT_NAME}.ddev.site (the dashboard it ships: /v3/)" ;
    echo "Node: $(netdata_node_name .)" ;
    if netdata_is_installed . ; then echo "Test settings: ${NETDATA_STEPS_PACKAGE}" ; else echo "Test settings: none (build again with --install)" ; fi
    echo "Holds:" ;
    netdata_counts ;
  fi
  cd ${WORKSPACE_ROOT}/${doc_name};
}

# The step pack in the testing stack of a Netdata project. The core's testing_configure calls this in the project
# folder once webship-js is scaffolded and before the dependencies are installed; for a project that is not Netdata it
# changes nothing.
#
# It adds the pack to package.json, lists its step definitions in cucumber.js after webship-js's own, gives
# cucumber.js the tags that keep the pack's assertions that must fail out of a normal run, the pack's settings (the
# node the steps read) and the address of the agent, and writes a first feature when the project has none of its own.
# Every part is skipped when it is already there, so a second run adds what the first missed and never resets a
# suite. The suite lives in tests/ of the project.
function testing_configure_netdata() {
  local project_path="$1";
  netdata_is_project "${project_path}" || return 0 ;
  if [ ! -f "${project_path}/cucumber.js" ] || [ ! -f "${project_path}/package.json" ] ; then
    echo "  Netdata: cucumber.js is not here yet — run the testing setup again once webship-js is scaffolded." ;
    return 1 ;
  fi

  echo "Adding the Netdata step pack (${NETDATA_STEPS_PACKAGE} ${NETDATA_STEPS_VERSION}).";
  local site_name node ;
  site_name="$(sed -n 's/^name:[[:space:]]*"\{0,1\}\([A-Za-z0-9._-]*\)"\{0,1\}[[:space:]]*$/\1/p' "${project_path}/.ddev/config.yaml" | head -n 1)" ;
  node="$(netdata_node_name "${project_path}")" ;

  python3 - "${project_path}" "${NETDATA_STEPS_PACKAGE}" "${NETDATA_STEPS_VERSION}" "${node:-${NETDATA_TEST_NODE}}" "https://${site_name:-${PROJECT_NAME}}.ddev.site" <<'PYEOF' || return 1
import json, re, sys

project, pack, version, node, address = sys.argv[1:6]

# package.json: the pack as a dev dependency, at the release line this plugin was proven on.
pkg_file = project + '/package.json'
pkg = json.load(open(pkg_file))
if pack not in pkg.get('dependencies', {}) and pack not in pkg.get('devDependencies', {}):
    pkg.setdefault('devDependencies', {})[pack] = version
    open(pkg_file, 'w').write(json.dumps(pkg, indent=2) + '\n')
    print('  package.json: %s %s' % (pack, version))

cucumber_file = project + '/cucumber.js'
src = open(cucumber_file).read()
before = src

if ('node_modules/%s/' % pack) not in src:
    line = "'node_modules/%s/tests/step-definitions/**/*.js'," % pack
    core = re.search(r"^([ \t]*)'node_modules/webship-js/tests/step-definitions/[^']*',.*$", src, re.M)
    opening = re.search(r"^([ \t]*)require:[ \t]*\[[ \t]*$", src, re.M)
    if core:
        src = src[:core.end()] + '\n' + core.group(1) + line + src[core.end():]
    elif opening:
        src = src[:opening.end()] + '\n' + opening.group(1) + '  ' + line + src[opening.end():]
    else:
        sys.exit("  cucumber.js has no require list this can add to. Add this line to it:\n    " + line)
    print('  cucumber.js: the step definitions of %s' % pack)

if not re.search(r"^[ \t]*tags:", src, re.M):
    default = re.search(r"^([ \t]*)default:[ \t]*\{[ \t]*$", src, re.M)
    if default:
        pad = default.group(1) + '  '
        block = [
            pad + "// The pack's assertions that must fail are no part of a normal run.",
            pad + "tags: process.env.CUCUMBER_TAGS || 'not @wip and not @must-fail',",
        ]
        src = src[:default.end()] + '\n' + '\n'.join(block) + src[default.end():]
        print('  cucumber.js: the tags that keep the assertions that must fail out of a normal run')

world = re.search(r"^([ \t]*)worldParameters:[ \t]*\{[ \t]*$", src, re.M)
if not world:
    sys.exit("  cucumber.js has no worldParameters block to add the pack's settings to.")
pad = world.group(1) + '  '
if not re.search(r"^[ \t]*monitoring:[ \t]*\{", src, re.M):
    block = [
        pad + "// The settings of the monitoring steps: the node the steps read, the path of the dashboard the agent ships,",
        pad + "// and whether the browser stays on the agent's address (offline: nothing of a run leaves the machine).",
        pad + "monitoring: { node: process.env.MONITORING_NODE || '%s', dashboard: '/v3/', offline: true, allowHosts: [] }," % node,
    ]
    src = src[:world.end()] + '\n' + '\n'.join(block) + src[world.end():]
    print('  cucumber.js: the settings of the monitoring steps (node %s)' % node)

# The address the suite opens when LAUNCH_URL is not set: the placeholder of the scaffold becomes the site's.
placeholder = "process.env.LAUNCH_URL || 'http://localhost:8080'"
if placeholder in src:
    src = src.replace(placeholder, "process.env.LAUNCH_URL || '%s'" % address)
    print('  cucumber.js: the address of the agent (%s)' % address)

if src != before:
    open(cucumber_file, 'w').write(src)
PYEOF

  # A first feature, when the project has none for the agent yet. It reads the step pack's test settings.
  local feature="${WORKSPACE_SCRIPTS}/plugins/netdata/site.feature" ;
  if [ -f "${feature}" ] && [ ! -f "${project_path}/tests/features/site.feature" ] ; then
    mkdir -p "${project_path}/tests/features" && cp "${feature}" "${project_path}/tests/features/site.feature" \
      && echo "  tests/features/site.feature: a first feature for the console page, the dashboard, a chart and the test alerts" ;
  fi
  if ! netdata_is_installed "${project_path}" ; then
    echo "  the first feature reads the step pack's test settings: build the project with --install, or change the feature" ;
  fi
}
