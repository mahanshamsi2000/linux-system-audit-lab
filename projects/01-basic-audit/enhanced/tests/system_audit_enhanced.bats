
#!/usr/bin/env bats

# ==================================================
# Enhanced Linux System Audit - Automated Tests
# ==================================================

setup() {
    load test_helper
    SCRIPT="$(cd "$BATS_TEST_DIRNAME/.." && pwd)/system_audit_enhanced.sh"
    FIXTURE_DIR="$BATS_TEST_DIRNAME/fixtures"

    TEST_ROOT="$(mktemp -d)"

    INPUT_ROOT="$TEST_ROOT/input"
    OUTPUT_ROOT="$TEST_ROOT/output"

    AUDIT_DIR="$OUTPUT_ROOT/audit"
    ZIP_FILE="$OUTPUT_ROOT/MahanShamsi_linux__01_enhanced.zip"

    PASSWD_FILE="$INPUT_ROOT/passwd"
    GROUP_FILE="$INPUT_ROOT/group"
    HOSTS_FILE="$INPUT_ROOT/hosts"

    CONF_ROOT="$INPUT_ROOT/etc"
    LOG_ROOT="$INPUT_ROOT/var/log"

    mkdir -p "$CONF_ROOT/nested" "$LOG_ROOT"

    cp "$FIXTURE_DIR/passwd" "$PASSWD_FILE"
    cp "$FIXTURE_DIR/group" "$GROUP_FILE"
    cp "$FIXTURE_DIR/hosts" "$HOSTS_FILE"

    printf 'example configuration\n' > "$CONF_ROOT/nested/example.conf"
    printf 'not a configuration\n' > "$CONF_ROOT/example.txt"

    # Create 12 log files with different sizes.
    # This allows us to verify the top-10 selection.
    for i in {1..12}; do
        head -c "$((i * 16))" /dev/zero > "$LOG_ROOT/log-$i.log"
    done

    EXPECTED_CWD="$PWD"

    AUDIT_ENV=(
        "AUDIT_DIR=$AUDIT_DIR"
        "ZIP_FILE=$ZIP_FILE"
        "PASSWD_FILE=$PASSWD_FILE"
        "GROUP_FILE=$GROUP_FILE"
        "HOSTS_FILE=$HOSTS_FILE"
        "CONF_ROOT=$CONF_ROOT"
        "LOG_ROOT=$LOG_ROOT"
    )
}

teardown() {
    rm -rf -- "$TEST_ROOT"
}

# --------------------------------------------------
# Test 1: Successful Audit
# --------------------------------------------------

@test "successful audit generates all expected reports and ZIP" {
    run env "${AUDIT_ENV[@]}" "$SCRIPT"

    [ "$status" -eq 0 ]

    [ -f "$AUDIT_DIR/users.txt" ]
    [ -f "$AUDIT_DIR/bash_users.txt" ]
    [ -f "$AUDIT_DIR/shell_preview.txt" ]
    [ -f "$AUDIT_DIR/cwd.txt" ]
    [ -f "$AUDIT_DIR/sysinfo.txt" ]
    [ -f "$AUDIT_DIR/group_summary.txt" ]
    [ -f "$AUDIT_DIR/conf_files.txt" ]
    [ -f "$AUDIT_DIR/top_logs.txt" ]
    [ -f "$AUDIT_DIR/hosts.bak" ]
    [ -f "$AUDIT_DIR/hosts_perm.txt" ]
    [ -f "$AUDIT_DIR/notes.txt" ]
    [ -f "$AUDIT_DIR/warnings.log" ]
    [ -f "$ZIP_FILE" ]

    [ ! -s "$AUDIT_DIR/notes.txt" ]

    run unzip -tq "$ZIP_FILE"
    [ "$status" -eq 0 ]
}

# --------------------------------------------------
# Test 2: Username Extraction
# --------------------------------------------------

