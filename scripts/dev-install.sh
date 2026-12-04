#!/bin/bash

# Usage: ./scripts/dev-install.sh [install|reinstall|uninstall]
# Install/reinstall unlink Homebrew's spm-kit after a successful debug installation.
# Uninstall deliberately restores Homebrew's spm-kit if installed.

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"

usage() {
  echo "Usage: $0 [install|reinstall|uninstall]"
  echo "Install/reinstall activate the debug build; uninstall restores Homebrew if installed."
}

switch_homebrew() {
  local action="$1"

  if ! command -v brew >/dev/null 2>&1; then
    echo "Homebrew unavailable; skipping $action."
    return
  fi

  if [[ -z "$(brew list --formula --versions spm-kit)" ]]; then
    echo "Homebrew's spm-kit is not installed; skipping $action."
    return
  fi

  if ! brew "$action" spm-kit; then
    echo "Error: Homebrew $action failed; CLI switching is incomplete." >&2
    return 1
  fi
}

install() {
  swift package --package-path "$REPO_ROOT" -c debug experimental-install --product spm-kit
  switch_homebrew unlink
  echo "Debug build installed: $HOME/.swiftpm/bin/spm-kit"
  if [[ "$(command -v spm-kit || true)" != "$HOME/.swiftpm/bin/spm-kit" ]]; then
    echo 'Ensure $HOME/.swiftpm/bin comes first on PATH to run this build as spm-kit.'
  fi
}

uninstall() {
  swift package --package-path "$REPO_ROOT" experimental-uninstall spm-kit
}

if [[ $# -ne 1 ]]; then
  usage >&2
  exit 1
fi

case "$1" in
  install)
    install
    ;;
  reinstall)
    uninstall
    install
    ;;
  uninstall)
    uninstall
    switch_homebrew link
    ;;
  -h|--help)
    usage
    ;;
  *)
    usage >&2
    exit 1
    ;;
esac
