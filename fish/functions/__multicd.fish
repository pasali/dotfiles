# Expands `...` to `cd ../..`, `....` to `cd ../../..` and so on.
function __multicd
    echo cd (string repeat -n (math (string length -- $argv[1]) - 1) ../)
end
