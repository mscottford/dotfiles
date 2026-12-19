#!/bin/bash
#
# Install SDKMAN, which home/.zshrc loads from ~/.sdkman. Does nothing if it is
# already installed.
#
# Run this after `brew bundle --global`: SDKMAN's installer needs Bash 4 or
# newer, and macOS only includes 3.2.

set -eu

export SDKMAN_DIR=${SDKMAN_DIR:-$HOME/.sdkman}
init=$SDKMAN_DIR/bin/sdkman-init.sh

if [ -s "$init" ]; then
  echo "SDKMAN is already installed in $SDKMAN_DIR"
  exit 0
fi

modern_bash=
for candidate in "$(command -v bash || true)" /opt/homebrew/bin/bash /usr/local/bin/bash; do
  if [ -x "$candidate" ] && "$candidate" -c '[ "${BASH_VERSINFO[0]}" -ge 4 ]'; then
    modern_bash=$candidate
    break
  fi
done
if [ -z "$modern_bash" ]; then
  echo "SDKMAN's installer needs Bash 4 or newer. Run: brew bundle --global" >&2
  exit 1
fi

installer=$(mktemp)
trap 'rm -f "$installer"' EXIT

# rcupdate=false stops the installer from editing .zshrc, which already loads
# SDKMAN and is a link into this repository.
curl -fsSL 'https://get.sdkman.io?rcupdate=false' -o "$installer"
"$modern_bash" "$installer"

# The installer can exit successfully after a failed download
if [ ! -s "$init" ]; then
  echo "SDKMAN was not installed; see the output above" >&2
  exit 1
fi

echo "Installed SDKMAN in $SDKMAN_DIR. Open a new terminal to use the sdk command."
