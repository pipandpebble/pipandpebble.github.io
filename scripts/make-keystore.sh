#!/bin/bash
# Makes the Android upload keystore for Pip & Pebble: Star Adventure.
# Run this ONCE, on a trusted machine, and keep the file safe.
# Play App Signing means this key signs every future update: if it is lost,
# you cannot ship an update to the same Play listing again.
#
# Usage:  bash scripts/make-keystore.sh
# It writes upload.p12 next to where you run it and prints the four values
# that go into the repository's Actions secrets. Nothing here is committed.

set -euo pipefail

OUT="${1:-upload.p12}"
ALIAS="pipandpebble"
DN="CN=Pip and Pebble, O=Pip and Pebble Games, L=Alexandria, C=EG"

if [ -f "$OUT" ]; then
  echo "Refusing to overwrite $OUT. Move it away first." >&2
  exit 1
fi

# A long random password; printed once, then you paste it into the secret.
PW="$(openssl rand -base64 24 | tr -d '/+=' | cut -c1-24)"

keytool -genkeypair -v \
  -keystore "$OUT" \
  -storetype PKCS12 \
  -alias "$ALIAS" \
  -keyalg RSA \
  -keysize 4096 \
  -validity 10000 \
  -dname "$DN" \
  -storepass "$PW" \
  -keypass "$PW"

echo
echo "Keystore written to: $(pwd)/$OUT"
keytool -list -v -keystore "$OUT" -storepass "$PW" | grep -E 'Alias name|Valid from|SHA256' || true

echo
echo "Put these four secrets in the repository (Settings -> Secrets and variables -> Actions):"
echo
echo "  ANDROID_KEYSTORE_BASE64  = the single line printed below"
echo "  KEYSTORE_PASSWORD        = $PW"
echo "  KEY_ALIAS                = $ALIAS"
echo "  KEY_PASSWORD             = $PW"
echo
echo "ANDROID_KEYSTORE_BASE64:"
base64 -w0 "$OUT"; echo
echo
echo "Keep $OUT and that password somewhere safe (a password manager). Delete $OUT from any shared machine when done."