@test "username extraction returns all fixture users" {
    run env "${AUDIT_ENV[@]}" "$SCRIPT"

    [ "$status" -eq 0 ]

    grep -Fxq "root" "$AUDIT_DIR/users.txt"
    grep -Fxq "alice" "$AUDIT_DIR/users.txt"
    grep -Fxq "bob" "$AUDIT_DIR/users.txt"
    grep -Fxq "service" "$AUDIT_DIR/users.txt"
    grep -Fxq "charlie" "$AUDIT_DIR/users.txt"
    grep -Fxq "dana" "$AUDIT_DIR/users.txt"
}

# --------------------------------------------------
# Test 3: Bash Login Shell Filtering
# --------------------------------------------------

@test "bash user filtering selects only /bin/bash users" {
    run env "${AUDIT_ENV[@]}" "$SCRIPT"

    [ "$status" -eq 0 ]

    grep -Fxq "root" "$AUDIT_DIR/bash_users.txt"
    grep -Fxq "alice" "$AUDIT_DIR/bash_users.txt"
    grep -Fxq "charlie" "$AUDIT_DIR/bash_users.txt"

    refute_found -Fx "bob" "$AUDIT_DIR/bash_users.txt"
    refute_found -Fx "service" "$AUDIT_DIR/bash_users.txt"
    refute_found -Fx "dana" "$AUDIT_DIR/bash_users.txt"
}

# --------------------------------------------------
# Test 4: Non-destructive Shell Preview
# --------------------------------------------------

@test "shell preview replaces Bash only in the generated preview" {
    run env "${AUDIT_ENV[@]}" "$SCRIPT"

    [ "$status" -eq 0 ]

    grep -Fq 'alice:x:1000:1000:Alice:/home/alice:/usr/bin/zsh' \
        "$AUDIT_DIR/shell_preview.txt"

    grep -Fq 'charlie:x:1002:1002:Charlie:/home/charlie:/usr/bin/zsh' \
        "$AUDIT_DIR/shell_preview.txt"

    refute_found -F 'dana:' "$AUDIT_DIR/shell_preview.txt"

    # Original passwd fixture must remain unchanged.
    cmp -s "$PASSWD_FILE" "$FIXTURE_DIR/passwd"
}

# --------------------------------------------------
# Test 5: Execution Context
# --------------------------------------------------

@test "execution working directory is recorded correctly" {
    run env "${AUDIT_ENV[@]}" "$SCRIPT"

    [ "$status" -eq 0 ]

    [ "$(sed -n '3p' "$AUDIT_DIR/cwd.txt")" = "$EXPECTED_CWD" ]
}

# --------------------------------------------------
# Test 6: Group Summary
# --------------------------------------------------

@test "group summary contains the first three and last two lines" {
    run env "${AUDIT_ENV[@]}" "$SCRIPT"

    [ "$status" -eq 0 ]

    [ "$(sed -n '3p' "$AUDIT_DIR/group_summary.txt")" = "root:x:0:" ]
    [ "$(sed -n '4p' "$AUDIT_DIR/group_summary.txt")" = "daemon:x:1:" ]
    [ "$(sed -n '5p' "$AUDIT_DIR/group_summary.txt")" = "adm:x:4:syslog,alice" ]
    [ "$(sed -n '7p' "$AUDIT_DIR/group_summary.txt")" = "qa:x:1001:charlie" ]
    [ "$(sed -n '8p' "$AUDIT_DIR/group_summary.txt")" = "docker:x:998:alice" ]

    refute_found -Fx 'sudo:x:27:alice' "$AUDIT_DIR/group_summary.txt"
}

# --------------------------------------------------
# Test 7: Configuration File Discovery
# --------------------------------------------------

@test "configuration search finds conf files" {
    run env "${AUDIT_ENV[@]}" "$SCRIPT"

    [ "$status" -eq 0 ]

    grep -Fq "$CONF_ROOT/nested/example.conf" \
        "$AUDIT_DIR/conf_files.txt"

    refute_found -F "$CONF_ROOT/example.txt" \
        "$AUDIT_DIR/conf_files.txt"
}

