#!/bin/sh
# Print the example directories changed since BASE, one per line; all of them when record.py or a story changed.
# Usage: sh .github/scripts/changed.sh BASE
# Not in scripts/: record.py and the docs recording check count every top-level directory without a dot as an example.
set -eu
cd "$(dirname "$0")"
cd "$(git rev-parse --show-toplevel)"
# Assigned, not piped, so a bad BASE fails the script instead of printing an empty list.
changed=$(git diff --name-only --no-renames "${1:?usage: changed.sh BASE}...HEAD")
if printf '%s\n' "$changed" | grep -qE '^(record\.py$|stories/)'; then
    names=$(ls)
else
    names=$(printf '%s\n' "$changed" | cut -d/ -f1 | sort -u)
fi
printf '%s\n' "$names" | while IFS= read -r d; do
    case $d in stories | .* | _*) continue ;; esac
    if [ -d "$d" ]; then printf '%s\n' "$d"; fi
done
