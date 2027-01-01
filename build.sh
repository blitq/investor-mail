#!/bin/bash
set -euo pipefail

project_dir="$(cd -- "$(dirname -- "$0")" && pwd)"
app_path="${1:-$project_dir/build/Investor Mail.app}"
if [[ -e "$app_path" ]]; then
    printf 'Plik już istnieje: %s\n' "$app_path" >&2
    exit 1
fi

stage_dir="$(mktemp -d)"
trap 'rm -rf -- "$stage_dir"' EXIT
staged_app="$stage_dir/Investor Mail.app"
/usr/bin/osacompile -o "$staged_app" "$project_dir/InvestorMail.applescript"
/bin/cat "$project_dir/data/companies.tsv" "$project_dir/data/russell2000.tsv" > "$staged_app/Contents/Resources/companies.tsv"
/usr/bin/codesign --force --sign - "$staged_app"
/usr/bin/codesign --verify --deep --strict "$staged_app"
mkdir -p -- "$(dirname -- "$app_path")"
/bin/mv -n "$staged_app" "$app_path"
