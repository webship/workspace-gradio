#!/usr/bin/env bash

# Gradio for the Webship Workspace: make a Python demo app in containers (the framework at a pinned
# release, with the app's own Python), add the test app of the step pack (a tea shop desk with made-up
# data and plain Python functions, no model and no network call: a form of every common input, an
# examples block, a closed section with a table, a file upload and download, an echo chat, and a slow
# report with its progress and the queue), run it, run pip and python on it, and wire its step pack into
# the testing setup.
#
# Placed by `plugins.sh --install gradio` in core/scripts/plugins/gradio/functions/, where
# bootstrap sources it after the core's own functions. Everything runs in the project's container (DDEV
# by default), never on the host: the app brings its own language. uv (one binary, put in the project's
# .uv/) fetches a standalone Python into .python/ and installs the app's packages in .venv/, all in the
# project folder, so no image is built and nothing is added to the web image. The web container runs
# the app as a daemon on port 7860; the router sends the project's address to it.
#
# DDEV has no project type for a Python demo app, so the project is recognised by a file
# (.ddev/config.gradio.yaml, written by the builder), and four names are the ones the core's tools
# look for:
#   set_gradio_users          an empty list: the app has no accounts   (cmd-tools-add-users.sh <project> gradio)
#   add_gradio_users          says so, and adds nothing                (the same tool)
#   cancel_gradio_users       says so, and removes nothing             (cmd-tools-cancel-users.sh <project> gradio)
#   testing_configure_gradio  the step pack in the testing stack       (cmd-tools-testing.sh <project>)

# The step pack an app is tested with, the release line it is required at, and where the test app
# comes from: the pack's app/ folder, from npm, or from the tarball or folder GRADIO_STEPS_SOURCE
# names.
readonly GRADIO_STEPS_PACKAGE='@webship-js/gradio-steps';
readonly GRADIO_STEPS_VERSION='^2.0.0';

# The release of the framework an app is made with (the release the step pack was proven on), and the
# Python uv fetches for it.
readonly GRADIO_DEFAULT_RELEASE='6.34.0';
readonly GRADIO_DEFAULT_PYTHON='3.12';

# The port the app listens on in the web container.
readonly GRADIO_PORT='7860';

# The app has no accounts: nobody signs in. The list is empty, so the core's tools find the plugin's
# list and add or remove nothing.
function set_gradio_users() {
  users=();
}

# Is this folder an app of this plugin? The builder leaves .ddev/config.gradio.yaml in it.
function gradio_is_project() {
  [ -f "${1}/.ddev/config.gradio.yaml" ] ;
}

# Was the test app of the step pack added (--install)? It is the "Tea shop desk".
function gradio_is_installed() {
  [ -f "${1}/app.py" ] && grep -q 'Tea shop desk' "${1}/app.py" ;
}

# Go to the project a tool was asked about, or say why not.
function gradio_enter_project() {
  local project_path="${WORKSPACE_ROOT}/${doc_name}/${PROJECT_NAME}";
  if [ ! -d "${project_path}" ] ; then
    echo "No project ${PROJECT_NAME} in ${WORKSPACE_ROOT}/${doc_name}." ;
    return 1 ;
  fi
  if ! gradio_is_project "${project_path}" ; then
    echo "${doc_name}/${PROJECT_NAME} is not a Gradio project (it has no .ddev/config.gradio.yaml)." ;
    return 1 ;
  fi
  cd "${project_path}" || return 1 ;
}

