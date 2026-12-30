#!/usr/bin/env bash
# Checks what the documentation shows, on macOS and Linux:
#
# - runs each example, and checks that it prints what its `// Prints: ` comments say, in order
# - follows the tutorial as a reader would, and checks that each run says what the page shows
# - checks that the finished program is the one in Example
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

fail() {
    echo "error: $*" >&2
    exit 1
}

root=$PWD
tutorials=$root/Sources/SwiftCST/SwiftCST.docc/Tutorials
mkdir -p "$scratch"
reader=$(cd "$scratch" && pwd)/tutorial
github='.package(url: "https://github.com/tonytins/swift-cst", from: "0.4.1")'
grep -qF "$github" "$tutorials/Code/show-02-package.swift" || fail "the tutorial doesn't ask for SwiftCST as expected"

# Everything but what's been built, which is kept to save time.
mkdir -p "$reader"
rm -rf "$reader/PostOffice"
cd "$reader"

# Builds the reader's program as it is now, against this checkout instead of the one on GitHub. Does
# nothing if only the text has changed.
program=
build() {
    if [[ -n $program ]] && diff -r Sources "$reader/checkout/Sources" >/dev/null; then return; fi

    mkdir -p "$reader/checkout"
    rm -rf "$reader/checkout/Sources"
    cp -R Sources "$reader/checkout/Sources"
    if [[ -z $program ]]; then
        local manifest
        manifest=$(<Package.swift)
        echo "${manifest/"$github"/.package(name: \"swift-cst\", path: \"$root\")}" >"$reader/checkout/Package.swift"
        program=$(swift build --package-path "$reader/checkout" --show-bin-path)/PostOffice
    fi
    swift build --package-path "$reader/checkout" >"$reader/build.log" 2>&1 ||
        { grep 'error: ' "$reader/build.log" >&2; fail "$file: the program doesn't build"; }
}

# Types the commands in a listing, and compares what `swift run` prints with the lines after it.
follow() {
    local line expected="" printed="" words
    while IFS= read -r line; do
        case $line in
        '$ swift run'*)
            build
            read -ra words <<<"${line#'$ swift run'}"
            printed+=$("$program" ${words[@]+"${words[@]:1}"} 2>&1)$'\n' || fail "$file: the program doesn't run"
            ;;
        '$ '*) eval "${line#'$ '}" ;;
        *) expected+=$line$'\n' ;;
        esac
    done <"$tutorials/Code/$file"
    diff <(printf %s "$expected") <(printf %s "$printed") >&2 ||
        fail "$file: the program doesn't say what the page shows (< shown, > said)"
}

used=" "
order=$(sed -n 's/.*@TutorialReference(tutorial: "doc:\(.*\)").*/\1/p' "$tutorials/SwiftCST.tutorial")
[[ -n $order ]] || fail "SwiftCST.tutorial lists no tutorials"
for tutorial in $order; do
    while IFS='|' read -r -u 3 name file; do
        [[ -f $tutorials/Code/$file ]] || fail "$tutorial shows $file, which isn't in Code"
        used+="$file "
        if [[ $name == Terminal ]]; then
            follow
        else
            cp "$tutorials/Code/$file" "$name"
        fi
    done 3< <(sed -n 's/.*@Code(name: "\([^"]*\)", file: "\([^"]*\)".*/\1|\2/p' "$tutorials/$tutorial.tutorial")
done
for path in "$tutorials"/Code/*; do
    [[ $used == *" ${path##*/} "* ]] || fail "no step shows ${path##*/}"
done
echo "The tutorial works, and says what its pages show."

for folder in Sources Text; do
    diff -r "$folder" "$root/Example/$folder" || fail "Example isn't the program the tutorial finishes with"
done
manifest=$(<Package.swift)
diff <(echo "${manifest/"$github"/.package(name: \"swift-cst\", path: \"..\")}") "$root/Example/Package.swift" ||
    fail "Example's Package.swift isn't the tutorial's"
echo "Example is the finished program."
