#!/bin/bash
#
# Set up a new Mac. This is the only command needed:
#
#   /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/mscottford/dotfiles/master/bootstrap.sh)"
#
# It installs Homebrew, clones this repository, creates the symlinks, and
# installs the packages in home/.Brewfile and SDKMAN. It can also be run from a
# clone as ./bootstrap.sh. Steps that are already done are skipped, so it is
# safe to run again.

set -u

clone_dir=$HOME/code/personal/dotfiles
https_url=https://github.com/mscottford/dotfiles.git
ssh_url=git@github.com:mscottford/dotfiles.git

step() { printf '\n==> %s\n' "$1"; }
die() { echo "error: $1" >&2; exit 1; }

# Put brew on the PATH, if it is installed
load_brew() {
  local brew
  for brew in /opt/homebrew/bin/brew /usr/local/bin/brew; do
    if [ -x "$brew" ]; then eval "$("$brew" shellenv)"; return 0; fi
  done
  return 1
}

main() {
  [ "$(uname -s)" = Darwin ] || die "this script only supports macOS"

  step "Homebrew"
  if load_brew; then
    echo "Already installed"
  else
    # This also installs Apple's command line tools, which include git
    /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
    load_brew || die "Homebrew was not installed; see the output above"
  fi

  # Use the clone this script is in. Without one, clone and continue from there.
  local repo=
  if [ -n "${BASH_SOURCE[0]:-}" ]; then
    repo=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)
  fi
  if [ -z "$repo" ] || [ ! -f "$repo/links.txt" ]; then
    step "Dotfiles repository"
    if [ -d "$clone_dir/.git" ]; then
      echo "Already cloned in $clone_dir"
    else
      git clone "$https_url" "$clone_dir" || die "could not clone $https_url"
      # Cloning over HTTPS needs no SSH key; pushing uses SSH
      git -C "$clone_dir" remote set-url --push origin "$ssh_url"
    fi
    exec /bin/bash "$clone_dir/bootstrap.sh"
  fi

  # Carry on after a failed step, and list the failures at the end
  local failed=()

  step "Symlinks"
  "$repo/link.sh" || failed+=("symlinks: ./link.sh")

  step "Homebrew packages"
  brew bundle install --no-upgrade --file="$repo/home/.Brewfile" ||
    failed+=("Homebrew packages: brew bundle --file=home/.Brewfile")

  step "SDKMAN"
  "$repo/bootstrap-sdkman.sh" || failed+=("SDKMAN: ./bootstrap-sdkman.sh")

  if [ ${#failed[@]} -gt 0 ]; then
    step "Some steps need attention"
    echo "Fix the problems shown above, then run these again from $repo:"
    printf '  %s\n' "${failed[@]}"
    exit 1
  fi

  step "Done. Open a new terminal to use the new settings."
}

main
