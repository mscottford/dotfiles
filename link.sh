#!/bin/bash
#
# Manage the symlinks from the home directory into this repository.
#
#   ./link.sh           create any missing links
#   ./link.sh status    show the state of each link, changing nothing
#   ./link.sh unlink    remove the links that point into this repository
#
# Existing files are never overwritten or deleted. Exits with status 1 if any
# entry needs attention.

set -u

# Paths to link, relative to both this repository and the home directory.
# Link a directory only if everything in it belongs in the repository.
LINKS=(
  .Brewfile
  .config/kitty
)

repo=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P) || exit 1
problems=0

report() { printf '%-10s %s\n' "$1" "$2"; }
problem() { report "$@"; problems=1; }

# Prints one of: no-source, linked, missing, conflict
state_of() {
  local source=$repo/$1 target=$HOME/$1
  if [ -L "$target" ] && [ "$(readlink "$target")" = "$source" ]; then
    if [ -e "$source" ]; then echo linked; else echo no-source; fi
  elif [ ! -e "$source" ]; then echo no-source
  elif [ -e "$target" ] || [ -L "$target" ]; then echo conflict
  else echo missing
  fi
}

link() {
  case $(state_of "$1") in
    linked) report ok "~/$1" ;;
    missing)
      if mkdir -p "$(dirname "$HOME/$1")" && ln -s "$repo/$1" "$HOME/$1"; then
        report linked "~/$1"
      else
        problem failed "~/$1"
      fi ;;
    conflict) problem conflict "~/$1 already exists; move it aside and run this again" ;;
    no-source) problem no-source "$1 is not in this checkout" ;;
  esac
}

status() {
  case $(state_of "$1") in
    linked) report ok "~/$1" ;;
    missing) problem missing "~/$1" ;;
    conflict) problem conflict "~/$1 exists but is not a link to this repository" ;;
    no-source) problem no-source "$1 is not in this checkout" ;;
  esac
}

unlink_path() {
  local target=$HOME/$1
  if [ -L "$target" ] && [ "$(readlink "$target")" = "$repo/$1" ]; then
    if rm "$target"; then report unlinked "~/$1"; else problem failed "~/$1"; fi
  else
    report skipped "~/$1 is not a link to this repository"
  fi
}

case ${1:-link} in
  link) action=link ;;
  status) action=status ;;
  unlink) action=unlink_path ;;
  *) echo "usage: $0 [link|status|unlink]" >&2; exit 2 ;;
esac

for path in "${LINKS[@]}"; do
  "$action" "$path"
done

exit "$problems"
