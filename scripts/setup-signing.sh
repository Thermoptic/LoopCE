#!/bin/bash
# Run once: creates a self-signed certificate in your login keychain, so that macOS recognizes
# LoopCE as the same app after a rebuild and keeps its Accessibility permission.
set -euo pipefail

CERT_NAME="LoopCE Local Signing"
KEYCHAIN="$HOME/Library/Keychains/login.keychain-db"
OPENSSL=/usr/bin/openssl

if security find-identity -p codesigning "$KEYCHAIN" | grep -Fq "\"$CERT_NAME\""; then
  echo "The certificate \"$CERT_NAME\" already exists."
  exit 0
fi

TMP_DIR="$(mktemp -d)"
trap 'rm -rf "$TMP_DIR"' EXIT
PASS="$("$OPENSSL" rand -hex 16)"

cat > "$TMP_DIR/cert.cnf" <<EOF
[ req ]
distinguished_name = dn
x509_extensions = ext
prompt = no
[ dn ]
CN = $CERT_NAME
[ ext ]
basicConstraints = critical,CA:false
keyUsage = critical,digitalSignature
extendedKeyUsage = critical,codeSigning
EOF

"$OPENSSL" req -x509 -newkey rsa:2048 -nodes -days 3650 -config "$TMP_DIR/cert.cnf" \
  -keyout "$TMP_DIR/key.pem" -out "$TMP_DIR/cert.pem" 2>/dev/null
"$OPENSSL" pkcs12 -export -name "$CERT_NAME" -inkey "$TMP_DIR/key.pem" -in "$TMP_DIR/cert.pem" \
  -out "$TMP_DIR/identity.p12" -passout "pass:$PASS"
security import "$TMP_DIR/identity.p12" -k "$KEYCHAIN" -P "$PASS" -T /usr/bin/codesign >/dev/null

echo "Created \"$CERT_NAME\". Now run  bash scripts/build.sh  and allow codesign to use the key (Always Allow)."
