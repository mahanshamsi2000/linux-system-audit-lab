# Security and Safe-Operation Notes

## Scope

This document records baseline safety expectations for the laboratory. It is not a formal security certification or compliance statement.

## Least Privilege

- Prefer read-only inspection of system files.
- Do not use `sudo` simply to eliminate permission warnings.
- Report inaccessible paths and mark resulting discovery as partial.
- Keep any future write or remediation operation separate from read-only audit behavior.

## Sensitive Output

Audit outputs may disclose usernames, hostnames, internal addresses, paths, service names, and configuration details. Keep real audit directories and ZIP archives outside the public repository. Use synthetic fixtures in tests and sanitized examples in documentation.

## Destructive Operations

- Restrict cleanup to a dedicated test or output directory.
- Validate paths before deletion or replacement.
- Prefer temporary files and validate generated archives before replacing existing artifacts.
- Use VM snapshots before risky experiments.

## Permissions and Concurrency

The enhanced Basic Audit implementation applies restrictive permissions to its output and uses `flock` to prevent concurrent writers to the same output directory. These controls are project-specific; other tools must implement and test their own controls.

## Secrets and Credentials

Do not commit passwords, tokens, private keys, `.env` files, or unreviewed host-specific data. Review `git diff --cached` before every commit that adds generated output.

## Known Boundaries

The current Basic Audit tool is a local information-collection script. It is not a vulnerability scanner, intrusion detection system, compliance engine, or guarantee that all system paths can be inspected.
