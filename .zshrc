if type brew &>/dev/null
then
  FPATH="$(brew --prefix)/share/zsh/site-functions:${FPATH}"

  autoload -Uz compinit
  compinit
fi


export SDKMAN_DIR="$HOME/.sdkman"
[[ -s "$HOME/.sdkman/bin/sdkman-init.sh" ]] && source "$HOME/.sdkman/bin/sdkman-init.sh"
export PATH="/opt/homebrew/opt/ruby/bin:$PATH"

export ANDROID_HOME="$HOME/Library/Android/sdk"
export PATH="$ANDROID_HOME/emulator:$ANDROID_HOME/cmdline-tools/latest/bin:$ANDROID_HOME/platform-tools:$PATH"

export LDFLAGS="-L/opt/homebrew/opt/ruby/lib"
export CPPFLAGS="-I/opt/homebrew/opt/ruby/include"

export PATH="$HOME/go/bin:$PATH"
export PATH="$HOME/Library/Python/3.8/bin:$PATH"

export PATH="$HOME/.local/bin:$PATH"

# disable mouse clicks in Claude Code to avaid accidentally selecting the wrong choice
export CLAUDE_CODE_DISABLE_MOUSE_CLICKS=1

export PATH=$HOME/bin:$PATH
export CLICOLOR=true
# Add .NET Core SDK tools
export PATH="$PATH:$HOME/.dotnet/tools"

# include `freshli-agent-dotnet` in the path
export PATH="$PATH:$HOME/code/freshli/freshli-agent-dotnet/exe"

eval "$(/opt/homebrew/bin/brew shellenv)"
eval "$($(brew --prefix)/bin/rbenv init - zsh)"



export PYENV_ROOT="$HOME/.pyenv"
command -v pyenv >/dev/null || export PATH="$PYENV_ROOT/bin:$PATH"
eval "$(pyenv init -)"

eval "$(starship init zsh)"



# The following lines have been added by Docker Desktop to enable Docker CLI completions.
fpath=(/Users/mscottford/.docker/completions $fpath)
autoload -Uz compinit
compinit
# End of Docker CLI completions

eval "$(mise activate zsh)"

eval "$(zoxide init zsh)"
