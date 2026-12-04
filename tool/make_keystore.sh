#!/usr/bin/env bash
# Creates the release keystore and android/key.properties (both git-ignored).
# Run once per project; keep a copy of the .jks somewhere safe — without it
# you cannot publish an update.
set -euo pipefail
cd "$(dirname "$0")/.."

KEYSTORE=android/app/finwise-release.jks
if [[ -f "$KEYSTORE" ]]; then
  echo "$KEYSTORE already exists — not overwriting." >&2
  exit 1
fi

read -r -s -p "Choose a keystore password (6+ chars): " PASS; echo
keytool -genkeypair -v \
  -keystore "$KEYSTORE" -storetype PKCS12 \
  -alias finwise -keyalg RSA -keysize 2048 -validity 10000 \
  -storepass "$PASS" -keypass "$PASS" \
  -dname "CN=FinWise, OU=Mobile Development, O=KBTU, L=Almaty, C=KZ"

cat > android/key.properties <<PROPS
storePassword=$PASS
keyPassword=$PASS
keyAlias=finwise
storeFile=finwise-release.jks
PROPS
echo "Created $KEYSTORE and android/key.properties"
