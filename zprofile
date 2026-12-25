# zsh file; shellcheck only understands sh/bash
# shellcheck disable=all
# Login shell setup: environment variables, which every child process
# inherits. Interactive-only setup (aliases, prompt, completion) is in zshrc.

# tmux panes are login shells and re-run this file; keep PATH entries unique.
typeset -U path PATH

# Homebrew on Apple Silicon
if [[ -x /opt/homebrew/bin/brew ]]; then
  eval "$(/opt/homebrew/bin/brew shellenv)"
fi

# After brew so personal PATH entries take precedence.
[[ -r ~/.exports ]] && source ~/.exports

# Machine-local secrets (untracked, chmod 600). Also sourced by fish: keep
# it to plain `export NAME=value` lines, which both shells parse.
[[ -r ~/.secrets ]] && source ~/.secrets

# Added by OrbStack: command-line tools and integration
# This won't be added again if you remove it.
source ~/.orbstack/shell/init.zsh 2>/dev/null || :