# What the container tool is told about the app: the router sends the project's address to the app on
# port 7860, which the web container runs as a daemon with the project's own Python. The web container
# is capped at 1 GB (the app takes about 200 MB). Analytics are off, and uploads and the files the app
# makes go to /tmp/gradio in the container, outside the project.
function gradio_write_ddev_config() {
  local project_path="$1" release="$2" python="$3";
  mkdir -p "${project_path}/.ddev" || return 1 ;
  cat > "${project_path}/.ddev/config.gradio.yaml" <<YAMLEOF
# A Python demo app in this project. Written by the Gradio builder of the workspace; build again
# rather than editing by hand. The web container serves no files of its own: the router sends ports 80
# and 443 of the project's address to the app on port ${GRADIO_PORT}, which the web container runs as a
# daemon with the project's own Python (.venv/, made by uv from .uv/ with the Python in .python/).
web_extra_exposed_ports:
  - name: app
    container_port: ${GRADIO_PORT}
    http_port: 80
    https_port: 443
web_extra_daemons:
  - name: app
    command: "bash /var/www/html/.ddev/gradio-serve.sh"
    directory: /var/www/html
web_environment:
  - GRADIO_RELEASE=${release}
  - GRADIO_PYTHON=${python}
  - UV_PYTHON_INSTALL_DIR=/var/www/html/.python
  - UV_CACHE_DIR=/var/www/html/.uv/cache
  - GRADIO_ANALYTICS_ENABLED=False
  - GRADIO_TEMP_DIR=/tmp/gradio
YAMLEOF
  cat > "${project_path}/.ddev/docker-compose.gradio-memory.yaml" <<'YAMLEOF'
# A memory cap, so a build on a shared machine never takes more than its share.
# Written by the Gradio builder of the workspace.
services:
  web:
    mem_limit: 1g
YAMLEOF
  cat > "${project_path}/.ddev/gradio-serve.sh" <<SHEOF
#!/usr/bin/env bash
# Runs the app on port ${GRADIO_PORT} with the project's own Python. It waits for the install rather
# than fail. Written by the Gradio builder of the workspace.
cd /var/www/html && [ -x .venv/bin/python ] && [ -f app.py ] && .venv/bin/python -c 'import gradio' 2>/dev/null || { sleep 5; exit 1; }
exec env GRADIO_SERVER_NAME=0.0.0.0 GRADIO_SERVER_PORT=${GRADIO_PORT} .venv/bin/python app.py
SHEOF
  chmod +x "${project_path}/.ddev/gradio-serve.sh" ;
  # The project's Python and packages are rebuilt by the builder, never committed.
  cat > "${project_path}/.gitignore" <<'GITEOF'
.venv/
.python/
.uv/
__pycache__/
node_modules/
GITEOF
}

# A command in the web container, with stdin closed: an open stdin pipe keeps some tools waiting for
# input when a builder runs in the background.
function gradio_exec() {
  ddev exec "$*" < /dev/null ;
}

# The release of the framework in the project.
function gradio_release() {
  gradio_exec "cd /var/www/html && .venv/bin/python -c 'import gradio; print(gradio.__version__)'" 2>/dev/null | tr -d '\r' ;
}

# Start the app again.
function gradio_restart() {
  ddev exec "supervisorctl restart webextradaemons:app >/dev/null 2>&1; true" < /dev/null ;
}

# Wait until the app answers on its own port (its list of endpoints).
function gradio_wait() {
  local attempt ;
  for attempt in $(seq 1 120) ; do
    if ddev exec "curl -fsS -o /dev/null http://127.0.0.1:${GRADIO_PORT}/gradio_api/info" < /dev/null > /dev/null 2>&1 ; then
      return 0 ;
    fi
    sleep 2 ;
  done
  echo "The app did not answer; the last lines of the web container:" ;
  ddev logs -s web --tail 40 < /dev/null 2>&1 | tail -40 ;
  return 1 ;
}

# The test app of the step pack (its app/ folder) into .webship-test-app/ of the project: from the
# tarball or folder GRADIO_STEPS_SOURCE names, else from npm at the release line of this plugin
# (npm runs in the web container).
function gradio_fetch_test_app() {
  local project_path="$1" dir="$1/.webship-test-app" ;
  rm -rf "${dir}" && mkdir -p "${dir}" || return 1 ;
  if [ -n "${GRADIO_STEPS_SOURCE:-}" ] && [ -d "${GRADIO_STEPS_SOURCE}/app" ] ; then
    tar -C "${GRADIO_STEPS_SOURCE}/app" --exclude=./.venv --exclude=__pycache__ -cf - . | tar -xf - -C "${dir}" || return 1 ;
  elif [ -n "${GRADIO_STEPS_SOURCE:-}" ] && [ -f "${GRADIO_STEPS_SOURCE}" ] ; then
    tar -xzf "${GRADIO_STEPS_SOURCE}" -C "${dir}" --strip-components=2 package/app || return 1 ;
  else
    ddev exec "cd /tmp && rm -f webship-js-gradio-steps-*.tgz && npm pack --silent '${GRADIO_STEPS_PACKAGE}@${GRADIO_STEPS_VERSION}' > /dev/null && tar -xzf webship-js-gradio-steps-*.tgz -C /var/www/html/.webship-test-app --strip-components=2 package/app && rm -f webship-js-gradio-steps-*.tgz" < /dev/null || return 1 ;
  fi
  [ -f "${dir}/app.py" ] && grep -q 'Tea shop desk' "${dir}/app.py" || { echo "The test app of ${GRADIO_STEPS_PACKAGE} has no app.py." ; return 1 ; } ;
}

