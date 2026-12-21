#!/usr/bin/env bash

# workspace-name: Gradio (a Python demo app, with the test app)

# Installed by the Gradio plugin (plugins.sh --install gradio); __WORKSPACE__ is the workspace it was installed into.
#
# Build a Python demo app in containers: the framework at a pinned release, with its own Python in the web container
# (uv, in the project folder, fetches a standalone Python and installs the app's packages in .venv), in a generic
# project at https://<name>.ddev.site, the app run as a daemon of the web container. With --install the test app of
# the step pack (a tea shop desk of plain Python functions, no model and no network call: every common input,
# examples, a table, a file upload and download, an echo chat, a slow report with its progress and the queue); without
# it a first app to build on. The app has no accounts.

# Bootstrap.
# Find the workspace tooling from this script, so a fresh clone needs no setup.
WORKSPACE_SCRIPTS="${WORKSPACE_SCRIPTS:-$(cd "$(dirname "${BASH_SOURCE[0]}")/../core/scripts" && pwd)}";
source ${WORKSPACE_SCRIPTS}/bootstrap.sh || exit 1 ;

# Load workspace settings.
eval $(parse_yaml ${WORKSPACE_CONFIG}/workspace.__WORKSPACE__.settings.yml);

# Distribution.
distribution_name="gradio";
distribution_title="Gradio";
distribution_webroot="";

ARGPARSE_DESCRIPTION="Build a ${distribution_title} project in __WORKSPACE__"
# The args file comes with the plugin: core/scripts/plugins/gradio/ is where plugins.sh --install puts it.
source ${WORKSPACE_SCRIPTS}/plugins/gradio/args/arg-gradio.sh || exit 1 ;

shift $#;

gradio_build ;