# --------------------------------------------------
# Test 8: Top Ten Log Files
# --------------------------------------------------

@test "log discovery returns exactly ten largest files" {
    run env "${AUDIT_ENV[@]}" "$SCRIPT"

    [ "$status" -eq 0 ]

    local count

    count="$(awk 'NR > 1 && NF {n++} END {print n+0}' \
        "$AUDIT_DIR/top_logs.txt")"

    [ "$count" -eq 10 ]

    grep -Fq "$LOG_ROOT/log-12.log" "$AUDIT_DIR/top_logs.txt"

    run awk -F '\t' -v target="$LOG_ROOT/log-1.log" \
        '$2 == target {found=1} END {exit !found}' \
        "$AUDIT_DIR/top_logs.txt"
    [ "$status" -eq 1 ]
}

# --------------------------------------------------
# Test 9: Hosts Backup Permissions
# --------------------------------------------------

@test "hosts backup has exactly 600 permissions" {
    run env "${AUDIT_ENV[@]}" "$SCRIPT"

    [ "$status" -eq 0 ]

    [ "$(stat -c '%a' "$AUDIT_DIR/hosts.bak")" = "600" ]

    cmp -s "$HOSTS_FILE" "$AUDIT_DIR/hosts.bak"
}

# --------------------------------------------------
# Test 10: Previous Archive Protection
# --------------------------------------------------

@test "ZIP creation failure preserves previous archive and reports" {
    mkdir -p "$(dirname "$ZIP_FILE")"
    mkdir -p "$TEST_ROOT/old"

    printf 'previous archive marker\n' > "$TEST_ROOT/old/marker.txt"

    (
        cd "$TEST_ROOT/old"
        zip -q "$ZIP_FILE" marker.txt
    )

    STUB_DIR="$TEST_ROOT/stubs"
    mkdir -p "$STUB_DIR"

    cat > "$STUB_DIR/zip" <<'STUB'
#!/usr/bin/env bash
exit 73
STUB

    chmod +x "$STUB_DIR/zip"

    run env "PATH=$STUB_DIR:$PATH" "${AUDIT_ENV[@]}" "$SCRIPT"

    [ "$status" -ne 0 ]

    # Reports must remain available.
    [ -f "$AUDIT_DIR/users.txt" ]
    [ -f "$AUDIT_DIR/hosts.bak" ]

    # Previous archive must remain intact.
    run unzip -p "$ZIP_FILE" marker.txt

    [ "$status" -eq 0 ]
    [ "$output" = "previous archive marker" ]
}

# --------------------------------------------------
# Test 11: ZIP Integrity Failure
# --------------------------------------------------

@test "ZIP validation failure does not replace previous archive" {
    mkdir -p "$(dirname "$ZIP_FILE")"
    mkdir -p "$TEST_ROOT/old"

    printf 'previous archive marker\n' > "$TEST_ROOT/old/marker.txt"

    (
        cd "$TEST_ROOT/old"
        zip -q "$ZIP_FILE" marker.txt
    )

    STUB_DIR="$TEST_ROOT/stubs"
    mkdir -p "$STUB_DIR"

    cat > "$STUB_DIR/unzip" <<'STUB'
#!/usr/bin/env bash
exit 74
STUB

    chmod +x "$STUB_DIR/unzip"

    run env "PATH=$STUB_DIR:$PATH" "${AUDIT_ENV[@]}" "$SCRIPT"

    [ "$status" -ne 0 ]

    [ -f "$AUDIT_DIR/users.txt" ]

    run unzip -p "$ZIP_FILE" marker.txt

    [ "$status" -eq 0 ]
    [ "$output" = "previous archive marker" ]
}

# --------------------------------------------------
# Test 12: Dependency Validation
# --------------------------------------------------

