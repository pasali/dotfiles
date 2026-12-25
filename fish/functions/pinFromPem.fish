function pinFromPem
    openssl x509 -in $argv[1] -pubkey -noout | openssl pkey -pubin -outform der | openssl dgst -sha256 -binary | openssl enc -base64
end
