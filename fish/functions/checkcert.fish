function checkcert
    if test -z "$argv[1]"
        echo "ERROR: No domain specified."
        return 1
    end

    set -l domain $argv[1]
    set -l temp (echo | openssl s_client -connect "$domain:443" -servername "$domain" 2>/dev/null | openssl x509 -noout -enddate -issuer -subject)
    set -l subject (string match -r -- '^subject=.*' $temp | string match -rg -- '\bO\s*=\s*([^,/]+)')
    if test -n "$subject"
        echo "Subject: $subject"
    end
    echo -n "Issued By: "
    string match -r -- '^issuer=.*' $temp | string match -rg -- '\bCN\s*=\s*([^,/]+)'
    echo -n "Expires: "
    string match -r -- '^notAfter=.*' $temp | string replace -- 'notAfter=' ''
end
