#!/usr/bin/env bash
# Runs integration tests on an iOS simulator or an Android emulator.
#
#   scripts/run_integration_tests.sh <device id> integration_test/a_test.dart ... [-- integration_test/b_test.dart ...]
#   IT_SHARD=2/3 scripts/run_integration_tests.sh <device id> <the same full lists>
#
# Every `flutter test` run rebuilds the app (one to fifteen minutes on a CI
# runner): Flutter writes each run's entry point to a new temporary file, so no
# build is reused. The files before "--" run together from one generated entry point
# that imports them all, each in a group named after its file: one build for
# all of them. The files after it run one at a time, each with its own build
# and a fresh app process: one that boots the real app (`app.main()`: Firebase,
# Sentry and the database, set up once per process), or opens the EPUB reader
# (after another reader test in the same process its WebView misbehaved), or
# hasn't been checked to run beside the others. Without "--", every file runs
# on its own.
#
# For an iOS simulator the app is built once instead: its entry point imports
# every file of the shard, and `flutter drive` starts that one build once for
# the files before "--" and once for each file after it, so every run still
# gets a fresh app process. The app reads the names of a run's
# files from a file the script writes first: a simulator sees the Mac's disk,
# and dart:io has no environment variables on iOS. The driver
# (test_driver/integration_test.dart) prints the app's output and gives the
# verdict. The simulator boots after the build, so the two never share the
# machine: a simulator that has just booted keeps a CI runner busy for
# minutes (a load average of 170 to 455, 2026-12-11).
#
# A watchdog stops a run that prints nothing for 15 minutes after its build: a
# failing integration test can leave the run hanging forever instead of
# exiting non-zero. A build that never finishes is left to
# the CI job's own time limit. On a simulator, a start that prints nothing is
# stopped after 5 minutes, but the first file's after 15: the simulator has just
# booted, and that start takes 4 to 8 minutes on a CI runner. A later one took
# 126 seconds at most (208 starts, 2026-12-12).
#
# Each `flutter test` run also writes a JSON report to
# build/integration_results/.
set -u
device="$1"
shift
quiet_limit="${IT_TIMEOUT_SECONDS:-900}"
# How long a start may print nothing; shorter on a simulator after the first run.
start_limit="$quiet_limit"
# IT_SHARD="2/3" runs every third file of each list starting with the
# second, so CI can spread the lists over parallel jobs.
shard="${IT_SHARD:-1/1}"
# Set for an iOS simulator: simctl lists the device under this id.
simulator=
if command -v xcrun > /dev/null && xcrun simctl list devices | grep -qF "($device)"; then
  simulator=1
fi
log="$(mktemp)"
selection="$(mktemp)"
combined=integration_test/_shard_test.dart
trap 'rm -f "$combined" "$selection"' EXIT
mkdir -p build/integration_results
failed=()

# Runs the entry point $1, which holds the test files that follow it; a run
# whose app never connects is tried once more.
run() {
  local target="$1" label cmd pid watchdog status attempt
  shift
  label="$*"
  if [ -n "$simulator" ]; then
    printf '%s' "${*##*/}" > "$selection"
    cmd=(flutter drive
      --use-application-binary build/ios/iphonesimulator/Runner.app
      --driver test_driver/integration_test.dart -d "$device" --no-pub)
  else
    cmd=(flutter test "$target" -d "$device" --no-pub
      --dart-define=FORCE_DEBUG_APP_CHECK_PROVIDER=true -r expanded
      --file-reporter "json:build/integration_results/$(basename "$target" .dart).json")
  fi
  echo "::group::$label"
  for attempt in 1 2; do
    : > "$log" # no finished build left over from the previous run
    "${cmd[@]}" > >(tee "$log") 2>&1 &
    pid=$!
    (
      # Stood down (TERM's default action) when the run ends first.
      # iOS prints "Xcode build done", Android "✓ Built build/app/outputs/..."
      # (with backslashes on Windows). A simulator run builds nothing.
      if [ -z "$simulator" ]; then
        until grep -qE 'Xcode build done|Built build[/\\]' "$log"; do sleep 5; done
      fi
      local last quiet=0 size limit="$start_limit"
      last=$(wc -c < "$log" | tr -d ' ')
      while [ "$quiet" -lt "$limit" ]; do
        sleep 10
        size=$(wc -c < "$log" | tr -d ' ')
        if [ "$size" -eq "$last" ]; then
          quiet=$((quiet + 10))
        else
          quiet=0
          last=$size
          limit="$quiet_limit"
        fi
      done
      echo "watchdog: $label printed nothing for ${limit}s, stopping it"
      : > "$log.stopped"
      pkill -P "$pid"
      kill "$pid"
    ) &
    watchdog=$!
    wait "$pid"
    status=$?
    kill "$watchdog" 2>/dev/null
    wait "$watchdog" 2>/dev/null
    # A run the watchdog stopped has failed, whatever it exits with: a
    # stopped `flutter drive` exits 0.
    if [ -e "$log.stopped" ]; then
      rm -f "$log.stopped"
      status=1
    fi
    # Sometimes the simulator never gives Flutter a debug connection: the app is
    # built, no test starts, and the run sits until the watchdog. Or simctl
    # itself crashes while Flutter looks for the simulator, and Flutter finds
    # no device. Neither says anything about the test, so try once more.
    if [ "$status" -eq 0 ] || [ "$attempt" -eq 2 ]; then break; fi
    sleep 1 # let tee finish writing the log
    grep -qE "Error waiting for a debug connection|No supported devices found with name or id" "$log" || break
    echo "retry: the app never started for $label"
  done
  if [ -n "$simulator" ]; then start_limit=$((quiet_limit / 3)); fi
  echo "::endgroup::"
  if [ "$status" -eq 0 ]; then echo "PASS $label"; else echo "FAIL $label ($status)"; failed+=("$label"); fi
}

