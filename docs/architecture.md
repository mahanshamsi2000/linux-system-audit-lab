# Repository Architecture

## Architectural Intent

The repository separates implementations, research, benchmark evidence, tests, and cross-cutting documentation. This keeps practical tools usable while allowing the underlying concepts and trade-offs to be studied independently.

## Top-Level Responsibilities

| Path | Responsibility |
|---|---|
| `projects/` | Independent, runnable projects and their project-specific documentation. |
| `research/` | Technical background, observed behavior, source verification, and open questions. |
| `benchmarks/` | Canonical methodology, raw measurements, analysis, and benchmark reports. |
| `tests/` | Cross-project unit, integration, fixture, and regression tests. |
| `docs/` | Cross-cutting architecture, design decisions, and security guidance. |
| `.github/workflows/` | Future CI automation; no workflow is claimed as implemented yet. |

## Project Boundaries

### 01 — Basic System Audit

Contains the original bootcamp submission and an independent enhanced implementation. Tests that are specific to the enhanced script stay next to that script under `enhanced/tests/`.

### 02 — Professional Audit Toolkit

Will contain the reusable audit product and its modules. It should reuse validated ideas, not blindly copy the educational script.

### 03 — Benchmark Lab

Contains experiment definitions, datasets, and runners. All measurement artifacts are stored centrally under the root `benchmarks/` directory.

### 04 — Automation Platform

Will contain SSH, Cron, Ansible, and CI orchestration components. Orchestration should not be mixed into the local audit logic.

## Data and Evidence Flow

```text
Research -> Implementation -> Correctness Tests -> Benchmark Experiments
                         \-> Security Review -> Documentation
```

Research claims should point to sources or clearly marked experiments. Benchmark reports should point to immutable raw data. Project READMEs should link to the relevant research and tests.
