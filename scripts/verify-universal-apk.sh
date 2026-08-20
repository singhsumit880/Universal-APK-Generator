#!/usr/bin/env bash
set -euo pipefail

apk_path="${1:?APK path is required}"
aab_path="${2:?AAB path is required}"
bundletool_jar="${3:?bundletool jar path is required}"
output_dir="$(dirname "$apk_path")"
metadata_file="${output_dir}/metadata.txt"
build_tools_dir="${ANDROID_HOME:-${ANDROID_SDK_ROOT:-}}/build-tools/35.0.0"
apksigner_bin="${APKSIGNER_BIN:-${build_tools_dir}/apksigner}"
aapt_bin="${AAPT_BIN:-${build_tools_dir}/aapt}"

if [[ ! -f "$apk_path" ]]; then
  echo "APK file does not exist: $apk_path" >&2
  exit 1
fi

if [[ ! -s "$apk_path" ]]; then
  echo "APK file is empty" >&2
  exit 1
fi

echo "Checking APK ZIP structure"
unzip -t "$apk_path" >/dev/null

echo "Verifying APK signature"
"$apksigner_bin" verify --verbose --print-certs "$apk_path" | tee "$metadata_file"

echo "" >> "$metadata_file"
echo "APK badging:" >> "$metadata_file"
"$aapt_bin" dump badging "$apk_path" | tee -a "$metadata_file"

aab_package="$(java -jar "$bundletool_jar" dump manifest --bundle="$aab_path" --xpath=/manifest/@package)"
apk_package="$("$aapt_bin" dump badging "$apk_path" | sed -n "s/^package: name='\([^']*\)'.*/\1/p" | head -n 1)"

if [[ -n "$aab_package" && -n "$apk_package" && "$aab_package" != "$apk_package" ]]; then
  echo "Package mismatch: AAB=${aab_package}, APK=${apk_package}" >&2
  exit 1
fi

echo "" >> "$metadata_file"
echo "AAB package: ${aab_package}" >> "$metadata_file"
echo "APK package: ${apk_package}" >> "$metadata_file"
echo "APK SHA-256:" >> "$metadata_file"
sha256sum "$apk_path" | tee -a "$metadata_file"
