# 03 — Shell Scripting Benchmark Lab

**Status: Planned — methodology preparation only; formal benchmark runs have not started.**

## Purpose

Compare multiple correct implementations of common Linux administration tasks and document the performance and engineering trade-offs.

## Planned Experiments

1. Username extraction.
2. Login-shell filtering.
3. Text replacement.
4. Selecting the first and last lines.
5. File discovery.
6. Finding the largest files.
7. Counting files.
8. Processing command output.
9. Report generation.
10. Cleanup with exceptions.

## Project Directory

- `experiments/`: individual experiment definitions and runners.
- `datasets/`: deterministic synthetic data and generation scripts.
- `scripts/`: reusable benchmark helpers and implementations.

The canonical measurement outputs and reports live in the repository-level [`benchmarks/`](../../benchmarks/README.md) directory. Do not duplicate them in a project-local `results/` folder.

## Acceptance Criteria

- Equivalent output verified before timing.
- Dataset and environment fully described.
- Repeated runs and variability reported.
- Raw measurements retained.
- Performance conclusions separated from code-quality conclusions.
- Limitations and measurement overhead documented.

See [Benchmark Methodology](../../benchmarks/methodology.md). No performance winners or numeric conclusions are claimed yet.
