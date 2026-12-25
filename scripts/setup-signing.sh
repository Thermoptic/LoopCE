#!/bin/bash
# Run once (it is safe to run again): creates a self-signed certificate in your login keychain, so that macOS recognizes
# LoopCE as the same app after a rebuild and keeps its Accessibility permission.
set -euo pipefail

CERT_NAME="LoopCE Local Signing"
KEYCHAIN="$HOME/Library/Keychains/login.keychain-db"
OPENSSL=/usr/bin/openssl

TMP_DIR="$(mktemp -d)"
trap 'rm -rf "$TMP_DIR"' EXIT

if security find-identity -p codesigning "$KEYCHAIN" | grep -Fq "\"$CERT_NAME\""; then
  echo "The certificate \"$CERT_NAME\" already exists."
else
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
  echo "Created the certificate \"$CERT_NAME\"."
fi

# Without this, codesign can fail with errSecInternalComponent instead of asking for permission.
echo
echo "Type your Mac login password if asked. Nothing is shown while you type. It goes straight to macOS."
security unlock-keychain "$KEYCHAIN"
security set-key-partition-list -S apple-tool:,apple: -s -l "$CERT_NAME" "$KEYCHAIN" >/dev/null \
  || echo "Could not change the key's permissions. Trying anyway..."

IDENTITY="$(security find-identity -p codesigning "$KEYCHAIN" \
  | awk -v name="\"$CERT_NAME\"" 'index($0, name) { print $2; exit }')"
cp /usr/bin/true "$TMP_DIR/test"
if codesign --force --sign "$IDENTITY" "$TMP_DIR/test"; then
  echo "Signing works. Now run  bash scripts/build.sh"
else
  echo "ERROR: signing still doesn't work. LoopCE can be built anyway, but macOS will ask for the" >&2
  echo "Accessibility permission again after every build." >&2
  exit 1
fi
