#!/usr/bin/env bash
set -euo pipefail
root="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/../.." && pwd -P)"
work="$(mktemp -d)"
trap 'rm -rf -- "$work"' EXIT
cp "$root/Makefile" "$work/"
cp -R "$root/src" "$root/tests" "$work/"
cd "$work"
make build/obj/checksum.o
test -f build/obj/checksum.o
rm -rf build/bin
make build/bin/test_checksum
./build/bin/test_checksum
