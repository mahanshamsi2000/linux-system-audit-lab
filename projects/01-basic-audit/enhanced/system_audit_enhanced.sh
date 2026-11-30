#!/usr/bin/env bash
# Enhanced Linux System Audit
# Independent engineering version of the bootcamp assignment.

set -u
set -o pipefail
# Restrict permissions of newly created files.
umask 077
# --------------------------------------------------
# 1. Configuration
# --------------------------------------------------

# Capture the working directory before any directory changes.
RUN_DIR="$(pwd)"

# Output paths. These can be overridden for automated tests.
AUDIT_DIR="${AUDIT_DIR:-$HOME/exam_results/audit-enhanced}"
ZIP_FILE="${ZIP_FILE:-$HOME/exam_results/MahanShamsi_linux__01_enhanced.zip}"

# Input paths. Overridable to support isolated test fixtures.
PASSWD_FILE="${PASSWD_FILE:-/etc/passwd}"
GROUP_FILE="${GROUP_FILE:-/etc/group}"
HOSTS_FILE="${HOSTS_FILE:-/etc/hosts}"
CONF_ROOT="${CONF_ROOT:-/etc}"
LOG_ROOT="${LOG_ROOT:-/var/log}"

LOCK_FILE=""
LOCK_FD=""
WARNINGS_FILE=""
ZIP_TMP_DIR=""
TEMP_FILES=()

# --------------------------------------------------
# 2. Logging
# --------------------------------------------------

log_info() {
    printf '[INFO] %s\n' "$1"
}

log_warn() {
    local message="$1"

    printf '[WARN] %s\n' "$message" >&2

    if [[ -n "$WARNINGS_FILE" ]]; then
        printf '[%s] %s\n' \
            "$(date '+%Y-%m-%d %H:%M:%S')" \
            "$message" >> "$WARNINGS_FILE"
    fi
}

log_error() {
    printf '[ERROR] %s\n' "$1" >&2
}

# --------------------------------------------------
# 3. Temporary File Management
# --------------------------------------------------

cleanup_temporary_files() {
    local temporary_file

    for temporary_file in "${TEMP_FILES[@]}"; do
        if [[ -f "$temporary_file" ]]; then
            rm -f -- "$temporary_file"
        fi
    done

    if [[ -n "$ZIP_TMP_DIR" && -d "$ZIP_TMP_DIR" ]]; then
        rm -rf -- "$ZIP_TMP_DIR"
    fi
    # Release the lock when the script exits.
    if [[ -n "$LOCK_FD" ]]; then
        exec {LOCK_FD}>&-
        LOCK_FD=""
    fi
}

trap cleanup_temporary_files EXIT

# --------------------------------------------------
# 4. Dependency Validation
# --------------------------------------------------

