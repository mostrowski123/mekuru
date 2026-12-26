#!/usr/bin/env bash
# Re-runs the jobs of a workflow run that never started because GitHub had no
# machine for them. It cancels such a job after 15 minutes in the queue, which
# happens often to Mac jobs (actions/runner-images#15291).
#
#   scripts/retry_unstarted_jobs.sh <run id> <attempt>            re-run them
#   scripts/retry_unstarted_jobs.sh <run id> <attempt> --dry-run  only say so
#
# If any job stopped for another reason it re-runs nothing: a failed test stays
# failed.
set -euo pipefail
run="$1"
attempt="$2"
dry="${3:-}"
max_attempts=10

# Re-running a run that a newer push replaced would cancel the newer one.
# Skipped runs don't count: release-ios.yml has one for every test run that did
# not pass.
read -r workflow branch number < <(gh run view "$run" \
  --json workflowDatabaseId,headBranch,number \
  --jq '"\(.workflowDatabaseId) \(.headBranch) \(.number)"')
newer=$(gh run list --workflow "$workflow" --branch "$branch" --json number,conclusion \
  --jq "[.[] | select(.number > $number and .conclusion != \"skipped\")] | length")
if [ "$newer" -gt 0 ]; then
  echo "Not re-running: a newer run has replaced this one."
  exit
fi

jobs=$(gh api --paginate "repos/{owner}/{repo}/actions/runs/$run/attempts/$attempt/jobs" \
  --jq '.jobs[] | select(.conclusion != "success" and .conclusion != "skipped") | "\(.id)\t\(.runner_id)\t\(.name)"')
if [ -z "$jobs" ]; then
  echo "Every job finished."
  exit
fi
while IFS=$'\t' read -r id runner name; do
  reason=$(gh api "repos/{owner}/{repo}/check-runs/$id/annotations" --jq '.[].message')
  if [[ "$reason" == *"not acquired by Runner"* ]]; then
    echo "Never got a machine: $name"
  elif [ "$runner" = 0 ] && [ -n "$reason" ]; then
    # Someone cancelling a queued job leaves no reason, so this is a new one.
    echo "::error::$name never started. Is this GitHub's new wording for having no machine? ${reason//$'\n'/ }"
    exit 1
  else
    echo "Not re-running: $name stopped for another reason."
    exit
  fi
done <<< "$jobs"

if [ "$attempt" -ge "$max_attempts" ]; then
  echo "::error::No machine after $attempt attempts. To try again: gh run rerun $run --failed"
  exit 1
fi
echo "Starting attempt $((attempt + 1))."
if [ "$dry" != --dry-run ]; then gh run rerun "$run" --failed; fi
