#!/bin/sh
# Makes the certificates and the key in this folder: throwaways for the tests, signed by nobody but themselves and
# worth nothing. The marks are Apple's, so that they are read like Apple's; no Mac or iPhone trusts them.
# Usage: sh make.sh, in this folder. What the tests expect of the bytes has to be recorded again afterwards.
set -e
work=$(mktemp -d ./make.XXXXXX)
trap 'rm -rf "$work"' EXIT
cat > "$work/conf" <<'END'
[req]
distinguished_name = name
[name]
[root]
basicConstraints = critical, CA:TRUE
keyUsage = critical, keyCertSign, cRLSign
[relations]
basicConstraints = critical, CA:TRUE, pathlen:0
keyUsage = critical, keyCertSign, cRLSign
1.2.840.113635.100.6.2.1 = DER:0500
[developer_id_ca]
basicConstraints = critical, CA:TRUE, pathlen:0
keyUsage = critical, keyCertSign, cRLSign
1.2.840.113635.100.6.2.6 = DER:0500
[apple]
basicConstraints = critical, CA:FALSE
keyUsage = critical, digitalSignature
extendedKeyUsage = critical, codeSigning
1.2.840.113635.100.6.1.2 = critical, DER:0500
[developer_id]
basicConstraints = critical, CA:FALSE
keyUsage = critical, digitalSignature
extendedKeyUsage = critical, codeSigning
1.2.840.113635.100.6.1.13 = critical, DER:0500
[own]
basicConstraints = critical, CA:FALSE
keyUsage = critical, digitalSignature
extendedKeyUsage = critical, codeSigning
END
self() { openssl req -x509 -new -utf8 -key "$1" -sha256 -days 7300 -subj "$2" -config "$work/conf" -extensions "$3" -out "$4"; }
under() {
    openssl req -new -utf8 -key "$1" -subj "$2" -config "$work/conf" -out "$work/request"
    openssl x509 -req -in "$work/request" -CA "$work/$5.crt" -CAkey "$work/$5.key" -set_serial "$6" -days 7300 -sha256 -extfile "$work/conf" -extensions "$3" -out "$4"
}
for n in root relations developer_id_ca key; do openssl genrsa -out "$work/$n.key" 2048; done
openssl pkcs8 -topk8 -nocrypt -in "$work/key.key" -out key.pem
self "$work/root.key" "/CN=Test Root/O=Test Authority" root "$work/root.crt"
under "$work/relations.key" "/CN=Test Relations/OU=T1/O=Test Authority" relations "$work/relations.crt" root 11
under "$work/developer_id_ca.key" "/CN=Test Developer IDs/O=Test Authority" developer_id_ca "$work/developer_id_ca.crt" root 12
under key.pem "/UID=PERSON0001/CN=Apple Development: Jo Test (PERSON0001)/OU=9TESTTEAM1/O=Jo Test/C=DE" apple "$work/apple.crt" relations 200
under key.pem "/UID=TESTTEAM02/CN=Developer ID Application: Jo Test (TESTTEAM02)/OU=TESTTEAM02/O=Jo Test/C=DE" developer_id "$work/developer_id.crt" developer_id_ca 201
self key.pem "/CN=Test Own" own own.pem
cat "$work/root.crt" "$work/apple.crt" "$work/relations.crt" > apple.pem
cat "$work/developer_id.crt" "$work/developer_id_ca.crt" "$work/root.crt" > developer_id.pem