require_commands() {
    local command_name

    local -a required_commands=(
        awk
        sed
        find
        sort
        head
        tail
        cp
        chmod
        ls
        uname
        arch
        zip
        unzip
        mktemp
        mv
        dirname
        basename
        mkdir
        rm
        date
        flock
        realpath
        cat
    )

    local -a missing_commands=()

    for command_name in "${required_commands[@]}"; do
        if ! command -v "$command_name" >/dev/null 2>&1; then
            missing_commands+=("$command_name")
        fi
    done

    if ((${#missing_commands[@]} > 0)); then
        log_error "Missing dependencies: ${missing_commands[*]}"
        return 1
    fi

    return 0
}

# --------------------------------------------------
# 5. Output Directory Preparation
# --------------------------------------------------


setup_output() {
    local zip_parent
    local zip_name
    local canonical_audit
    local canonical_home
    local canonical_zip_parent
    local canonical_zip

    if [[ -z "$AUDIT_DIR" || "$AUDIT_DIR" == "/" || "$AUDIT_DIR" == "$HOME" ]]; then
        log_error "AUDIT_DIR cannot be empty, root, or home directory."
        return 1
    fi

    if [[ -z "$ZIP_FILE" || "$ZIP_FILE" == "/" ]]; then
        log_error "ZIP_FILE must be a valid file path."
        return 1
    fi

    # Fast lexical check.
    case "$ZIP_FILE" in
        "$AUDIT_DIR"|"$AUDIT_DIR"/*)
            log_error "ZIP_FILE must be outside AUDIT_DIR."
            return 1
            ;;
    esac

    zip_parent="$(dirname -- "$ZIP_FILE")" || return 1
    zip_name="$(basename -- "$ZIP_FILE")" || return 1

    if ! mkdir -p -- "$AUDIT_DIR" "$zip_parent"; then
        log_error "Could not create output directories."
        return 1
    fi

    # Resolve actual directory paths.
    canonical_audit="$(realpath -e -- "$AUDIT_DIR")" || return 1
    canonical_home="$(realpath -e -- "$HOME")" || return 1
    canonical_zip_parent="$(realpath -e -- "$zip_parent")" || return 1

    if [[ "$canonical_audit" == "/" || "$canonical_audit" == "$canonical_home" ]]; then
        log_error "AUDIT_DIR resolves to a protected directory."
        return 1
    fi

    canonical_zip="$canonical_zip_parent/$zip_name"

    # Check again using canonical paths.
    case "$canonical_zip" in
        "$canonical_audit"|"$canonical_audit"/*)
            log_error "ZIP_FILE must be outside AUDIT_DIR."
            return 1
            ;;
    esac

    # Do not silently replace a directory or symbolic link.
    if [[ -d "$canonical_zip" || -L "$canonical_zip" ]]; then
        log_error "ZIP_FILE cannot be an existing directory or symbolic link."
        return 1
    fi

    # Use canonical paths for all subsequent operations.
    AUDIT_DIR="$canonical_audit"
    ZIP_FILE="$canonical_zip"
    # Acquire an exclusive lock before modifying audit reports.

    LOCK_FILE="${AUDIT_DIR}.lock"

    if [[ -L "$LOCK_FILE" || ( -e "$LOCK_FILE" && ! -f "$LOCK_FILE" ) ]]; then
        log_error "Lock path is not a regular file: $LOCK_FILE"
        return 1
    fi

    if ! exec {LOCK_FD}>>"$LOCK_FILE"; then
        log_error "Could not open audit lock file."
        return 1
    fi

    if ! flock -n "$LOCK_FD"; then
        log_error "Another audit process is already running for this output directory."
        exec {LOCK_FD}>&-
        LOCK_FD=""
        return 1
    fi

    if ! chmod 600 -- "$LOCK_FILE"; then
        log_error "Could not secure audit lock file."
        return 1
    fi
    
    # Restrict access to audit reports.
    if ! chmod 700 -- "$AUDIT_DIR"; then
        log_error "Could not secure audit directory permissions."
        return 1
    fi
    # Restrict permissions of existing regular files.
    if ! find "$AUDIT_DIR" \
        -mindepth 1 \
        -maxdepth 1 \
        -type f \
        -exec chmod 600 -- {} +; then

        log_error "Could not secure existing audit files."
        return 1
    fi
    WARNINGS_FILE="$AUDIT_DIR/warnings.log"
    printf '# Audit warnings\n' > "$WARNINGS_FILE" || return 1

    : > "$AUDIT_DIR/notes.txt" || return 1

    return 0
}


# --------------------------------------------------
# 6. Input Validation
# --------------------------------------------------

validate_inputs() {
    local input_file

    local -a required_files=(
        "$PASSWD_FILE"
        "$GROUP_FILE"
        "$HOSTS_FILE"
    )

    for input_file in "${required_files[@]}"; do
        if [[ ! -f "$input_file" || ! -r "$input_file" ]]; then
            log_error "Required input is missing or unreadable: $input_file"
            return 1
        fi
    done

    if [[ ! -d "$CONF_ROOT" || ! -r "$CONF_ROOT" || ! -x "$CONF_ROOT" ]]; then
        log_warn "Configuration directory is unavailable: $CONF_ROOT"
    fi

    if [[ ! -d "$LOG_ROOT" || ! -r "$LOG_ROOT" || ! -x "$LOG_ROOT" ]]; then
        log_warn "Log directory is unavailable: $LOG_ROOT"
    fi

    return 0
}

# --------------------------------------------------
# 7. Report Header Helper
# --------------------------------------------------

write_heading() {
    local file_path="$1"
    local heading="$2"

    printf '# %s\n\n' "$heading" > "$file_path"
}

# --------------------------------------------------
# 8. User Information
# --------------------------------------------------

collect_users() {
    log_info "Collecting user information..."

    write_heading "$AUDIT_DIR/users.txt" "System Usernames" || return 1

    awk -F: '{print $1}' "$PASSWD_FILE" \
        >> "$AUDIT_DIR/users.txt" || return 1

    write_heading "$AUDIT_DIR/bash_users.txt" \
        "Users with /bin/bash Login Shell" || return 1

    awk -F: '$7 == "/bin/bash" {print $1}' "$PASSWD_FILE" \
        >> "$AUDIT_DIR/bash_users.txt" || return 1

    write_heading "$AUDIT_DIR/shell_preview.txt" \
        "Non-destructive Shell Replacement Preview" || return 1

    sed -n '1,5{s#/bin/bash#/usr/bin/zsh#g;p;}' "$PASSWD_FILE" \
        >> "$AUDIT_DIR/shell_preview.txt" || return 1

    return 0
}

collect_context() {
    log_info "recording execution context..."
    write_heading "$AUDIT_DIR/cwd.txt"\
	"Execution Working Directory" || return 1
    printf '%s\n' "$RUN_DIR" >> "$AUDIT_DIR/cwd.txt" || return 1

    return 0
}

# --------------------------------------------------
# 9. System Information
# --------------------------------------------------

collect_system() {
    local kernel_info
    local architecture_info

    log_info "Collecting system information..."

    kernel_info="$(uname -sr)" || return 1
    architecture_info="$(arch)" || return 1

    write_heading "$AUDIT_DIR/sysinfo.txt" "System Information" || return 1

    {
        printf 'Kernel: %s\n' "$kernel_info"
        printf 'Architecture: %s\n' "$architecture_info"
    } >> "$AUDIT_DIR/sysinfo.txt" || return 1

    return 0
}

# --------------------------------------------------
# 10. Group Information
# --------------------------------------------------

collect_groups() {
    log_info "Collecting group information..."

    write_heading "$AUDIT_DIR/group_summary.txt" \
        "Linux Group Summary" || return 1

    {
        head -n 3 -- "$GROUP_FILE"
        printf '\n'
        tail -n 2 -- "$GROUP_FILE"
    } >> "$AUDIT_DIR/group_summary.txt" || return 1

    return 0
}

# --------------------------------------------------
# 11. Configuration and Log Files
# --------------------------------------------------


collect_files() {
    local top_logs_tmp
    local raw_logs_tmp
    local sorted_logs_tmp
    local record
    local size
    local path

    log_info "Searching for configuration files..."

    write_heading "$AUDIT_DIR/conf_files.txt" \
        "Configuration Files under $CONF_ROOT" || return 1

    if [[ -d "$CONF_ROOT" && -r "$CONF_ROOT" && -x "$CONF_ROOT" ]]; then

        if ! find "$CONF_ROOT" -type f -name '*.conf' -print \
            2>> "$WARNINGS_FILE" |
            sort >> "$AUDIT_DIR/conf_files.txt"; then

            log_warn "Configuration search encountered errors; results may be partial."
        fi
    fi

    log_info "Searching for the ten largest log files..."

    write_heading "$AUDIT_DIR/top_logs.txt" \
        "Ten Largest Files under $LOG_ROOT (bytes and escaped path)" || return 1

    top_logs_tmp="$(mktemp)" || return 1
    raw_logs_tmp="$(mktemp)" || return 1
    sorted_logs_tmp="$(mktemp)" || return 1
    TEMP_FILES+=("$top_logs_tmp" "$raw_logs_tmp" "$sorted_logs_tmp")

    if [[ -d "$LOG_ROOT" && -r "$LOG_ROOT" && -x "$LOG_ROOT" ]]; then
        # Keep find's output in a file before sorting. This avoids SIGPIPE
        # from a producer in a pipe when only the first ten records are needed.
        if ! find "$LOG_ROOT" -type f -printf '%s\t%p\0' \
            > "$raw_logs_tmp" 2>> "$WARNINGS_FILE"; then
            log_warn "Log search encountered errors; results may be partial."
        fi
    fi

    if ! sort -z -nr -- "$raw_logs_tmp" > "$sorted_logs_tmp"; then
        log_error "Could not sort discovered log-file records."
        return 1
    fi

    if ! head -z -n 10 -- "$sorted_logs_tmp" > "$top_logs_tmp"; then
        log_error "Could not select the ten largest log files."
        return 1
    fi

    # Read NUL-delimited records safely.
    while IFS= read -r -d '' record; do

        # Separate file size from the filename.
        size="${record%%$'\t'*}"
        path="${record#*$'\t'}"

        if [[ "$size" == "$record" ]]; then
            log_warn "Unexpected record encountered during log processing."
            continue
        fi

        # Bash %q safely represents spaces, tabs, and newlines.
        printf '%s\t%q\n' "$size" "$path" \
            >> "$AUDIT_DIR/top_logs.txt" || return 1

    done < "$top_logs_tmp"

    rm -f -- "$top_logs_tmp" || return 1

    return 0
}

# --------------------------------------------------
# 12. Hosts Backup and Permissions
# --------------------------------------------------

backup_hosts() {
    local hosts_tmp
    local hosts_backup="$AUDIT_DIR/hosts.bak"

    log_info "Creating hosts backup..."

    hosts_tmp="$(mktemp "$AUDIT_DIR/.hosts.bak.XXXXXX")" || return 1
    TEMP_FILES+=("$hosts_tmp")

    if ! cp -- "$HOSTS_FILE" "$hosts_tmp"; then
        log_error "Could not copy hosts file."
        return 1
    fi

    if ! chmod 600 -- "$hosts_tmp"; then
        log_error "Could not set permissions on temporary hosts backup."
        return 1
    fi

    if ! mv -f -- "$hosts_tmp" "$hosts_backup"; then
        log_error "Could not install hosts backup."
        return 1
    fi

    write_heading "$AUDIT_DIR/hosts_perm.txt" \
        "Hosts Backup Permissions" || return 1

    ls -l -- "$hosts_backup" >> "$AUDIT_DIR/hosts_perm.txt" || return 1

    return 0
}

# --------------------------------------------------
# 13. Safe ZIP Creation
# --------------------------------------------------

create_archive() {
    local zip_parent
    local audit_parent
    local audit_name
    local archive_tmp

    log_info "Preparing temporary archive..."

    zip_parent="$(dirname -- "$ZIP_FILE")" || return 1
    audit_parent="$(dirname -- "$AUDIT_DIR")" || return 1
    audit_name="$(basename -- "$AUDIT_DIR")" || return 1

    # Create the temporary directory on the same filesystem
    # as the final ZIP to support atomic replacement.
    ZIP_TMP_DIR="$(mktemp -d "$zip_parent/.audit-zip.XXXXXX")" || return 1

    archive_tmp="$ZIP_TMP_DIR/$(basename -- "$ZIP_FILE")"

    # Only the dedicated audit directory is packaged.
    if ! (
        cd "$audit_parent" || exit 1
        zip -q -r "$archive_tmp" "$audit_name"
    ); then
        log_error "ZIP creation failed. Existing archive was preserved."
        return 1
    fi

    # Verify archive integrity before replacing the final archive.
    if ! unzip -tq "$archive_tmp" >/dev/null; then
        log_error "ZIP integrity check failed. Existing archive was preserved."
        return 1
    fi

    # The temporary archive is now valid.
    # Move it into place only after successful verification.
    if ! mv -f -- "$archive_tmp" "$ZIP_FILE"; then
        log_error "Could not replace final ZIP archive."
        return 1
    fi

    log_info "Archive created and verified: $ZIP_FILE"

    return 0
}

# --------------------------------------------------
# 14. Main Execution
# --------------------------------------------------

main() {
    if (($# > 0)); then
        log_error "This script does not accept command-line arguments."
        return 2
    fi

    require_commands || return 1

    setup_output || return 1

    validate_inputs || return 1

    log_info "Starting Enhanced Linux System Audit..."
    log_info "Working directory: $RUN_DIR"

    collect_users || {
        log_error "User collection failed."
        return 1
    }

    collect_context || {
	log_error "Execution context collection failed"
        return 1
    }

    collect_system || {
        log_error "System information collection failed."
        return 1
    }

    collect_groups || {
        log_error "Group collection failed."
        return 1
    }

    collect_files || {
        log_error "File discovery failed."
        return 1
    }

    backup_hosts || {
        log_error "Hosts backup operation failed."
        return 1
    }

    create_archive || {
        log_error "Audit reports were preserved because archive creation failed."
        return 1
    }

    log_info "Enhanced System Audit completed successfully."
    log_info "Audit directory: $AUDIT_DIR"
    log_info "Archive: $ZIP_FILE"

    return 0
}

main "$@"
