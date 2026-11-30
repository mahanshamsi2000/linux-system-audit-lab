# 02 — Professional Linux Audit Toolkit

**Status: Planned — implementation has not started.**

## Purpose

Develop a reusable, modular Linux audit application that builds on the lessons from the Basic System Audit project without turning the bootcamp script into an unnecessarily complex program.

## Planned Modules

- User and group audit
- System and kernel audit
- Storage and filesystem audit
- Memory audit
- Service audit
- Network audit
- Permission audit
- Log audit
- Report generation

## Planned Engineering Characteristics

- Clear command-line interface and exit-code contract
- Read-only audit behavior by default
- Dependency and capability checks
- Structured logging and actionable warnings
- Modular functions with testable boundaries
- TXT and JSON output initially; HTML only when a clear use case exists
- Baseline comparison that reports changes without automatically labeling them as threats

## Inputs from Earlier Work

The Basic Audit implementations provide initial patterns for user extraction, system information, file discovery, permissions, error handling, and Bats tests. Research notes provide the technical background. Neither is considered a production-ready module without further design and testing.

## Not Yet Implemented

No professional audit modules, CLI framework, configuration system, baseline engine, or report engine are currently claimed as complete.

## Next Design Milestone

Define module interfaces, report schema, exit codes, and a read-only threat model before implementing modules.
