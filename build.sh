#!/bin/sh
# Vyron compiler build script — zero dependencies beyond a C compiler and libc/libm.
set -e
cd "$(dirname "$0")"

CC="${CC:-}"
if [ -z "$CC" ]; then
    for c in cc gcc clang; do
        if command -v "$c" >/dev/null 2>&1; then CC="$c"; break; fi
    done
fi
if [ -z "$CC" ]; then
    echo "error: no C compiler found (install gcc, clang or cc)" >&2
    exit 1
fi

# Embed the runtime into the compiler binary (used by the native backend).
python3 tools/embed_runtime.py

echo "building vyron with $CC..."
$CC -O2 -std=c11 -Wall -Wextra -Wno-unused-parameter \
    compiler/src/*.c -o vyron -lm

echo "ok — ./vyron"
./vyron version
