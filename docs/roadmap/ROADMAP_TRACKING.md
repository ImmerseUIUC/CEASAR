# Roadmap Tracking Model

## Purpose
CEASAR now uses the roadmap backlog as the operational ledger for porting work and GitHub Issues/Projects as the human-facing tracking layer.

This model is adapted from `C:\Users\jmetz2\Documents\agentic-project-ops-template` at `main` commit `54c0fc7`.

## Source Of Truth
- Roadmap ledger: `docs/roadmap/PORTING_BACKLOG.md`
- Human-owned project status: GitHub Project field `Status`
- Completion evidence: the `Evidence` path in the backlog row and linked issue
- Exceptions and scope-shaping choices: `docs/decisions/DECISION_LOG.md` or ADR files
- Session continuity: `HANDOFF.md`

The local backlog should be updated before or with GitHub issue/project status changes. GitHub gives the team a board; the markdown ledger keeps the work auditable in the repo.

## Task IDs
Use this format:

```text
<Priority>-<Workstream>-<Sequence>
```

Examples:
- `P0-ASSET-001`
- `P1-BUILD-001`
- `P2-SCOPE-001`

Issue titles should begin with the task ID:

```text
[P0-ASSET-001] Inventory serialized MRTK dependencies across scenes and prefabs
```

## Status Policy
Allowed status values:
- `TODO`
- `IN_PROGRESS`
- `BLOCKED`
- `DONE`

Status rules:
- `DONE` requires an evidence path that exists and supports the completion claim.
- `BLOCKED` requires blocker details and a concrete next action.
- Issues may be closed only after the backlog row, evidence artifact, and project status agree.
- If the task changes scope, update the issue and backlog row in the same session.

## GitHub Project
Recommended project name: `CEASAR Roadmap`

Recommended fields:

| Field | Type | Values |
| --- | --- | --- |
| Status | Single select | `TODO`, `IN_PROGRESS`, `BLOCKED`, `DONE` |
| Priority | Single select | `P0`, `P1`, `P2` |
| Workstream | Single select | `Baseline`, `Codebase`, `Platform`, `Assets`, `XR Architecture`, `Build`, `Project Settings`, `Repository`, `Testing`, `Milestone`, `Product Scope` |
| Roadmap Phase | Single select | `Phase 0`, `Phase 1`, `Phase 2`, `Phase 3` |
| Evidence Path | Text | Repo-relative path from the backlog row |
| Depends On | Text | Task IDs from the backlog row |
| Target Platform | Single select | `Quest 3`, `OpenXR`, `Desktop`, `WebGL`, `Cross-platform` |

Recommended views:
- `Board by Status`
- `P0 Planning`
- `Blocked Work`
- `Quest 3 Milestone`
- `Evidence Audit`

## Issue Labels
Create these base labels:
- `roadmap`
- `p0`
- `p1`
- `p2`
- `workstream:baseline`
- `workstream:codebase`
- `workstream:platform`
- `workstream:assets`
- `workstream:xr-architecture`
- `workstream:build`
- `workstream:project-settings`
- `workstream:repository`
- `workstream:testing`
- `workstream:milestone`
- `workstream:product-scope`

Use Project fields, not labels, as the canonical status mechanism.

## Bootstrap Flow
1. Create the GitHub Project named `CEASAR Roadmap`.
2. Add the fields listed above.
3. Create labels from the label list.
4. Run `scripts/export_roadmap_issues.ps1` to generate issue drafts from `PORTING_BACKLOG.md`.
5. Create issues from the drafts or run the script with `-Apply`.
6. Add created issue numbers to the `GitHub Issue` column.
7. Add each issue to the project and fill project fields from the backlog row.

Draft export:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File scripts\export_roadmap_issues.ps1 -OutputPath $env:TEMP\ceasar-roadmap-issue-drafts.json
```

Issue creation after labels exist:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File scripts\export_roadmap_issues.ps1 -Apply
```

Issue creation plus project item add:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File scripts\export_roadmap_issues.ps1 -Apply -ProjectOwner ImmerseUIUC -ProjectNumber <project-number>
```

## Session Sync Loop
At the beginning of a substantial session:
- Read `HANDOFF.md`.
- Review open `P0` and `BLOCKED` backlog rows.
- Check the matching GitHub Project items if the project exists.

At the end of a substantial session:
- Update changed backlog rows.
- Add or update evidence artifacts.
- Log major decisions.
- Update `HANDOFF.md`.

## Scope Assumptions
| Assumption | Confidence | Validation Plan |
| --- | --- | --- |
| GitHub Issues and Projects are the intended human-facing tracker for CEASAR roadmap execution. | Medium | Validate by creating the first batch of roadmap issues and confirming the board fields match team workflow. |
| The repo-local backlog should remain the auditable operational ledger even after GitHub Project setup. | High | Compare future issue status changes against `PORTING_BACKLOG.md` during session handoffs. |
| Evidence-gated completion from the ops template fits CEASAR porting work. | High | Require each first-wave issue to link an existing or planned evidence document before closing. |
