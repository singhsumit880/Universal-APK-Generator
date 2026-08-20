#!/usr/bin/env bash
set -euo pipefail

: "${AAB_PATH:?AAB_PATH is required}"
: "${BUNDLETOOL_JAR:?BUNDLETOOL_JAR is required}"
: "${OUTPUT_DIR:?OUTPUT_DIR is required}"
: "${SIGNING_MODE:=debug}"

mkdir -p "$OUTPUT_DIR"

apks_path="${OUTPUT_DIR}/app.apks"
extract_dir="${OUTPUT_DIR}/apks"
signing_args=()

if [[ "$SIGNING_MODE" == "release" ]]; then
  : "${APK_KEYSTORE_BASE64:?APK_KEYSTORE_BASE64 secret is required for release signing}"
  : "${APK_KEY_ALIAS:?APK_KEY_ALIAS secret is required for release signing}"
  : "${APK_KEYSTORE_PASSWORD:?APK_KEYSTORE_PASSWORD secret is required for release signing}"
  : "${APK_KEY_PASSWORD:?APK_KEY_PASSWORD secret is required for release signing}"

  keystore_path="${RUNNER_TEMP:-/tmp}/apk-signing-keystore.jks"
  printf '%s' "$APK_KEYSTORE_BASE64" | base64 --decode > "$keystore_path"

  signing_args=(
    "--ks=${keystore_path}"
    "--ks-key-alias=${APK_KEY_ALIAS}"
    "--ks-pass=pass:${APK_KEYSTORE_PASSWORD}"
    "--key-pass=pass:${APK_KEY_PASSWORD}"
  )
else
  echo "Using generated debug signing key. Do not use this APK for production distribution."

  keystore_path="${RUNNER_TEMP:-/tmp}/debug.keystore"
  keytool -genkeypair \
    -keystore "$keystore_path" \
    -storepass android \
    -keypass android \
    -alias androiddebugkey \
    -keyalg RSA \
    -keysize 2048 \
    -validity 10000 \
    -dname "CN=Android Debug,O=Android,C=US"

  signing_args=(
    "--ks=${keystore_path}"
    "--ks-key-alias=androiddebugkey"
    "--ks-pass=pass:android"
    "--key-pass=pass:android"
  )
fi

java -jar "$BUNDLETOOL_JAR" build-apks \
  --bundle="$AAB_PATH" \
  --output="$apks_path" \
  --mode=universal \
  "${signing_args[@]}"

rm -rf "$extract_dir"
mkdir -p "$extract_dir"
unzip -q "$apks_path" -d "$extract_dir"

if [[ ! -f "${extract_dir}/universal.apk" ]]; then
  echo "bundletool did not produce universal.apk" >&2
  exit 1
fi

cp "${extract_dir}/universal.apk" "${OUTPUT_DIR}/universal.apk"
sha256sum "${OUTPUT_DIR}/universal.apk" > "${OUTPUT_DIR}/checksums.txt"
