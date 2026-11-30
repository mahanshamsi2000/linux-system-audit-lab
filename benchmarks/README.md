# Benchmark Lab

This directory is the **single canonical location** for benchmark methodology, raw measurements, analysis, and reports.

## Current Status

**Preparation only — formal benchmark runs have not started.** The performance research note contains tool experiments and measurement caveats, not publishable comparative benchmark results.

## Directory Responsibilities

```text
benchmarks/
├── README.md
├── methodology.md
├── raw-data/   # Unmodified measurement output and metadata
├── analysis/   # Scripts/notebooks used to analyze raw data
└── reports/    # Reviewed reports and charts
```

Implementation scripts and datasets for the benchmark project belong in [`projects/03-benchmark-lab/`](../projects/03-benchmark-lab/). Do not create a second `results/` directory there; this directory is the canonical home for results.

## Initial Benchmark Problems

The planned comparison set includes username extraction, login-shell filtering, text replacement, selecting first/last lines, file discovery, largest-file discovery, file counting, command-output processing, report generation, and cleanup with exceptions.

## Required Evidence

Every published comparison must include equivalent-output verification, dataset description, machine/tool versions, repeated measurements, raw data, analysis method, and limitations. No implementation should be declared faster based on an unrepeatable single run.

See [methodology.md](methodology.md) before creating the first experiment.
