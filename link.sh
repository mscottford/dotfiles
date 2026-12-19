#!/bin/bash
#
# Create the symlinks listed in links.txt.
#
#   ./link.sh           create missing links, and update links to files that
#                       have moved within this repository
#   ./link.sh status    show the state of each link, changing nothing
#   ./link.sh unlink    remove the links that point into this repository
#
# Existing files are never overwritten or deleted. Exits with status 1 if any
# entry needs attention.

set -u

repo=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P) || exit 1
inventory=$repo/links.txt
problems=0

report() { printf '%-10s %s\n' "$1" "$2"; }
problem() { report "$@"; problems=1; }

trim() {
  local s=$1
  s=${s#"${s%%[![:space:]]*}"}
  s=${s%"${s##*[![:space:]]}"}
  printf '%s' "$s"
}

# Each action takes: file in the repository, link location, location as listed

is_linked() { [ -L "$2" ] && [ "$(readlink "$2")" = "$repo/$1" ]; }

# True if the location is a link to some other path in this repository
is_stale() {
  [ -L "$2" ] && case $(readlink "$2") in "$repo"/*) ! is_linked "$@" ;; *) false ;; esac
}

link() {
  if [ ! -e "$repo/$1" ]; then problem no-source "$1 is not in this checkout"
  elif is_linked "$1" "$2"; then report ok "$3 -> $1"
  elif is_stale "$1" "$2"; then
    if ln -sfn "$repo/$1" "$2"; then report updated "$3 -> $1"; else problem failed "$3"; fi
  elif [ -e "$2" ] || [ -L "$2" ]; then
    problem conflict "$3 already exists; move it aside and run this again"
  elif mkdir -p "$(dirname "$2")" && ln -s "$repo/$1" "$2"; then
    report linked "$3 -> $1"
  else problem failed "$3"
  fi
}

status() {
  if [ ! -e "$repo/$1" ]; then problem no-source "$1 is not in this checkout"
  elif is_linked "$1" "$2"; then report ok "$3 -> $1"
  elif is_stale "$1" "$2"; then problem outdated "$3 should link to $1"
  elif [ -e "$2" ] || [ -L "$2" ]; then
    problem conflict "$3 exists but is not a link to $1"
  else problem missing "$3 -> $1"
  fi
}

unlink_path() {
  if ! is_linked "$1" "$2"; then report skipped "$3 is not a link to $1"
  elif rm "$2"; then report unlinked "$3"
  else problem failed "$3"
  fi
}

case ${1:-link} in
  link) action=link ;;
  status) action=status ;;
  unlink) action=unlink_path ;;
  *) echo "usage: $0 [link|status|unlink]" >&2; exit 2 ;;
esac

[ -r "$inventory" ] || { echo "cannot read $inventory" >&2; exit 1; }

while IFS= read -r line || [ -n "$line" ]; do
  line=$(trim "$line")
  case $line in ''|'#'*) continue ;; esac

  file=$(trim "${line%%->*}")
  location=$(trim "${line#*->}")
  case $line in *'->'*) ;; *) location= ;; esac
  case $location in
    '~/'?*) target=$HOME/${location#??} ;;
    /?*) target=$location ;;
    *) target= ;;
  esac
  if [ -z "$file" ] || [ -z "$target" ]; then
    problem invalid "$line"
    continue
  fi

  "$action" "$file" "$target" "$location"
done < "$inventory"

exit "$problems"
