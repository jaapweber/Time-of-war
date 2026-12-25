#!/usr/bin/env bash
# Publishes docs/backlog/*.md as GitHub issues. Titles that already exist (open
# or closed) are skipped, so it is safe to run again.
# Usage: tool/publish_backlog.sh [--dry-run]
set -euo pipefail
cd "$(dirname "$0")/.."

dry_run=false
[[ "${1:-}" == "--dry-run" ]] && dry_run=true

existing=""
if ! $dry_run; then
  gh auth status >/dev/null
  existing=$(gh issue list --state all --limit 1000 --json title --jq '.[].title' | tr -d '\r')
  labels=$(gh label list --limit 200 --json name --jq '.[].name' | tr -d '\r')
  for label in bug enhancement documentation needs-triage needs-info ready-for-agent ready-for-human wontfix; do
    grep -qxF -- "$label" <<<"$labels" || gh label create "$label"
  done
fi

for file in docs/backlog/[0-9]*.md; do
  title=$(sed -n '1s/^# //p' "$file" | tr -d '\r')
  labels=$(sed -n '3s/^Labels: //p' "$file" | tr -d '\r' | sed 's/, /,/g')
  if [[ -z "$title" || -z "$labels" ]]; then
    echo "Invalid header: $file" >&2
    exit 1
  fi
  if grep -qxF -- "$title" <<<"$existing"; then
    echo "skip    $title"
  elif $dry_run; then
    echo "would create  [$labels] $title"
  else
    tail -n +5 "$file" | gh issue create --title "$title" --label "$labels" --body-file -
  fi
done
