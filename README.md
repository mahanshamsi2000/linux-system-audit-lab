# Linux System Audit Lab

A practical Linux engineering laboratory for system auditing, Bash scripting, technical research, reproducible benchmarking, automated testing, and infrastructure automation.

> **Current status:** Phase 0 is complete, the Basic System Audit project has an original and an enhanced implementation, and the technical research track is in progress. Formal benchmark experiments and the professional toolkit have not started.

## Project Purpose

Linux System Audit Lab turns practical Linux administration exercises into a structured engineering portfolio. It combines implementation, research, measurement, testing, and gradual product development rather than treating each exercise as an isolated script.

The project has four connected tracks:

1. **Implementation** — build practical Linux and Bash tools.
2. **Research** — document Linux internals, command behavior, alternatives, limitations, and security considerations.
3. **Benchmarking** — compare equivalent implementations using reproducible experiments.
4. **Product development** — evolve validated components into maintainable and reusable tools.

## Current Project Status

| Phase | Status | Current evidence |
|---|---|---|
| Phase 0 — Laboratory Setup | **Completed** | Ubuntu VM, development tools, local Git repository, and GitHub remote are configured. |
| Phase 1 — Basic System Audit | **Completed** | Original bootcamp submission and a separate enhanced implementation are present. The enhanced implementation has 20 passing Bats tests. |
| Phase 2 — Deep Technical Research | **In progress** | Eight research drafts (01–08), a ninth note on Bats testing, and a reference index exist. The drafts were reviewed against recorded VM experiments; documentation versions and several source checks remain open (see `research/references.md`). |
| Phase 3 — Shell Scripting Benchmark Lab | **Planned** | Benchmark structure and candidate problems are documented; no formal benchmark results are published yet. |
| Phase 4 — Professional Linux Audit Toolkit | **Planned** | Architecture and module scope are planned; implementation has not started. |
| Phase 5 — Testing and Security | **Partially prepared** | The Basic Audit project has an automated Bats suite. The broader cross-project testing and security phase remains planned. |
| Phase 6 — Advanced Automation | **Planned** | SSH, Cron, Ansible, and CI workflows have not been implemented. |
| Phase 7 — Documentation and Portfolio | **In progress** | The public repository and initial project documentation exist; portfolio-level documentation still needs refinement. |

A directory or design note is not considered an implemented feature. Status is based on committed files and work reported as executed, not on the presence of placeholder directories.

## Projects

| Project | Purpose | Status |
|---|---|---|
| [01 — Basic System Audit](projects/01-basic-audit/README.md) | Original bootcamp assignment plus an independently maintained enhanced implementation. | Implemented; enhanced version tested |
| [02 — Professional Audit Toolkit](projects/02-professional-audit/README.md) | Planned modular Linux audit application. | Planned |
| [03 — Benchmark Lab](projects/03-benchmark-lab/README.md) | Planned comparison of alternative shell implementations. | Planned |
| [04 — Automation Platform](projects/04-automation-platform/README.md) | Planned remote and scheduled audit automation. | Planned |

## Technical Research

The research library contains nine Persian-language technical notes covering filesystem operations, users and groups, text processing, system information, file discovery, permissions, Bash engineering, performance engineering, and Bash testing with Bats.

Start with the [Research Index](research/README.md). The documents are working drafts: experimental observations, source-verified claims, and unverified items are identified separately. They should not be treated as final reference material until their remaining source checks are complete.

## Benchmarking

The benchmark track is being prepared, not reported as completed. Its scope and rules are documented in [Benchmarks](benchmarks/README.md) and [Benchmark Methodology](benchmarks/methodology.md). No performance ranking or benchmark conclusion is claimed at this stage.

## Repository Structure

```text
linux-system-audit-lab/
├── projects/
│   ├── 01-basic-audit/
│   ├── 02-professional-audit/
│   ├── 03-benchmark-lab/
│   └── 04-automation-platform/
├── research/
├── benchmarks/
├── tests/
├── docs/
└── .github/workflows/
```

See [Architecture](docs/architecture.md) for the responsibility of each area and [Design Decisions](docs/design-decisions.md) for decisions that affect more than one project.

## Development Environment

The primary validation environment is the project owner's Ubuntu 22.04.5 LTS virtual machine. The recorded baseline is:

- Bash 5.1.16
- Git 2.34.1
- ShellCheck 0.8.0
- Bats 1.2.1
- Hyperfine 1.12.0
- GNU Time available
- x86_64 architecture

The VM has 8 virtual CPUs and 13 GiB RAM in the recorded environment. These are environment details, not portability guarantees.

## Quick Start

### Original bootcamp submission

```bash
cd projects/01-basic-audit
./MahanShamsi_linux__01.sh
```

The original submission writes to `~/exam_results/audit` and creates the ZIP described in its [project README](projects/01-basic-audit/README.md).

### Enhanced implementation

```bash
cd projects/01-basic-audit/enhanced
./system_audit_enhanced.sh
bats tests/system_audit_enhanced.bats
```

The enhanced implementation uses a separate output directory and archive. Do not run it with `sudo` unless a future, explicitly documented requirement justifies elevated privileges.

## Testing and Validation

The enhanced Basic Audit implementation has a project-local Bats suite with 20 scenarios. Static analysis (`bash -n`, ShellCheck), all 20 Bats tests, and a functional run were executed on the Ubuntu VM and their output was reviewed. The suite was strengthened after a review found that a negated command in the middle of a test body does not fail a test under Bats 1.2.1; see `research/09-bash-testing-and-bats.md`.

The suite is located at [projects/01-basic-audit/enhanced/tests](projects/01-basic-audit/enhanced/tests). Root-level `tests/` is reserved for cross-project integration and regression tests as the repository grows. See [Testing Guide](tests/README.md).

## Security Notes

Audit output can contain usernames, hostnames, internal paths, and host configuration. Real machine-specific reports should remain outside the public repository unless reviewed and sanitized. Use synthetic fixtures for tests, avoid unnecessary root privileges, and review generated archives before publishing them. See [Security Notes](docs/security.md).

## Roadmap

The immediate next work is to calibrate the measurement method on synthetic data and run a pilot benchmark with output-equivalence checks. Formal benchmark conclusions will follow only after that. The professional toolkit and multi-host automation are later phases, not current deliverables.

## Language

Research notes and learning explanations are primarily in Persian. Code, identifiers, and GitHub-facing project documentation are in English.
