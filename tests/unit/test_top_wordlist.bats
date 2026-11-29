#!/usr/bin/env bats

setup() {
    local project_root
    project_root="$(cd "$(dirname "$BATS_TEST_FILENAME")/../.." && pwd)"
    TEST_DIR="$(mktemp -d)"
    export SCRIPTPATH="$project_root"
    export bred='' bblue='' bgreen='' byellow='' yellow='' reset=''
    # shellcheck source=/dev/null
    source "$project_root/reconftw.sh" --source-only

    SRC="${TEST_DIR}/ranked.txt"
    DEST="${TEST_DIR}/top.txt"
    seq 1 50 | sed 's/^/sub/' >"$SRC"
}

teardown() {
    rm -rf "$TEST_DIR"
}

@test "ensure_top_wordlist creates dest from the head of the source" {
    run ensure_top_wordlist "$DEST" "$SRC" 10
    [ "$status" -eq 0 ]
    [ "$(wc -l <"$DEST" | tr -d ' ')" -eq 10 ]
    [ "$(head -n1 "$DEST")" = "sub1" ]
    [ "$(tail -n1 "$DEST")" = "sub10" ]
}

@test "ensure_top_wordlist never overwrites an existing (custom) list" {
    printf "custom\n" >"$DEST"
    run ensure_top_wordlist "$DEST" "$SRC" 10
    [ "$status" -eq 0 ]
    [ "$(cat "$DEST")" = "custom" ]
}

@test "ensure_top_wordlist fails without a source and leaves no file" {
    run ensure_top_wordlist "$DEST" "${TEST_DIR}/missing.txt" 10
    [ "$status" -ne 0 ]
    [ ! -e "$DEST" ]
}

@test "ensure_top_wordlist rejects a non-numeric count" {
    run ensure_top_wordlist "$DEST" "$SRC" "abc"
    [ "$status" -ne 0 ]
    [ ! -e "$DEST" ]
}

@test "default config points subs_wordlist at the derived top list" {
    # shellcheck source=/dev/null
    source "$SCRIPTPATH/reconftw.cfg" 2>/dev/null || true
    [[ "$subs_wordlist" == */subdomains_top.txt ]]
    [[ "$SUBS_WORDLIST_TOP" =~ ^[0-9]+$ ]]
}
