TOKEN=$(step ca token sweatycircle439 --provisioner mTLS --key ~/jwk.key --ca-url https://ca.439te.ch --root ~/isrgrootx1.pem)

step certificate create sweatycircle439.csr --no-password --insecure --kty EC --curve P-256 --csr sweatycircle439 sweatycircle439.key
curl -s https://ca.439te.ch/1.0/sign -H 'Content-Type: application/json' -d "$(jq -n --rawfile csr sweatycircle439.csr --arg ott "$TOKEN" '{csr:$csr, ott:$ott}')" > /tmp/sweatycircle439.json

jq -r '.certChain[]' /tmp/sweatycircle439.json > sweatycircle439.chain.pem
