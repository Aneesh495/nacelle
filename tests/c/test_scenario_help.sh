#!/bin/sh
set -eu
root=$(CDPATH= cd -- "$(dirname -- "$0")/../.." && pwd)
out=$(python3 "$root/tools/ground_station/scenario_runner.py" --help)
printf '%s\n' "$out" | grep -q "usage: scenario_runner.py" || {
  echo "scenario runner --help did not print usage" >&2
  exit 1
}
if printf '%s\n' "$out" | grep -q "initialized on UDP port"; then
  echo "scenario runner --help started the flight executive" >&2
  exit 1
fi
if python3 "$root/tools/ground_station/scenario_runner.py" --nope >/tmp/scenario-nope.out 2>/tmp/scenario-nope.err; then
  echo "scenario runner accepted an unknown argument" >&2
  exit 1
fi
echo "scenario runner help checks passed"
