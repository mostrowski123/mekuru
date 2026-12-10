#!/usr/bin/env bash
# Runs one share of the unit tests: every <total>th test file, starting with
# file <shard> (0 is the first share).
#
#   scripts/unit_test_shard.sh <shard> <total> [flutter test arguments]
#
# The files are split, not the tests: `flutter test --total-shards` loads
# every file in every shard and runs a slice of each file's tests, and loading
# is most of the time.
set -eu
shard="$1"
total="$2"
shift 2
files=()
while IFS= read -r file; do files+=("$file"); done < <(
  find test -name '*_test.dart' | LC_ALL=C sort |
    awk -v shard="$shard" -v total="$total" 'NR % total == shard'
)
# With no files, `flutter test` would run the whole suite.
if [ "${#files[@]}" -eq 0 ]; then
  echo "no test files in share $shard of $total" >&2
  exit 1
fi
exec flutter test "$@" "${files[@]}"
