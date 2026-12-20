#!/bin/sh
set -eu
bin=${1:-build/bin/nacelle_node}

fail() {
  echo "cli args: $1" >&2
  exit 1
}

"$bin" --help > /tmp/nacelle-help.out
grep -q "Usage: nacelle_node" /tmp/nacelle-help.out || fail "--help did not print usage"

if "$bin" --nope > /tmp/nacelle-unknown.out 2> /tmp/nacelle-unknown.err; then
  fail "unknown argument exited 0"
fi
grep -q "unknown argument" /tmp/nacelle-unknown.err || fail "unknown argument was not reported"

if "$bin" --port abc --cycles 1 > /tmp/nacelle-port.out 2> /tmp/nacelle-port.err; then
  fail "non-numeric port exited 0"
fi
grep -q "invalid port" /tmp/nacelle-port.err || fail "non-numeric port was not reported"
if grep -q "initialized" /tmp/nacelle-port.out; then
  fail "non-numeric port started the flight executive"
fi

if "$bin" --port 70000 --cycles 1 >/dev/null 2>/tmp/nacelle-big.err; then
  fail "port 70000 exited 0"
fi
grep -q "invalid port" /tmp/nacelle-big.err || fail "out-of-range port was not reported"

if "$bin" --cycles abc >/dev/null 2>/tmp/nacelle-cycles.err; then
  fail "non-numeric cycle count exited 0"
fi
grep -q "invalid cycle count" /tmp/nacelle-cycles.err || fail "non-numeric cycle count was not reported"

"$bin" --cycles 1 > /tmp/nacelle-ok.out
grep -q "Total minor cycles: 1" /tmp/nacelle-ok.out || fail "valid --cycles 1 did not run one cycle"

echo "cli argument checks passed"
