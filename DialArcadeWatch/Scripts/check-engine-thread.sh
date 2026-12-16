#!/bin/sh
set -eu
project_directory=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
test_binary=$(mktemp "${TMPDIR:-/tmp}/dialarcade-thread.XXXXXX")
trap 'rm -f "$test_binary"' EXIT HUP INT TERM
quickjs_directory="$project_directory/Vendor/QuickJS"
engine_directory="$project_directory/DialArcade/Engine"
clang -O1 -DCONFIG_VERSION='"2026-06-04"' -D_GNU_SOURCE \
  -I"$quickjs_directory" -I"$engine_directory" \
  "$project_directory/Scripts/engine-thread-check.c" "$engine_directory/DialEngine.c" \
  "$quickjs_directory/quickjs.c" "$quickjs_directory/libregexp.c" \
  "$quickjs_directory/libunicode.c" "$quickjs_directory/cutils.c" \
  "$quickjs_directory/dtoa.c" -o "$test_binary"
"$test_binary"
