# Testing Guide

## Current Test Location

The Basic System Audit enhanced implementation owns its Bats suite because the tests exercise that project's script and fixtures:

[`projects/01-basic-audit/enhanced/tests/`](../projects/01-basic-audit/enhanced/tests/)

Run it from the enhanced project directory:

```bash
bats tests/system_audit_enhanced.bats
```

The suite currently contains 20 scenarios. The project owner has reported 20 passing tests on the Ubuntu VM.

## Root-Level Test Directories

The root-level directories are reserved for tests that span multiple projects:

- `unit/`: isolated functions or components shared across projects.
- `integration/`: interactions between modules or project components.
- `fixtures/`: shared, non-sensitive synthetic test data.
- `regression/`: tests for previously fixed defects.

Do not duplicate the enhanced project's Bats suite here. Move or generalize tests only when they become genuinely cross-project.

## Test Safety

Use temporary directories and synthetic fixtures. Do not modify real `/etc` files or delete files outside a test-owned temporary directory. Tests should clean up their own resources and should not require `sudo`.
