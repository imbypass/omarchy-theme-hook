#!/bin/bash

# shellcheck source=_vscode-common.lib
source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/_vscode-common.lib"

apply_vscode_family_theme "code" "VS Code" \
    "$HOME/.vscode-oss/extensions" \
    "$HOME/.vscode/extensions"