# A first app with none of the step pack's: a text box, a button and an output, to build on.
function gradio_write_starter() {
  local project_path="$1" ;
  cat > "${project_path}/app.py" <<'PYEOF'
"""The first app, written by the Gradio builder of the Webship Workspace.

Replace it with your app. It listens on GRADIO_SERVER_NAME and GRADIO_SERVER_PORT (set by the container).
"""

import gradio as gr


def greet(name):
    return f"Hello, {name}!"


with gr.Blocks(title="Home") as demo:
    gr.Markdown("# Home")
    name = gr.Textbox(label="Name")
    say = gr.Button("Say hello")
    greeting = gr.Textbox(label="Greeting", interactive=False)
    say.click(greet, inputs=name, outputs=greeting)

if __name__ == "__main__":
    demo.launch()
PYEOF
}

# Put the app in the project: the test app of the step pack (--install), or a first app of its own;
# the framework pinned to the release asked for.
function gradio_add_app() {
  local project_path="$1" release="$2" install="$3" ;
  gradio_fetch_test_app "${project_path}" || { echo "The test app could not be fetched from ${GRADIO_STEPS_PACKAGE}." ; return 1 ; } ;
  cp -a "${project_path}/.webship-test-app/." "${project_path}/" || return 1 ;
  rm -rf "${project_path}/.webship-test-app" ;
  if [ "${install}" != 'yes' ] ; then
    gradio_write_starter "${project_path}" || return 1 ;
  fi
  printf 'gradio==%s\n' "${release}" > "${project_path}/requirements.txt" ;
}

# The app's own Python and packages, in the project folder: uv in .uv/, Python in .python/, the
# packages of requirements.txt in .venv/.
function gradio_install() {
  local python="$1" ;
  echo "Installing the app's Python (${python}) and packages with uv, in the project folder." ;
  gradio_exec "cd /var/www/html && mkdir -p .uv && { [ -x .uv/uv ] || curl -LsSf https://astral.sh/uv/install.sh | env UV_INSTALL_DIR=/var/www/html/.uv UV_NO_MODIFY_PATH=1 sh > /dev/null; }" \
    || { echo "uv could not be fetched." ; return 1 ; } ;
  gradio_exec "cd /var/www/html && .uv/uv venv --quiet --allow-existing --python ${python} .venv && .uv/uv pip install --quiet --python .venv/bin/python -r requirements.txt" \
    || { echo "The app's packages could not be installed." ; return 1 ; } ;
}

# Build an app from nothing: the container, the app with the framework at a pinned release, with
# --install the test app of the step pack, its Python and packages, and the app running.
function gradio_build() {
  trim_project_name ;
  local release="${GRADIO_VERSION:-${GRADIO_DEFAULT_RELEASE}}" ;
  local python="${PYTHON_VERSION:-${GRADIO_DEFAULT_PYTHON}}" ;
  if ! [[ "${release}" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]] ; then
    echo "--gradio-version takes a release of the framework such as ${GRADIO_DEFAULT_RELEASE}, not \"${release}\"." ;
    exit 1 ;
  fi
  if ! [[ "${python}" =~ ^3\.[0-9]+$ ]] ; then
    echo "--python-version takes a Python such as ${GRADIO_DEFAULT_PYTHON}, not \"${python}\"." ;
    exit 1 ;
  fi
  if ! [[ "${PROJECT_NAME}" =~ ^[a-z0-9]([a-z0-9-]*[a-z0-9])?$ ]] ; then
    echo "The project name \"${PROJECT_NAME}\" must be small letters, digits and dashes: it is the host name of the app." ;
    exit 1 ;
  fi
  [ "${ADD_USERS}" == 'yes' ] && echo "--add-users: the app has no accounts; nothing is added." ;
  local project_path="${WORKSPACE_ROOT}/${doc_name}/${PROJECT_NAME}" ;

  cd ${WORKSPACE_ROOT}/${doc_name} || exit 1 ;

  drop_database ;
  rm -rf "${PROJECT_NAME}" ;
  mkdir -p "${PROJECT_NAME}" ;
  cd "${project_path}" || exit 1 ;

  # A generic web server with no database container: the app answers by itself. Node.js is the
  # workspace's rule for every project (npm fetches the test app, and the testing setup runs on it).
  ddev config --project-type=generic --webserver-type=generic --docroot="" --project-name=${PROJECT_NAME} \
    --omit-containers=db --nodejs-version=$(ddev_nodejs_version) < /dev/null || exit 1 ;
  gradio_write_ddev_config "${project_path}" "${release}" "${python}" || exit 1 ;
  ddev_up start -y || exit 1 ;

  gradio_add_app "${project_path}" "${release}" "${INSTALL}" || exit 1 ;
  gradio_install "${python}" || exit 1 ;
  gradio_restart ;
  gradio_wait || exit 1 ;

  if [ "${INSTALL}" == 'yes' ] ; then
    echo "${doc_name} ${PROJECT_NAME} has been built and runs: Gradio $(gradio_release), the test app of ${GRADIO_STEPS_PACKAGE}." ;
  else
    echo "${doc_name} ${PROJECT_NAME} has been built and runs: Gradio $(gradio_release), with a first app (make yours in app.py)." ;
  fi
  echo "Go to https://${PROJECT_NAME}.ddev.site" ;

  if [ "${LAUNCH}" == 'yes' ] ; then
    ddev launch ;
  fi

  cd ${WORKSPACE_ROOT}/${doc_name};
}

