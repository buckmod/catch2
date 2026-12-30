#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
compiler=${1:-clang}
work=$(mktemp -d)
cleanup() {
    if [[ -d $work/app/buck-out ]]; then
        (cd "$work/app" && ./buck2 kill) || true
    fi
    rm -rf "$work"
}
trap cleanup EXIT

copier copy --trust --defaults --vcs-ref v0.7.2 gh:buckmod/buck2-cpp-starter "$work/app"
mkdir -p "$work/app"/{vendor/catch2,tests}
cp -R .buckconfig .buckconfig.d BUCK MODULE.bzl sources.bzl tests "$work/app/vendor/catch2/"
cp tests/consumer.BUCK "$work/app/tests/BUCK"
cp tests/*.cc "$work/app/tests/"

cd "$work/app"
./buckmod add buckmod/catch2 --dev --path vendor/catch2 --yes
./buck2 mod check
./buck2 uquery 'deps(//tests:catch2-static)' > "$work/graph"
if grep -q '//:catch2_main$' "$work/graph"; then
    echo "The custom runner pulled in a second main" >&2
    exit 1
fi
./buck2 uquery 'kind("^(cxx_test|sh_test|cxx_binary)$", catch2//:)' > "$work/targets"
if [[ -s $work/targets ]]; then
    echo "Upstream self-tests are visible in a consuming workspace" >&2
    exit 1
fi
./buck2 test //tests: -c "cxx.compiler=$compiler" -m no_symbols -j "${JOBS:-8}" --keep-going
