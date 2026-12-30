#!/usr/bin/env bash
# Runs each of the documentation's examples, on macOS and Linux, and checks that it prints what its
# `// Prints: ` comments say, in order.
#
# Usage: scripts/check-docs.sh
#
# SCRATCH_PATH picks where they're built, in place of .build.
set -euo pipefail
cd "$(dirname "$0")/.."

scratch=${SCRATCH_PATH:-.build}
swift build --scratch-path "$scratch"
programs=$(swift build --scratch-path "$scratch" --show-bin-path)

failed=0
for snippet in Snippets/*.swift; do
    name=$(basename "$snippet" .swift)
    if ! printed=$("$programs/$name"); then
        echo "error: $snippet doesn't run" >&2
        failed=1
        continue
    fi
    expected=$(sed -n 's|.*// Prints: ||p' "$snippet")
    if ! diff <(echo "$expected") <(echo "$printed") >&2; then
        echo "error: $snippet doesn't print what it says (< says, > prints)" >&2
        failed=1
    fi
done
[[ $failed == 0 ]] || exit 1
echo "Every example runs, and prints what it says."
