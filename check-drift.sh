#!/usr/bin/env bash
# Compares jbang-catalog.json with the one in Fornax's latest release.
# Exits 0 when they are the same, 1 when they differ, and 2 when it couldn't check.
set -uo pipefail
cd "$(dirname "$0")" || exit 2

repo=https://github.com/liberation-data/fornax
raw=https://raw.githubusercontent.com/liberation-data/fornax

couldnt() { echo "Couldn't check: $1. This says nothing about whether the catalog is current; run it again."; exit 2; }
fetch() { curl -sSfL --retry 3 --retry-all-errors --max-time 30 "$@"; }

released=$(mktemp) && ours=$(mktemp) && theirs=$(mktemp) || couldnt "no temporary files"
trap 'rm -f "$released" "$ours" "$theirs"' EXIT

# Where /releases/latest redirects to, so it needs no API and no token. A pre-release is never the latest.
url=$(fetch -o /dev/null -w '%{url_effective}' "$repo/releases/latest") || couldnt "GitHub didn't answer for the latest release"
[[ $url =~ /releases/tag/(v[0-9][0-9A-Za-z.+-]*)$ ]] || couldnt "no release tag in $url"
tag=${BASH_REMATCH[1]}

fetch -o "$released" "$raw/refs/tags/$tag/jbang-catalog.json" || couldnt "Fornax $tag's catalog didn't download"
object='if length == 1 and (.[0] | type) == "object" then .[0] else error("not one JSON object") end'
command -v jq > /dev/null && command -v diff > /dev/null || couldnt "it needs jq and diff"
jq -sS "$object" "$released" > "$theirs" 2> /dev/null || couldnt "Fornax $tag's catalog is not a JSON object"
[[ -f jbang-catalog.json ]] || { echo "jbang-catalog.json is missing."; exit 1; }
jq -sS "$object" jbang-catalog.json > "$ours"
case $? in
    0) ;;
    5) echo "jbang-catalog.json is not one JSON object."; exit 1 ;;
    *) couldnt "jq failed" ;;
esac

diff -u --label "Fornax $tag" "$theirs" --label "this repository" "$ours"
case $? in
    0) echo "The catalog is Fornax $tag's." ;;
    1)
        echo
        echo "The catalog is not the one in Fornax $tag, the latest release. Copy it from the tag:"
        echo "  curl -fLo jbang-catalog.json $raw/refs/tags/$tag/jbang-catalog.json"
        echo "If a release is under way (copied here, but not yet made the latest), it is ahead for now: run this again once it is."
        exit 1
        ;;
    *) couldnt "diff failed" ;;
esac
