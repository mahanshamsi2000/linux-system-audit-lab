# Enhanced Linux System Audit

## 1. Overview

This project is an enhanced implementation of the original
Basic System Audit bootcamp assignment.

The enhanced version focuses on reliability, safe file operations,
error handling, archive validation, and automated testing.

## 2. Relationship to the Original Assignment

The original bootcamp submission is preserved without modification.

This implementation is maintained independently to demonstrate
additional Linux and Bash engineering practices.

## 3. Main Improvements

- Explicit dependency validation
- Execution working directory recording
- Structured error handling
- Safer ZIP creation
- Archive integrity verification
- Canonical path validation and symbolic-link protection
- Preservation of existing archives on failure
- Safe cleanup of temporary files
- Preservation of generated audit reports
- Automated testing with Bats
- Restrictive audit file permissions using umask
- Private audit directory with mode 700
- Report and archive protection with mode 600
- Exclusive execution locking using flock
- Protection against concurrent audit executions
## 4. Output Locations

Audit directory:

    ~/exam_results/audit-enhanced

ZIP archive:

    ~/exam_results/MahanShamsi_linux__01_enhanced.zip

The enhanced implementation must not overwrite the original
bootcamp submission or its output directory.

## 5. ZIP Creation Strategy

The archive is created as a temporary file.

Its integrity is checked before it replaces the final archive.

If archive creation or validation fails:

- Existing archives must be preserved.
- Generated audit reports must not be deleted.
- An appropriate error must be reported.

## 6. Cleanup Policy

Generated audit reports are preserved after successful execution.

Only temporary files created during the operation may be removed.

## 7. Testing

Automated tests will be implemented using Bats.

Tests must use isolated temporary directories and fixtures
rather than modifying real system files.

## 8. Dependencies

- Bash
- GNU Coreutils
- GNU Findutils
- GNU Sed
- GNU Awk
- flock (util-linux)
- Zip
- Unzip
- Bats (for testing)
- realpath
## 9. Current Development Status

- [x] Initial project structure
- [x] Design decisions documented
- [ ] Script implementation
- [ ] Error handling
- [ ] Safe ZIP creation
- [ ] Automated tests
- [ ] Static analysis
- [ ] Functional validation

## 10. Known Limitations

This project is being developed and validated on Ubuntu 22.04 LTS.

Portability to other distributions and shell environments
has not yet been established.



---

## 13. Engineering Improvements

The enhanced implementation introduces several engineering improvements
over the original bootcamp assignment.

### Error Handling

- Explicit dependency validation.
- Controlled error handling for critical operations.
- Warning collection for incomplete filesystem discovery.
- Preservation of generated reports when archive creation fails.

### Safe Archive Creation

- Temporary ZIP creation.
- Archive integrity verification using `unzip -t`.
- Replacement of the final archive only after successful validation.
- Preservation of an existing valid archive when creation fails.

### Filesystem Safety

- Canonical path validation using `realpath`.
- Symbolic-link path protection.
- Explicit output directory validation.
- Safe handling of unusual filenames.

### Execution Safety

- Exclusive execution locking using `flock`.
- Prevention of concurrent audit runs against the same output directory.
- Automatic lock release when the process exits.

### File Permissions

- Restrictive permissions using `umask 077`.
- Audit directory permissions: `700`.
- Audit report permissions: `600`.
- Archive permissions: `600`.
- Normalization of permissions on existing regular report files.

---

## 14. Comparison: Original vs Enhanced

| Feature | Original | Enhanced |
|---|---|---|
| Basic system information | Yes | Yes |
| User information collection | Yes | Yes |
| Configuration file discovery | Yes | Yes |
| Large log discovery | Yes | Yes |
| Hosts backup | Yes | Yes |
| Dependency validation | Basic | Explicit |
| Error handling | Basic | Improved |
| ZIP integrity validation | No | Yes |
| Previous archive protection | No | Yes |
| Safe temporary archive creation | No | Yes |
| Canonical path validation | No | Yes |
| Symbolic-link protection | Basic | Improved |
| Unusual filename handling | Basic | NUL-delimited |
| File permission policy | Basic | Restrictive |
| Concurrent execution protection | No | flock |
| Automated testing | No | 20 Bats tests |

The original implementation is preserved as the bootcamp submission.
The enhanced implementation is maintained independently.

---

## 15. Automated Testing

Automated tests are implemented using Bats.

Current test coverage includes:

- Successful audit execution.
- Username extraction.
- Login shell filtering.
- Non-destructive shell preview.
- Execution working directory.
- Group summary generation.
- Configuration file discovery.
- Largest log file discovery.
- Hosts backup permissions.
- ZIP creation failure.
- ZIP integrity validation failure.
- Missing dependency handling.
- Repeated execution.
- Invalid input handling.
- Filenames containing spaces, tabs, and newlines.
- ZIP output path protection.
- Symbolic-link path protection.
- Audit directory and file permissions.
- Existing report permission normalization.
- Concurrent execution protection.

### Latest Validation Results

| Validation | Result |
|---|---|
| Bash syntax validation | Passed |
| ShellCheck | Passed without diagnostics |
| Bats automated tests | 20 passed, 0 failed |
| Functional execution on Ubuntu | Successful |

These results represent the tests performed in the current development environment.

---

## 16. Security and Operational Considerations

The enhanced implementation follows a least-privilege approach.

It does not require unnecessary root privileges.

Some files and directories under `/etc` and `/var/log` may not be readable by an ordinary user.

Permission errors are recorded in `warnings.log`.

Consequently, configuration and log discovery results may be partial.

The script does not silently treat incomplete discovery as a complete audit.

Generated audit reports contain system information and should be handled as potentially sensitive data.

The audit directory uses mode `700`, and generated regular files use mode `600`.

A persistent lock file is maintained next to the audit directory. The kernel lock itself is released when the script closes its file descriptor.

---

## 17. Known Limitations

- Developed and validated primarily on Ubuntu 22.04 LTS.
- Depends on GNU utilities such as GNU Findutils and GNU Coreutils.
- Some operations may produce partial results because of filesystem permissions.
- The script does not attempt to modify protected system configuration files.
- Benchmark comparisons have not yet been performed.
- Cross-distribution portability has not yet been established.

---

## 18. Future Improvements

Potential future improvements include:

- More extensive error-path testing.
- Additional filesystem edge-case tests.
- Structured JSON reporting.
- Improved audit completeness reporting.
- Performance benchmarking.
- Modularization into reusable audit components.
- Integration with the professional Linux Audit Toolkit.

