#!/usr/bin/env bash
# Runs a build command, and runs it again after a pause when it failed on a
# download. Maven Central and GitHub throttle the addresses GitHub's runners
# share: a release build got a 429 for the Flutter engine's files, and another
# a response that was not the sqlite3 library (2026-12-11). What a build has
# fetched stays on the machine, so a later try gets further.
#
#   scripts/retry_downloads.sh <command> [arguments]
#
# Any other failure ends the step at once, with the command's status.
set -u
tries="${RETRY_TRIES:-3}"
pause="${RETRY_PAUSE_SECONDS:-90}"
log="$(mktemp)"
trap 'rm -f "$log"' EXIT
for try in $(seq "$tries"); do
  "$@" 2>&1 | tee "$log"
  status="${PIPESTATUS[0]}"
  if [ "$status" -eq 0 ]; then exit 0; fi
  grep -qE 'status code 429|Too Many Requests|downloading artifacts from the network|Hash of downloaded file' "$log" || exit "$status"
  if [ "$try" -lt "$tries" ]; then
    echo "retry: try $try of $tries failed on a download, waiting ${pause}s"
    sleep "$pause"
  fi
done
exit "$status"
