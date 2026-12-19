# dotfiles

Settings files for macOS.

## Set up a new computer

```sh
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/mscottford/dotfiles/master/bootstrap.sh)"
```

This installs Homebrew, clones this repository to `~/code/personal/dotfiles`, and runs the steps below. It is safe to run again.

## What's here

| Path | Purpose |
|---|---|
| `home/` | Files that belong in the home directory, at the same relative paths |
| `links.txt` | Inventory of symlinks and where each one goes |
| `link.sh` | Creates the symlinks; also `./link.sh status` and `./link.sh unlink` |
| `home/.Brewfile` | Homebrew packages to install |
| `bootstrap-sdkman.sh` | Installs SDKMAN |
| `bootstrap.sh` | Runs all of the above |

## Add a settings file

1. Move it into `home/`, at the same relative path.
2. Add a line for it to `links.txt`.
3. Run `./link.sh`.
