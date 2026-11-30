# 01 — Basic System Audit

This project contains two deliberately separate implementations of the first DevOps bootcamp assignment:

1. **Original submission** — follows the instructor's requested behavior and is preserved as submitted.
2. **Enhanced implementation** — an independent engineering-oriented version with additional reliability, security, and automated testing work.

Keeping the two versions separate makes it possible to demonstrate literal assignment compliance without mixing professional improvements into the submitted exercise.

## Original Bootcamp Submission

### Files

- [`MahanShamsi_linux__01.sh`](MahanShamsi_linux__01.sh) — original Bash script.
- [`submission/MahanShamsi_linux__01.zip`](submission/MahanShamsi_linux__01.zip) — submitted archive.

### Usage

```bash
cd projects/01-basic-audit
./MahanShamsi_linux__01.sh
```

Output directory: `~/exam_results/audit`
Archive: `~/exam_results/MahanShamsi_linux__01.zip`

### Behavior

1. Creates the audit directory, an empty `notes.txt`, and `cwd.txt` containing the working directory from which the script was launched.
2. Extracts usernames and `/bin/bash` users from `/etc/passwd`, and creates a non-destructive shell-replacement preview.
3. Records kernel information, architecture, and selected lines from `/etc/group`.
4. Finds `.conf` files under `/etc` and the ten largest files under `/var/log`.
5. Copies `/etc/hosts` to `hosts.bak`, sets mode `600`, and records its permissions.
6. Creates the ZIP before removing `.txt` files other than `hosts_perm.txt` and `notes.txt` from the working audit directory.

### Assignment Interpretation Decisions

- The archive is created before cleanup so that the archive retains the generated reports.
- `notes.txt` is kept empty, following the explicit empty-file requirement.
- Other generated text reports begin with a `#` heading.
- `top_logs.txt` records file size in bytes and the path.

The original script is an educational assignment solution, not a complete security scanner or production monitoring product.

## Enhanced Implementation

The enhanced version is maintained separately and does not replace the original submission.

- [Enhanced README](enhanced/README.md)
- [Enhanced Bash script](enhanced/system_audit_enhanced.sh)
- [Bats test suite](enhanced/tests/system_audit_enhanced.bats)

The enhanced version adds explicit dependency checks, safer archive creation, path validation, restrictive output permissions, concurrency locking, and automated tests.

## Security and Privacy

The original ZIP is part of the bootcamp submission. Review its contents before redistributing it elsewhere. Do not add fresh machine-specific audit output to the public repository without checking and sanitizing it.
