# Enhanced Linux System Audit

## 1. Overview

The enhanced implementation is a separate engineering version of the Basic System Audit bootcamp assignment. It preserves the original script and focuses on predictable failure behavior, safe output handling, restrictive permissions, and automated testing.

**Current status:** implemented and validated on the project's Ubuntu 22.04.5 LTS VM. The owner reported successful Bash syntax validation, ShellCheck, 20 Bats tests, and a functional run on the VM. Cross-distribution portability has not been established.

## 2. Relationship to the Original Assignment

The original bootcamp script and submission archive remain unchanged. This implementation uses a separate script, output directory, and ZIP archive so that improvements do not alter the instructor-facing submission.

## 3. Features and Engineering Improvements

- Explicit runtime dependency validation, including `realpath` and `flock`.
- Captures the execution working directory.
- Uses controlled error handling for critical operations.
- Records incomplete filesystem discovery in `warnings.log`.
- Creates a temporary ZIP and verifies it before replacing the final archive.
- Preserves an existing valid archive when creation or validation fails.
- Validates canonical output paths and rejects unsafe ZIP placement or symbolic-link targets.
- Uses NUL-delimited records when selecting large log files, then renders unusual filenames in an escaped form.
- Uses `flock` to reject concurrent runs targeting the same audit directory.
- Applies `umask 077`, audit-directory mode `700`, and regular report/archive mode `600`.
- Normalizes permissions on pre-existing regular files in the audit directory.
- Preserves generated reports after successful archive creation; only temporary working files are cleaned up.

## 4. Architecture

The script is organized around these functions:

| Function | Responsibility |
|---|---|
| `require_commands` | Check required runtime commands. |
| `setup_output` | Validate canonical paths, acquire the exclusive lock, and secure the output directory. |
| `validate_inputs` | Check required input files and inspect optional scan roots. |
| `write_heading` | Write consistent report headings. |
| `collect_users` | Extract usernames, Bash-login users, and the shell preview. |
| `collect_context` | Record the launch working directory. |
| `collect_system` | Collect kernel and architecture information. |
| `collect_groups` | Capture the requested group-file summary. |
| `collect_files` | Discover configuration files and the ten largest log files. |
| `backup_hosts` | Copy the hosts input and secure the backup. |
| `create_archive` | Build, test, and install the ZIP archive. |
| `cleanup_temporary_files` | Remove temporary files and release the lock on exit. |

## 5. Requirements

### Runtime

- Bash (validated with 5.1.16)
- GNU Findutils (`find`, including `-printf`)
- GNU Coreutils (`sort -z`, `head -z`, `realpath`, `mktemp`, and standard file utilities)
- `awk` and `sed`
- `zip` and `unzip`
- `flock` from util-linux

The runtime dependency check in the script is authoritative. The list above describes the required tool families; individual commands are checked before the audit starts.

### Development and testing

- Bats (validated with 1.2.1)
- ShellCheck (validated with 0.8.0)

## 6. Usage

From this directory:

```bash
./system_audit_enhanced.sh
```

The script is intended to run as an ordinary user. Do not use `sudo` merely to suppress permission warnings; partial discovery is reported explicitly.

For isolated testing, input and output paths can be overridden with environment variables such as `PASSWD_FILE`, `GROUP_FILE`, `HOSTS_FILE`, `CONF_ROOT`, `LOG_ROOT`, `AUDIT_DIR`, and `ZIP_FILE`. See the Bats suite for examples.

## 7. Output Locations

Default audit directory:

```text
~/exam_results/audit-enhanced/
```

Default archive:

```text
~/exam_results/MahanShamsi_linux__01_enhanced.zip
```

The audit directory contains reports such as `users.txt`, `bash_users.txt`, `shell_preview.txt`, `cwd.txt`, `sysinfo.txt`, `group_summary.txt`, `conf_files.txt`, `top_logs.txt`, `hosts.bak`, `hosts_perm.txt`, `notes.txt`, and `warnings.log`.

## 8. Error Handling and Archive Safety

