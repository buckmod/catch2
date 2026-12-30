#!/usr/bin/env bash
set -euo pipefail
source_dir=$1
config=$2
self=$3
shift 3
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
ulimit -c 0
export PYTHONDONTWRITEBYTECODE=1

# Approval tests save mismatches beside their baselines. Keep the archive immutable.
cp -R "$source_dir" "$work/source"
chmod u+w "$work/source/tests/SelfTest/Baselines"

# Keep CTest's output checks, expected failures and Python drivers. Buck2
# supplies every executable that the upstream test definitions invoke.
cmake -S "$work/source" -B "$work/build" -G Ninja \
    -DCATCH_DEVELOPMENT_BUILD=ON -DCATCH_BUILD_EXTRA_TESTS=ON \
    -DCATCH_ENABLE_WERROR=OFF > "$work/configure.log" || { cat "$work/configure.log"; exit 1; }
cmp "$config" "$work/build/generated-includes/catch2/catch_user_config.hpp"
ln -s "$(realpath "$self")" "$work/build/tests/SelfTest"
for binary in "$@"; do
    ln -s "$(realpath "$binary")" "$work/build/tests/ExtraTests/$(basename "$binary")"
done
ctest --test-dir "$work/build" --no-tests=error --output-on-failure
