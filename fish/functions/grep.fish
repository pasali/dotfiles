# Always enable colored grep output
function grep --wraps grep
    command grep --color=auto $argv
end
