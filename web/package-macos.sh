#!/bin/bash
set -euo pipefail

web_dir="$(cd -- "$(dirname -- "$0")" && pwd)"
output="${1:?Podaj ścieżkę do pliku ZIP importera.}"
if [[ -e "$output" ]]; then
    printf 'Plik już istnieje: %s\n' "$output" >&2
    exit 1
fi

stage="$(mktemp -d)"
trap 'rm -rf -- "$stage"' EXIT
app="$stage/Investor Mail Importer.app"
/usr/bin/osacompile -o "$app" "$web_dir/MailImporter.applescript"
/usr/bin/codesign --verify --deep --strict "$app"
/usr/bin/ditto -c -k --sequesterRsrc --keepParent "$app" "$output"