- Critical input or report-generation failures stop the run with a non-zero status.
- Permission errors during recursive discovery are written to `warnings.log`; results may therefore be partial.
- The new archive is created in a temporary directory on the destination filesystem.
- `unzip -t` validates the temporary archive before it replaces the final archive.
- A failed ZIP creation or integrity check must not delete generated reports or replace the previous valid archive.

## 9. Path, Permission, and Execution Safety

- Canonical paths are resolved before output paths are accepted.
- The ZIP destination must be outside the audit directory.
- Existing symbolic-link or directory ZIP targets are rejected.
- The audit directory uses mode `700`.
- Regular report files and the ZIP use mode `600`.
- `flock` prevents two runs from writing to the same audit directory simultaneously. The lock file can remain on disk; the kernel lock is released when the process closes its descriptor.
- NUL-delimited intermediate records protect file discovery from names containing spaces, tabs, or newlines. Displayed paths are shell-escaped with `printf %q`.

## 10. Automated Tests

The Bats suite contains 20 tests covering:

1. Successful report and archive generation.
2. Username extraction.
3. `/bin/bash` login-shell filtering.
4. Non-destructive shell preview.
5. Working-directory recording.
6. Group summary selection.
7. Configuration-file discovery.
8. Ten largest log files.
9. Hosts backup mode and content.
10. Preservation of an existing archive when ZIP creation fails.
11. Preservation of an existing archive when ZIP validation fails.
12. Missing dependency handling.
13. Repeated execution.
14. Invalid required input.
15. Filenames containing spaces, tabs, and newlines.
16. ZIP path placement protection.
17. Symbolic-link path protection.
18. Audit directory and output permissions.
19. Permission normalization for existing reports.
20. Concurrent execution protection.

Run the suite with:

```bash
bats tests/system_audit_enhanced.bats
```

## 11. Validation Results

Results reported by the project owner in the Ubuntu 22.04.5 LTS VM:

| Validation | Reported result |
|---|---|
| `bash -n system_audit_enhanced.sh` | Passed |
| `shellcheck system_audit_enhanced.sh` | No diagnostics |
| `bats tests/system_audit_enhanced.bats` | 20 passed, 0 failed |
| Functional execution on the VM | Completed without reported error |
| Permission inspection | Audit directory `700`; report, hosts backup, and archive `600` |

These are environment-specific results, not a claim of cross-distribution certification.

## 12. Original vs Enhanced Comparison

| Feature | Original | Enhanced |
|---|---|---|
| Basic audit operations | Yes | Yes |
| User and group information | Yes | Yes |
| System information | Yes | Yes |
| Configuration and log discovery | Yes | Yes |
| Hosts backup | Yes | Yes |
| Dependency validation | Basic | Explicit |
| Error handling | Basic | Structured |
| ZIP integrity verification | No | Yes |
| Preservation of previous valid ZIP | No guarantee | Yes |
| Canonical path validation | Basic | Yes |
| Symbolic-link path protection | Limited | Improved |
| Unusual filename handling | Basic | NUL-delimited |
| Restrictive output permissions | Limited | Yes |
| Concurrent execution protection | No | flock |
| Automated testing | No | 20 Bats tests |

The Original version focuses on fulfilling the bootcamp requirements.

The Enhanced version focuses on reliability, safety, maintainability,
and automated validation.

These implementations serve different purposes and are maintained independently.


## 13. Known Limitations

- Validated primarily on Ubuntu 22.04.5 LTS, Bash 5.1.16, and the installed GNU utilities.
- The implementation relies on GNU-specific options such as `find -printf`, `sort -z`, and `head -z`.
- Restricted directories under `/etc` and `/var/log` may be skipped for an ordinary user; the resulting reports can be partial.
- The script is a local audit utility, not a full security scanner, compliance engine, or monitoring system.
- No formal performance benchmark has been completed for this implementation.
- Portability to other distributions and non-GNU environments remains unverified.

## 14. Future Work

- Extend tests for more permission and filesystem failure scenarios.
- Validate behavior on another supported Linux distribution.
- Establish formal performance benchmarks in the separate Benchmark Lab.
- Consider structured JSON output only after the current text-report behavior is stable.
- Reuse validated audit functions in the future Linux Audit Toolkit where appropriate.
