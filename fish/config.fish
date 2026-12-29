# Fish port of zprofile, exports, aliases and zshrc. Functions live in
# functions/, one file each, and are autoloaded on first use.

###############
#    ENV
###############

# Homebrew on Apple Silicon
if test -x /opt/homebrew/bin/brew
    /opt/homebrew/bin/brew shellenv fish | source
end

# After brew so personal PATH entries take precedence. fish_add_path
# skips entries already present, so nested shells keep PATH unique.
fish_add_path --global --move --path $HOME/.local/bin $HOME/go/bin

# OrbStack: docker, orb and kubectl CLIs
test -r ~/.orbstack/shell/init2.fish; and source ~/.orbstack/shell/init2.fish

set -gx EDITOR vim
set -gx LANG en_US.UTF-8

# BSD/macOS ls reads LSCOLORS; GNU tools (gls, tree) read LS_COLORS
set -gx LSCOLORS cxBxhxDxfxhxhxhxhxcxcx
set -gx LS_COLORS 'no=00:fi=00:di=01;31:ln=01;36:pi=40;33:so=01;35:do=01;35:bd=40;33;01:cd=40;33;01:or=40;31;01:ex=01;32:*.tar=01;31:*.tgz=01;31:*.arj=01;31:*.taz=01;31:*.lzh=01;31:*.zip=01;31:*.z=01;31:*.Z=01;31:*.gz=01;31:*.bz2=01;31:*.deb=01;31:*.rpm=01;31:*.jar=01;31:*.jpg=01;35:*.jpeg=01;35:*.gif=01;35:*.bmp=01;35:*.pbm=01;35:*.pgm=01;35:*.ppm=01;35:*.tga=01;35:*.xbm=01;35:*.xpm=01;35:*.tif=01;35:*.tiff=01;35:*.png=01;35:*.mov=01;35:*.mpg=01;35:*.mpeg=01;35:*.avi=01;35:*.fli=01;35:*.gl=01;35:*.dl=01;35:*.xcf=01;35:*.xwd=01;35:*.ogg=01;35:*.mp3=01;35:*.wav=01;35:'

# support colors in less
set -gx LESS_TERMCAP_mb \e'[01;31m'
set -gx LESS_TERMCAP_md \e'[01;31m'
set -gx LESS_TERMCAP_me \e'[0m'
set -gx LESS_TERMCAP_se \e'[0m'
set -gx LESS_TERMCAP_so \e'[01;44;33m'
set -gx LESS_TERMCAP_ue \e'[0m'
set -gx LESS_TERMCAP_us \e'[01;32m'

# Machine-local secrets (untracked, chmod 600). Shared with zsh: keep it
# to plain `export NAME=value` lines, which both shells parse.
test -r ~/.secrets; and source ~/.secrets

status is-interactive; or return

###############
#    INTERACTIVE
###############

set -g fish_greeting

# Easier navigation: .., ..., ...., ..... and -
abbr --add dotdot --regex '^\.\.+$' --function __multicd
abbr --add -- - 'cd -'

# Shortcuts
abbr --add dl 'cd ~/Downloads'
abbr --add p 'cd ~/projects'

abbr --add g git

abbr --add k kubectl
abbr --add kaf 'kubectl apply -f'

abbr --add tf terraform
abbr --add tfa 'terraform apply'
abbr --add tfp 'terraform plan'

abbr --add mci 'mvn clean install'

abbr --add localip 'ipconfig getifaddr en0'

###############
#    GIT PROMPT
###############

# fish_git_prompt settings, used by fish_prompt. In a slow repo, turn the
# change markers off with `git config bash.showDirtyState false` and
# `git config bash.showUntrackedFiles false`.
set -g __fish_git_prompt_showdirtystate 1
set -g __fish_git_prompt_showuntrackedfiles 1
set -g __fish_git_prompt_char_dirtystate '✗'
set -g __fish_git_prompt_char_stagedstate '+'
set -g __fish_git_prompt_char_untrackedfiles '?'
set -g __fish_git_prompt_color_prefix --bold blue
set -g __fish_git_prompt_color_suffix --bold blue
set -g __fish_git_prompt_color_branch red
set -g __fish_git_prompt_color_flags yellow
set -g __fish_git_prompt_color_dirtystate yellow
set -g __fish_git_prompt_color_stagedstate green
set -g __fish_git_prompt_color_untrackedfiles yellow

###############
#    KEY BINDINGS
###############

function fish_user_key_bindings
    fish_vi_key_bindings

    # Open line in $EDITOR by pressing 'v' in normal mode
    bind -M default v edit_command_buffer

    # Some emacs keybindings won't hurt nobody
    bind -M insert ctrl-a beginning-of-line
    bind -M insert ctrl-e end-of-line
end

# Plain `$` prompt carries the mode via fish_prompt colors; no [I]/[N].
function fish_mode_prompt
end

###############
#    THIRD PARTY
###############

# https://github.com/gsamokovarov/jump
command -q jump; and jump shell fish | source
