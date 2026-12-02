#!/usr/bin/env bash
# Scaffold a new HBNI form directory by copying an existing form.
#
# Usage: ./new-form.sh <new_form_dir> [base_form_dir]
#   base_form_dir defaults to "ogce".
#
# The new directory gets a copy of the base form's main.tex. The logo and the
# committee table are not copied: main.tex loads them from common/ via \commondir.
set -euo pipefail

cd "$(dirname "$0")"

usage() { echo "usage: $0 <new_form_dir> [base_form_dir]" >&2; exit 1; }

[[ $# -ge 1 && $# -le 2 ]] || usage
name="${1%/}"
base="${2:-ogce}"
base="${base%/}"

[[ "$name" =~ ^[A-Za-z0-9_-]+$ ]] || { echo "error: form name may only contain letters, digits, '_' and '-'" >&2; exit 1; }
[[ -e "$name" ]] && { echo "error: '$name' already exists" >&2; exit 1; }
[[ -f "$base/main.tex" ]] || { echo "error: base form '$base' has no main.tex" >&2; exit 1; }

mkdir "$name"

# Reset the header so it is obvious what still needs filling in.
revised="$(date +%m/%Y)"
awk -v name="$name" -v base="$base" -v revised="$revised" '
    /^% DESCRIPTION:/ { print; print "%   TODO: describe the " name " form (copied from " base ")."; skip = 1; next }
    skip && /^%   / { next }
    { skip = 0 }
    /^% LAST REVISED:/ { print "% LAST REVISED: " revised; next }
    { print }
' "$base/main.tex" > "$name/main.tex"

echo "Created $name/ from $base/."
echo "Next: edit $name/main.tex (header DESCRIPTION, title, body), then run: make $name"
