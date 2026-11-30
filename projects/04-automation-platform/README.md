# 04 — Infrastructure Audit Automation Platform

**Status: Planned — implementation has not started.**

## Purpose

Extend local Linux auditing to controlled, repeatable infrastructure workflows. The audit logic should remain separate from the orchestration layer.

## Planned Components

- SSH-based remote audit execution.
- Scheduled local audits using Cron and appropriate log retention.
- Ansible inventory, playbooks, variables, and roles for multi-host orchestration.
- CI workflows for static analysis and automated tests.

## Design Principles

- Prefer SSH keys and explicit host inventories.
- Preserve remote exit status and report connection failures clearly.
- Avoid unnecessary privilege escalation.
- Keep audit operations read-only unless a separately reviewed operation requires changes.
- Make schedules, logs, and retention explicit.
- Use CI to validate code; do not treat CI as a substitute for runtime testing on target systems.

## Not Yet Implemented

No remote execution, Cron job, Ansible playbook, or GitHub Actions workflow is currently claimed as complete.

## Next Design Milestone

Define a remote execution contract: inventory format, command interface, timeout behavior, exit-code mapping, credential handling, and result format.