@test "missing dependencies stop execution before audit creation" {
    EMPTY_PATH="$TEST_ROOT/empty-path"
    mkdir -p "$EMPTY_PATH"

    run env "PATH=$EMPTY_PATH" \
        "AUDIT_DIR=$AUDIT_DIR" \
        "ZIP_FILE=$ZIP_FILE" \
        /usr/bin/bash "$SCRIPT"

    [ "$status" -ne 0 ]

    [[ "$output" == *"Missing dependencies"* ]]

    [ ! -d "$AUDIT_DIR" ]
}


# --------------------------------------------------
# Test 13: Repeated Execution
# --------------------------------------------------

@test "repeated execution safely replaces the previous archive" {
    mkdir -p "$TEST_ROOT/old" "$(dirname "$ZIP_FILE")"

    printf 'old archive marker\n' > "$TEST_ROOT/old/marker.txt"

    (
        cd "$TEST_ROOT/old"
        zip -q "$ZIP_FILE" marker.txt
    )

    # First execution
    run env "${AUDIT_ENV[@]}" "$SCRIPT"
    [ "$status" -eq 0 ]

    # Second execution
    run env "${AUDIT_ENV[@]}" "$SCRIPT"
    [ "$status" -eq 0 ]

    # Verify that the new archive contains audit reports.
    run unzip -Z1 "$ZIP_FILE"

    [ "$status" -eq 0 ]
    [[ "$output" == *"audit/users.txt"* ]]
    [[ "$output" == *"audit/hosts.bak"* ]]

    # Old archive content must not remain.
    [[ "$output" != *"marker.txt"* ]]

    # No temporary archive directories should remain.
    [ -z "$(find "$OUTPUT_ROOT" -maxdepth 1 -type d \
        -name '.audit-zip.*' -print -quit)" ]
}

# --------------------------------------------------
# Test 14: Invalid Input Protection
# --------------------------------------------------

@test "invalid required input preserves the previous archive" {
    mkdir -p "$TEST_ROOT/old" "$(dirname "$ZIP_FILE")"

    printf 'previous valid archive\n' > "$TEST_ROOT/old/marker.txt"

    (
        cd "$TEST_ROOT/old"
        zip -q "$ZIP_FILE" marker.txt
    )

    run env "${AUDIT_ENV[@]}" \
        "PASSWD_FILE=$INPUT_ROOT/missing-passwd" \
        "$SCRIPT"

    [ "$status" -ne 0 ]

    # The previous archive must remain valid.
    run unzip -p "$ZIP_FILE" marker.txt

    [ "$status" -eq 0 ]
    [ "$output" = "previous valid archive" ]

    # Audit collection must not have started.
    [ ! -f "$AUDIT_DIR/users.txt" ]
}

# --------------------------------------------------
# Test 15: Filenames Containing Spaces
# --------------------------------------------------


@test "log discovery safely represents filenames with spaces, tabs, and newlines" {
    local space_log="$LOG_ROOT/access log with spaces.log"
    local tab_log="$LOG_ROOT/tab"$'\t'"name.log"
    local newline_log="$LOG_ROOT/newline"$'\n'"name.log"

    head -c 2048 /dev/zero > "$space_log"
    head -c 3072 /dev/zero > "$tab_log"
    head -c 4096 /dev/zero > "$newline_log"

    run env "${AUDIT_ENV[@]}" "$SCRIPT"

    [ "$status" -eq 0 ]

    local escaped_space
    local escaped_tab
    local escaped_newline

    printf -v escaped_space '%q' "$space_log"
    printf -v escaped_tab '%q' "$tab_log"
    printf -v escaped_newline '%q' "$newline_log"

    grep -Fq -- "$escaped_space" "$AUDIT_DIR/top_logs.txt"
    grep -Fq -- "$escaped_tab" "$AUDIT_DIR/top_logs.txt"
    grep -Fq -- "$escaped_newline" "$AUDIT_DIR/top_logs.txt"
}

