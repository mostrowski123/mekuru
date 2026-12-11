#!/usr/bin/env bash
# Deletes every Actions cache on main that a newer cache of its kind has
# replaced. GitHub keeps a replaced cache for a week, and the repository's
# caches fill nearly all of its 10 GB: the old copy of a large one pushes
# out caches still in use.
#
#   scripts/prune_caches.sh           delete
#   scripts/prune_caches.sh --dry-run only say what would go
#
# A cache's kind is its key up to the first part with a digit in it (a
# version or a hash): "gradle", "flutter-linux-stable", "release-modules".
set -euo pipefail
dry="${1:-}"
gh cache list --ref refs/heads/main --limit 1000 --sort created_at --order desc \
  --json id,key --jq '.[] | "\(.id)\t\(.key)"' |
  awk -F'\t' '{ kind = $2; sub(/-[^-]*[0-9].*$/, "", kind); if (seen[kind]++) print }' |
  while IFS=$'\t' read -r id key; do
    echo "replaced: $key"
    if [ "$dry" != --dry-run ]; then gh cache delete "$id"; fi
  done
