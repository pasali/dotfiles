# pfx to pem conversion
function pfx2pem
    openssl pkcs12 -in $argv[1] -out certificate.pem -nokeys -clcerts
end
