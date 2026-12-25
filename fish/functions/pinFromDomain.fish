function pinFromDomain
    openssl s_client -connect $argv[1]:443 -servername $argv[1] -showcerts </dev/null 2>/dev/null \
        | openssl x509 -pubkey -noout \
        | openssl pkey -pubin -outform DER \
        | openssl dgst -sha256 -binary \
        | openssl enc -base64
end
