function certContentFromDomain
    openssl s_client -showcerts -servername $argv[1] -connect $argv[1]:443 </dev/null 2>/dev/null | openssl x509 -outform DER | openssl enc -base64 | tr -d '\n'
end
