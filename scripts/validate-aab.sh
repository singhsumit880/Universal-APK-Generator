#!/usr/bin/env bash
set -euo pipefail

aab_path="${1:?AAB path is required}"
bundletool_jar="${2:?bundletool jar path is required}"
max_size_mb="${3:-2048}"

if [[ ! -f "$aab_path" ]]; then
  echo "AAB file does not exist: $aab_path" >&2
  exit 1
fi

if [[ "${aab_path,,}" != *.aab ]]; then
  echo "Input file must use the .aab extension" >&2
  exit 1
fi

size_bytes="$(stat -c%s "$aab_path")"
max_bytes=$((max_size_mb * 1024 * 1024))

if (( size_bytes <= 0 )); then
  echo "AAB file is empty" >&2
  exit 1
fi

if (( size_bytes > max_bytes )); then
  echo "AAB file exceeds ${max_size_mb} MB" >&2
  exit 1
fi

echo "AAB SHA-256:"
sha256sum "$aab_path"

echo "Checking ZIP structure"
unzip -t "$aab_path" >/dev/null

echo "Running bundletool validation"
java -jar "$bundletool_jar" validate --bundle="$aab_path"

