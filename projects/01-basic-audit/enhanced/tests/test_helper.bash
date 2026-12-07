# shellcheck shell=bash
# Shared helpers for the Bats suite.

# refute_found GREP_ARGS...
# Passes only when grep finds no match (exit status 1).
# Fails when grep matches (status 0) or fails itself (status > 1, e.g. a
# missing file).
#
# This is a function with explicit return codes because a negated command
# ("! cmd") in the middle of a test body does not fail the test under
# Bats 1.2.1 (verified experimentally).
refute_found() {
    local rc=0
    grep -q "$@" || rc=$?
    case "$rc" in
        0) printf 'unexpected match: grep %s\n' "$*" >&2; return 1 ;;
        1) return 0 ;;
        *) printf 'grep failed (status %s): grep %s\n' "$rc" "$*" >&2; return 1 ;;
    esac
}
