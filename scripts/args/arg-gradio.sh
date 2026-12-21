#!/usr/bin/env bash

argparse "$@" <<ARGEOF || exit 1
parser.add_argument('PROJECT_NAME',
                    help='The name of the project: its folder, its DDEV project and its host name.')
parser.add_argument('-i', '--install',
                    action='store_true',
                    default=False,
                    help='Add the test app of the step pack: a tea shop desk of plain Python functions on four tabs (every common input, examples, a table, a file upload and download, an echo chat, a slow report with its progress and the queue). Without it a first app, to make yours from.')
parser.add_argument('-a', '--add-users',
                    action='store_true',
                    default=False,
                    help='Accepted for the Build menu: the app has no accounts, so nothing is added.')
parser.add_argument('-v', '--gradio-version',
                    default="",
                    help='The release of the framework, 6.34.0 (the current one) by default. Example: --gradio-version 6.34.0')
parser.add_argument('--python-version',
                    default="",
                    help='The Python of the app, which uv fetches into the project: 3.12 by default. Example: --python-version 3.13')
parser.add_argument('-l', '--launch',
                    action='store_true',
                    default=False,
                    help='Open the app in a browser when it is ready.')
ARGEOF
