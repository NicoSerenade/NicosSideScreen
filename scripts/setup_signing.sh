#!/bin/bash
# NicosSideScreen — one-time setup.
#
# Creates a self-signed code-signing certificate in your login keychain.
# Signing every build with this same certificate lets macOS recognise each new
# build as the same app, so Screen Recording / Accessibility permissions survive
# rebuilds (ad-hoc signing makes every build look like a brand-new app).
#
# It is only trusted on this Mac and only for signing code; it does not make the
# app trusted anywhere else.
set -euo pipefail

CERT_NAME="${1:-NicosSideScreen Local Signing}"
KEYCHAIN="$HOME/Library/Keychains/login.keychain-db"
OPENSSL=/usr/bin/openssl   # Apple's LibreSSL: its .p12 files import cleanly into Keychain

if security find-certificate -c "$CERT_NAME" "$KEYCHAIN" >/dev/null 2>&1; then
    echo "✓ The certificate \"$CERT_NAME\" already exists. Nothing to do."
    exit 0
fi

TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT

cat > "$TMP/cert.cnf" <<EOF
[ req ]
distinguished_name = dn
x509_extensions    = ext
prompt             = no
[ dn ]
CN = $CERT_NAME
[ ext ]
keyUsage         = critical, digitalSignature
extendedKeyUsage = critical, codeSigning
EOF

echo "Creating certificate \"$CERT_NAME\"..."
"$OPENSSL" req -x509 -newkey rsa:2048 -nodes -days 3650 \
    -config "$TMP/cert.cnf" -keyout "$TMP/key.pem" -out "$TMP/cert.pem" 2>/dev/null

PASS=$("$OPENSSL" rand -hex 16)
"$OPENSSL" pkcs12 -export -inkey "$TMP/key.pem" -in "$TMP/cert.pem" \
    -name "$CERT_NAME" -passout pass:"$PASS" -out "$TMP/cert.p12"

echo "Importing into your login keychain..."
security import "$TMP/cert.p12" -k "$KEYCHAIN" -P "$PASS" -T /usr/bin/codesign >/dev/null

echo "Marking it as trusted for code signing (macOS will ask for your password)..."
if ! security add-trusted-cert -r trustRoot -p codeSign -k "$KEYCHAIN" "$TMP/cert.pem"; then
    echo "⚠ Could not mark it as trusted. Signing may still work; if the build fails, tell Claude."
fi

echo ""
security find-identity -p codesigning "$KEYCHAIN" | grep "$CERT_NAME" || true
echo "✓ Done. Now run: ./scripts/build_local.sh"
