# pcurl - curl wrapper that resolves the PUBLIC IP (bypasses internal/split-horizon DNS)
# Usage: pcurl [any curl flags] <url>
# Optional: set PCURL_RESOLVER to change the external DNS (default 8.8.8.8)
function pcurl
    set -l resolver 8.8.8.8
    set -q PCURL_RESOLVER; and test -n "$PCURL_RESOLVER"; and set resolver $PCURL_RESOLVER

    # 1) Prefer an explicit http(s):// argument (unambiguous, ignores flag values)
    set -l url (string match -r -- '^https?://.*' $argv)[1]

    # 2) Fallback: URL is the last argument (as long as it isn't a flag)
    if test -z "$url"; and set -q argv[-1]
        string match -q -- '-*' $argv[-1]; or set url $argv[-1]
    end

    if test -z "$url"
        echo "usage: pcurl [curl flags] <url>   (url needs http(s):// or must be the last arg)" >&2
        return 1
    end

    # Parse scheme / host / port; default to https if no scheme given
    set -l scheme https
    set -l host $url
    if string match -q -- '*://*' $url
        set scheme (string split -m1 -- '://' $url)[1]
        set host (string split -m1 -- '://' $url)[2]
    end
    set host (string split -m1 -- / $host)[1] # strip path
    set host (string split -m1 -- '?' $host)[1] # strip query

    set -l port 443
    test "$scheme" = http; and set port 80
    if string match -q -- '*:*' $host
        set port (string split -r -m1 -- : $host)[2]
        set host (string split -m1 -- : $host)[1]
    end

    # Resolve the PUBLIC IP via external resolver
    set -l ip (dig +short $host @$resolver A | string match -r -- '^[0-9.]+$')[-1]
    if test -z "$ip"
        echo "❌ pcurl: could not resolve $host via $resolver" >&2
        return 1
    end

    echo "pcurl: $host:$port → $ip (via $resolver)" >&2

    # Run curl with all original args + the resolve override
    command curl --resolve "$host:$port:$ip" $argv
end