# Without "--", every file is in the second list.
case " $* " in *" -- "*) list=shared ;; *) list=own ;; esac
shared=()
own=()
index=0
for test in "$@"; do
  if [ "$test" = "--" ]; then list=own; index=0; continue; fi
  index=$((index + 1))
  if [ $(((index - 1) % ${shard#*/})) -ne $((${shard%/*} - 1)) ]; then continue; fi
  if [ "$list" = shared ]; then shared+=("$test"); else own+=("$test"); fi
done

# Writes the entry point for the files given, each in a group named after its
# file. A simulator's entry point runs only the files $selection names.
write_entry_point() {
  local files=("$@") i
  {
    echo "// Generated by scripts/run_integration_tests.sh; not checked in."
    echo "import 'package:flutter_test/flutter_test.dart';"
    if [ -n "$simulator" ]; then
      echo "import 'dart:io';"
      echo "import 'package:integration_test/integration_test.dart';"
    fi
    for i in "${!files[@]}"; do echo "import '$(basename "${files[$i]}")' as t$i;"; done
    echo "void main() {"
    if [ -z "$simulator" ]; then
      for i in "${!files[@]}"; do echo "  group('$(basename "${files[$i]}")', t$i.main);"; done
    else
      echo "  final files = <String, void Function()>{"
      for i in "${!files[@]}"; do echo "    '$(basename "${files[$i]}")': t$i.main,"; done
      echo "  };"
      echo "  const selection = r'$selection';"
      cat <<'EOF'
  // A name that is not in the build, or a list that is not there, fails the
  // run through the driver instead of leaving it waiting for an app with no
  // tests.
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  final names = File(selection).existsSync()
      ? File(selection).readAsStringSync().split(' ')
      : ['(nothing: the file is missing)'];
  for (final name in names) {
    group(
      name,
      files[name] ??
          () => testWidgets('is in this build', (_) async {
            fail('$selection names $name, which this build does not hold');
          }),
    );
  }
EOF
    fi
    echo "}"
  } > "$combined"
}

# ${a[@]+...}: an empty array is "unbound" to set -u in macOS's bash 3.2.
if [ -n "$simulator" ] && [ $((${#shared[@]} + ${#own[@]})) -gt 0 ]; then
  write_entry_point ${shared[@]+"${shared[@]}"} ${own[@]+"${own[@]}"}
  flutter build ios --debug --simulator --no-pub --target "$combined" \
    --dart-define=FORCE_DEBUG_APP_CHECK_PROVIDER=true || exit 1
  xcrun simctl bootstatus "$device" -b || exit 1
elif [ "${#shared[@]}" -gt 0 ]; then
  write_entry_point "${shared[@]}"
fi
if [ "${#shared[@]}" -gt 0 ]; then run "$combined" "${shared[@]}"; fi
for test in ${own[@]+"${own[@]}"}; do run "$test" "$test"; done

if [ "${#failed[@]}" -gt 0 ]; then
  printf 'failed: %s\n' "${failed[@]}"
  exit 1
fi