# --------------------------------------------------
# Test 16: ZIP Output Path Protection
# --------------------------------------------------
@test "ZIP file cannot be created inside audit directory" {
    run env "${AUDIT_ENV[@]}" \
        "ZIP_FILE=$AUDIT_DIR/archive.zip" \
        "$SCRIPT"

    [ "$status" -ne 0 ]

    [[ "$output" == *"ZIP_FILE must be outside AUDIT_DIR"* ]]

    # The invalid configuration must be rejected
    # before the audit directory is created.
    [ ! -d "$AUDIT_DIR" ]
}


# --------------------------------------------------
# Test 17: Symbolic Link Path Protection
# --------------------------------------------------

@test "ZIP path through symbolic link into audit directory is rejected" {
    local real_audit="$TEST_ROOT/real-audit"
    local audit_alias="$TEST_ROOT/audit-alias"

    mkdir -p "$real_audit"
    ln -s "$real_audit" "$audit_alias"

    run env "${AUDIT_ENV[@]}" \
        "AUDIT_DIR=$real_audit" \
        "ZIP_FILE=$audit_alias/archive.zip" \
        "$SCRIPT"

    [ "$status" -ne 0 ]

    [[ "$output" == *"ZIP_FILE must be outside AUDIT_DIR"* ]]

    [ ! -f "$real_audit/users.txt" ]
}

# --------------------------------------------------
# Test 18: Audit Output Permissions
# --------------------------------------------------

@test "audit directory and generated files have restrictive permissions" {
    run env "${AUDIT_ENV[@]}" "$SCRIPT"

    [ "$status" -eq 0 ]

    [ "$(stat -c '%a' "$AUDIT_DIR")" = "700" ]
    [ "$(stat -c '%a' "$AUDIT_DIR/users.txt")" = "600" ]
    [ "$(stat -c '%a' "$AUDIT_DIR/hosts.bak")" = "600" ]
    [ "$(stat -c '%a' "$ZIP_FILE")" = "600" ]
}

# --------------------------------------------------
# Test 19: Existing File Permission Normalization
# --------------------------------------------------

@test "existing audit files are restricted to owner-only permissions" {
    mkdir -p "$AUDIT_DIR" "$(dirname "$ZIP_FILE")"

    # Simulate a report left by an older execution.
    printf 'previous report\n' > "$AUDIT_DIR/users.txt"
    chmod 664 "$AUDIT_DIR/users.txt"

    run env "${AUDIT_ENV[@]}" "$SCRIPT"

    [ "$status" -eq 0 ]

    [ "$(stat -c '%a' "$AUDIT_DIR/users.txt")" = "600" ]
}


# --------------------------------------------------
# Test 20: Concurrent Execution Protection
# --------------------------------------------------

@test "concurrent audit execution is rejected" {
    local stub_dir="$TEST_ROOT/stubs"
    local marker="$TEST_ROOT/find-started"
    local first_log="$TEST_ROOT/first.log"
    local first_pid
    local attempts

    mkdir -p "$stub_dir"

    # Slow down the first process so the second
    # process can attempt to acquire the same lock.
    cat > "$stub_dir/find" <<'STUB'
#!/usr/bin/env bash

: > "$TEST_MARKER"

/usr/bin/sleep 2

exec /usr/bin/find "$@"
STUB

    chmod +x "$stub_dir/find"

    # Start the first audit process.
    env "${AUDIT_ENV[@]}" \
        "PATH=$stub_dir:$PATH" \
        "TEST_MARKER=$marker" \
        "$SCRIPT" > "$first_log" 2>&1 &

    first_pid=$!

    # Wait until the first process reaches find.
    for ((attempts=0; attempts<100; attempts++)); do
        [[ -e "$marker" ]] && break
        sleep 0.05
    done

    if [[ ! -e "$marker" ]]; then
        wait "$first_pid" || true
        cat "$first_log"
        return 1
    fi

    # Start a second process using the same output paths.
    run env "${AUDIT_ENV[@]}" "$SCRIPT"

    [ "$status" -ne 0 ]

    [[ "$output" == *"Another audit process is already running"* ]]

    # The first process must complete successfully.
    if ! wait "$first_pid"; then
        cat "$first_log"
        return 1
    fi
}

