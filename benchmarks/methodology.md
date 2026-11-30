# Benchmark Methodology

> **Status: Draft methodology. No formal comparative benchmark results have been produced yet.**

## 1. Purpose

Compare alternative implementations of the same Linux command-line task without assuming that a particular tool or language construct is inherently faster.

## 2. Experiment Definition

Each experiment must state:

- Problem and precise expected behavior.
- Implementations under comparison.
- Input format and dataset size.
- Correctness conditions and edge cases.
- Commands used to measure performance.
- Repetition count and warm-up policy.
- Machine, OS, kernel, shell, and tool versions.

## 3. Correctness Before Performance

Before timing, compare outputs byte-for-byte when the output format permits. If output ordering is intentionally different, define and apply a documented normalization step. Inputs, work performed, and error semantics must be equivalent.

## 4. Dataset Strategy

Use both representative system files (where appropriate) and synthetic fixtures. Planned scale points include 1,000, 100,000, and 1,000,000 records. Keep dataset generation scripts and deterministic seeds with the experiment code. Never publish sensitive host data as a benchmark dataset.

## 5. Measurements

Collect, where relevant:

- Wall-clock time (real/elapsed).
- User and system CPU time.
- Maximum resident set size (RSS).
- Process count and selected system-call/I/O observations when needed.
- Repeated-run distribution, not just one mean.

Use Hyperfine for repeated timing and GNU Time for resource metrics. Use Strace or Perf only when the question requires lower-level diagnosis and the measurement overhead is acknowledged.

## 6. Execution Controls

- Record VM resource allocation and background load.
- Keep software versions fixed within a comparison.
- Use warm-up runs where caching or initialization matters.
- Randomize implementation order when order effects are plausible.
- Run enough repetitions to characterize variability.
- Report medians and dispersion; explain outliers rather than silently deleting them.

## 7. Code Quality Evaluation

Performance is only one dimension. Also assess correctness, readability, complexity, portability, dependencies, maintainability, and behavior on empty input, unusual filenames, and permission errors.

## 8. Result Storage

- `raw-data/`: original output from measurement tools plus a metadata file.
- `analysis/`: reproducible processing and chart-generation code.
- `reports/`: final reviewed interpretation and charts.

Never edit raw measurement output manually. If an analysis changes, rerun it from the stored raw data.

## 9. Reporting Template

Each report should contain: objective, environment, implementations, dataset, correctness checks, measurement commands, raw-data references, statistical summary, code-quality review, limitations, and context-specific conclusion.
