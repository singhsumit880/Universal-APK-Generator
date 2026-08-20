#!/usr/bin/env bash
set -euo pipefail

version="${1:?bundletool version is required}"
tools_dir="${2:?tools directory is required}"

mkdir -p "$tools_dir"

url="https://github.com/google/bundletool/releases/download/${version}/bundletool-all-${version}.jar"
output="${tools_dir}/bundletool.jar"

echo "Downloading bundletool ${version}"
curl --fail --location --retry 3 --output "$output" "$url"

java -jar "$output" version

