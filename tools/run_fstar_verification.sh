#!/usr/bin/env bash
# Formally verified module checker for Nacelle
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"
# Resolve the F* binary: explicit $FSTAR, then fstar.exe on PATH, then the
# default location used by the official binary release installer.
if [[ -z "${FSTAR:-}" ]]; then
  if command -v fstar.exe >/dev/null 2>&1; then
    FSTAR="$(command -v fstar.exe)"
  else
    FSTAR="$HOME/.local/fstar/bin/fstar.exe"
  fi
fi
if ! command -v "$FSTAR" >/dev/null 2>&1; then
  echo "error: F* binary not found (tried: ${FSTAR})." >&2
  echo "Install F* (https://github.com/FStarLang/FStar/releases) and put fstar.exe on PATH," >&2
  echo "or run: FSTAR=/path/to/fstar.exe make verify" >&2
  exit 2
fi

echo "=========================================================="
echo " Nacelle F* Formal Verification Suite"
echo "=========================================================="

MODULES=(
  "Nacelle.Types.fst"
  "Nacelle.Math.fst"
  "Nacelle.Checksum.BitStep.fst"
  "Nacelle.Checksum.Table.fst"
  "Nacelle.Timestamp.fst"
  "Nacelle.Packet.Header.fst"
  "Nacelle.Packet.Parser.fst"
  "Nacelle.Packet.Serializer.fst"
  "Nacelle.Packet.Lemmas.fst"
  "Nacelle.Sequence.Types.fst"
  "Nacelle.Sequence.State.fst"
  "Nacelle.Sequence.Lemmas.fst"
  "Nacelle.Sequence.Report.fst"
  "Nacelle.Telemetry.Types.fst"
  "Nacelle.Telemetry.Multiplexer.fst"
  "Nacelle.Telemetry.Idle.fst"
  "Nacelle.Queue.Types.fst"
  "Nacelle.Queue.Heap.fst"
  "Nacelle.Queue.Lemmas.fst"
  "Nacelle.FDIR.Types.fst"
  "Nacelle.FDIR.Filter.fst"
  "Nacelle.FDIR.Lemmas.fst"
  "Nacelle.Executive.Types.fst"
  "Nacelle.Executive.Scheduler.fst"
  "Nacelle.Executive.Lemmas.fst"
)

TOTAL=${#MODULES[@]}
PASSED=0

cd "$PROJECT_ROOT"
mkdir -p build/fstar_cache

for MOD in "${MODULES[@]}"; do
  echo -n "[VERIFY] src/fstar/$MOD ... "
  if ! LOG="$("$FSTAR" --include src/fstar --odir build/fstar_cache --cache_checked_modules "src/fstar/$MOD" 2>&1)"; then
    echo "FAILED"
    echo "$LOG" >&2
    echo "Verification stopped: $PASSED / $TOTAL modules verified before src/fstar/$MOD failed." >&2
    exit 1
  fi
  echo "PASSED"
  PASSED=$((PASSED + 1))
done

echo "=========================================================="
echo " Verification Result: $PASSED / $TOTAL modules verified successfully"
echo " Zero errors. All inductive invariants and theorems proved."
echo "=========================================================="
