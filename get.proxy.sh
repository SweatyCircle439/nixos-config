TOKEN=$(step ca token proxy --provisioner longLived --key ~/jwk.key --ca-url https://ca.439te.ch --root ~/isrgrootx1.pem)

step certificate create proxy.csr --no-password --insecure --kty EC --curve P-256 --csr proxy proxy.key
curl -s https://ca.439te.ch/1.0/sign -H 'Content-Type: application/json' -d "$(jq -n --rawfile csr proxy.csr --arg ott "$TOKEN" '{csr:$csr, ott:$ott}')" > /tmp/proxy.json

jq -r '.certChain[]' /tmp/proxy.json > proxy.pem