# The app has no accounts: say so, and add nothing.
function add_gradio_users() {
  echo "The Gradio app has no accounts: nobody signs in, so there is nothing to add." ;
  return 0 ;
}

# The app has no accounts: say so, and remove nothing.
function cancel_gradio_users() {
  echo "The Gradio app has no accounts: nobody signs in, so there is nothing to remove." ;
  return 0 ;
}

# The app's own files (names and checksums, the Python and packages aside) and the endpoints it serves: to
# compare test runs.
function gradio_files() {
  gradio_exec "cd /var/www/html && find . -path ./.venv -prune -o -path ./.python -prune -o -path ./.uv -prune -o -path ./.ddev -prune -o -path ./node_modules -prune -o -path ./tests -prune -o -name __pycache__ -prune -o -type f -name '*.py' -print -o -type f -name '*.toml' -print -o -type f -name '*.txt' -print | sort | xargs sha1sum; curl -fsS http://127.0.0.1:${GRADIO_PORT}/gradio_api/info; echo" ;
}

# What cmd-tools-gradio-cli.sh does: the first of --pip, --python, --restart, --logs, --files that was
# asked for; with none of them, what the app is.
function gradio_cli_tool() {
  trim_project_name ;
  gradio_enter_project || exit 1 ;

  if ! ddev describe -j 2>/dev/null | grep -q '"status":"running"' ; then
    ddev start -y < /dev/null || exit 1 ;
  fi

  if [ ! "${PIP}" == '_none_' ] ; then
    # Unquoted on purpose: --pip "list" is a command and its arguments.
    gradio_exec "cd /var/www/html && .uv/uv pip ${PIP} --python .venv/bin/python" ;
    exit $? ;
  fi
  if [ ! "${PYTHON}" == '_none_' ] ; then
    gradio_exec "cd /var/www/html && .venv/bin/python ${PYTHON}" ;
    exit $? ;
  fi

  if [ "${RESTART}" == 'yes' ] ; then
    gradio_restart ;
    gradio_wait || exit 1 ;
    echo "Gradio $(gradio_release): runs again at https://${PROJECT_NAME}.ddev.site" ;
  elif [ "${LOGS}" == 'yes' ] ; then
    ddev logs -s web --tail 100 < /dev/null ;
  elif [ "${FILES}" == 'yes' ] ; then
    gradio_files || exit 1 ;
  else
    echo "${doc_name}/${PROJECT_NAME}: Gradio $(gradio_release) at https://${PROJECT_NAME}.ddev.site" ;
    echo "" ;
    if gradio_is_installed . ; then echo "App: the test app of ${GRADIO_STEPS_PACKAGE}" ; else echo "App: a first app (make yours in app.py)" ; fi
    echo "Python: $(gradio_exec 'cd /var/www/html && .venv/bin/python --version' 2>/dev/null | tr -d '\r')" ;
    echo "Answering: $(ddev exec "curl -fsS -o /dev/null http://127.0.0.1:${GRADIO_PORT}/gradio_api/info" < /dev/null > /dev/null 2>&1 && echo 'yes' || echo 'no: start it again with --restart')" ;
  fi
  cd ${WORKSPACE_ROOT}/${doc_name};
}

