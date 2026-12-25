# pem to der
function pem2der
    openssl x509 -in $argv[1] -inform PEM -outform DER | openssl enc -base64 | tr -d '\n'
end
