# `$ dir git:(branch ✗) ` - green `$` after success, red after failure.
function fish_prompt
    set -l last_status $status
    if test $last_status -eq 0
        set_color --bold green
    else
        set_color --bold red
    end
    echo -n '$ '
    set_color cyan
    # Current directory name only, `~` at home (zsh's %c)
    if test "$PWD" = "$HOME"
        echo -n '~'
    else
        echo -n (path basename -- $PWD)
    end
    set_color normal
    echo -n ' '
    fish_git_prompt 'git:(%s) '
end