# The step pack in the testing stack of a Gradio project. The core's testing_configure calls this
# in the project folder once webship-js is scaffolded and before the dependencies are installed; for a
# project that is not one of this plugin it changes nothing.
#
# It adds the pack to package.json, lists its step definitions in cucumber.js after webship-js's own,
# gives cucumber.js the tags that keep the pack's assertions that must fail out of a normal run, an
# empty users registry (the app has no accounts), the two waits of the pack's steps, and the address of
# the app, and writes a first feature when the project has none of its
# own. Every part is skipped when it is already there, so a second run adds what the first missed and
# never resets a suite.
function testing_configure_gradio() {
  local project_path="$1";
  gradio_is_project "${project_path}" || return 0 ;
  if [ ! -f "${project_path}/cucumber.js" ] || [ ! -f "${project_path}/package.json" ] ; then
    echo "  Gradio: cucumber.js is not here yet — run the testing setup again once webship-js is scaffolded." ;
    return 1 ;
  fi

  echo "Adding the Gradio step pack (${GRADIO_STEPS_PACKAGE} ${GRADIO_STEPS_VERSION}).";
  local site_name ;
  site_name="$(sed -n 's/^name:[[:space:]]*"\{0,1\}\([A-Za-z0-9._-]*\)"\{0,1\}[[:space:]]*$/\1/p' "${project_path}/.ddev/config.yaml" | head -n 1)" ;

  python3 - "${project_path}" "${GRADIO_STEPS_PACKAGE}" "${GRADIO_STEPS_VERSION}" "https://${site_name:-${PROJECT_NAME}}.ddev.site" <<'PYEOF' || return 1
import json, os, re, sys

project, pack, version, address = sys.argv[1:5]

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
    print('  %s: the step definitions of %s' % (os.path.basename(cucumber_file), pack))

if not re.search(r"^[ \t]*tags:", src, re.M):
    default = re.search(r"^([ \t]*)default:[ \t]*\{[ \t]*$", src, re.M)
    if default:
        pad = default.group(1) + '  '
        block = [
            pad + "// The pack's assertions that must fail are no part of a normal run.",
            pad + "tags: process.env.CUCUMBER_TAGS || 'not @wip and not @must-fail',",
        ]
        src = src[:default.end()] + '\n' + '\n'.join(block) + src[default.end():]
        print('  %s: the tags that keep the assertions that must fail out of a normal run' % os.path.basename(cucumber_file))

world = re.search(r"^([ \t]*)worldParameters:[ \t]*\{[ \t]*$", src, re.M)
if not world:
    sys.exit("  cucumber.js has no worldParameters block to add the users registry to.")
if not re.search(r"^[ \t]*users:[ \t]*\{", src, re.M):
    pad = world.group(1) + '  '
    src = src[:world.end()] + '\n' + pad + '// The app has no accounts: nobody signs in.\n' + pad + 'users: {},' + src[world.end():]
    print('  %s: an empty users registry (the app has no accounts)' % os.path.basename(cucumber_file))

# The two waits of the pack's steps (seconds): one lookup, and an event of the app to finish.
if not re.search(r"^[ \t]*gradio:[ \t]*\{", src, re.M):
    world = re.search(r"^([ \t]*)worldParameters:[ \t]*\{[ \t]*$", src, re.M)
    pad = world.group(1) + '  '
    src = src[:world.end()] + '\n' + pad + "// The pack's waits, in seconds: one lookup, and an event of the app to finish (WEBSHIP_GRADIO_WAIT and WEBSHIP_GRADIO_JOB_WAIT win).\n" + pad + 'gradio: { wait: 10, jobWait: 30 },' + src[world.end():]
    print('  %s: the waits of the step pack (gradio.wait, gradio.jobWait)' % os.path.basename(cucumber_file))

# The address the suite opens when LAUNCH_URL is not set: the placeholder of the scaffold becomes the app's.
placeholder = "process.env.LAUNCH_URL || 'http://localhost:8080'"
if placeholder in src:
    src = src.replace(placeholder, "process.env.LAUNCH_URL || '%s'" % address)
    print('  %s: the address of the app (%s)' % (os.path.basename(cucumber_file), address))

if src != before:
    open(cucumber_file, 'w').write(src)
PYEOF

  # A first feature, when the project has none for the app yet.
  local feature="${WORKSPACE_SCRIPTS}/plugins/gradio/site.feature" ;
  if [ -f "${feature}" ] && [ ! -f "${project_path}/tests/features/site.feature" ] ; then
    mkdir -p "${project_path}/tests/features" && cp "${feature}" "${project_path}/tests/features/site.feature" \
      && echo "  tests/features/site.feature: a first feature for the order form, the chat and the report" ;
  fi
  if ! gradio_is_installed "${project_path}" ; then
    echo "  the app was built without --install: it has none of the step pack's test app, and site.feature needs it" ;
  fi
}
