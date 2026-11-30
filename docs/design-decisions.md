# Design Decisions

This file records cross-project decisions. Project-specific implementation details belong in the relevant project README.

## DD-001 — Preserve the Original Bootcamp Submission

**Decision:** Keep the instructor-facing original script and submission archive unchanged; develop engineering improvements in `projects/01-basic-audit/enhanced/`.

**Reason:** Assignment compliance and professional enhancements have different goals and should remain independently reviewable.

## DD-002 — Keep Project-Specific Tests Beside Their Project

**Decision:** The Bats suite for Enhanced Basic Audit stays under `projects/01-basic-audit/enhanced/tests/`. Root-level `tests/` is reserved for tests spanning multiple projects.

**Reason:** Test ownership and required fixtures remain clear.

## DD-003 — Use One Canonical Benchmark Results Area

**Decision:** Experiment code and datasets belong in `projects/03-benchmark-lab/`; raw measurements, analysis, and reports belong in root `benchmarks/`.

**Reason:** Avoid two competing locations for results.

## DD-004 — Prefer Synthetic Fixtures for Tests

**Decision:** Automated tests use controlled fixtures and temporary directories instead of changing real system files.

**Reason:** Reproducibility and safety.

## DD-005 — Treat Partial Filesystem Discovery as Partial

**Decision:** Permission errors during read-only discovery are reported as warnings; reports must not imply complete coverage when some paths were unreadable.

**Reason:** Accurate audit interpretation and least privilege.

## DD-006 — Do Not Publish Real Audit Output by Default

**Decision:** Machine-specific output stays outside the public repository unless it has been reviewed and sanitized.

**Reason:** Audit data can reveal account names, hostnames, network details, and internal paths.
