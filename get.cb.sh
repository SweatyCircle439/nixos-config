TOKEN=$(step ca token chromebook --provisioner mTLS --key ~/jwk.key --ca-url https://ca.439te.ch --root ~/isrgrootx1.pem)

step certificate create chromebook.csr --no-password --insecure --kty EC --curve P-256 --csr chromebook chromebook.key
curl -s https://ca.439te.ch/1.0/sign -H 'Content-Type: application/json' -d "$(jq -n --rawfile csr chromebook.csr --arg ott "$TOKEN" '{csr:$csr, ott:$ott}')" > /tmp/chromebook.json

jq -r '.certChain[]' /tmp/chromebook.json > chromebook.chain.pem
