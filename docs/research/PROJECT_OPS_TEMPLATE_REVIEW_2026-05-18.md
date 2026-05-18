# Project Ops Template Review

## Date
2026-05-18

## Scope
Reviewed the sibling `agentic-project-ops-template` repository for issue and project tracking patterns that can support CEASAR roadmap execution.

## Sources
- Repository: `C:\Users\jmetz2\Documents\agentic-project-ops-template`
- Remote: `https://github.com/Immerse-UIUC/agentic-project-ops-template.git`
- Branch: `main`
- Commit: `54c0fc7`
- Reviewed files:
  - `README.md`
  - `docs/process/operating-model.md`
  - `docs/templates/tasks.md`
  - `docs/templates/github-bootstrap.md`
  - `docs/templates/program-conventions.md`
  - `docs/templates/xr/tasks-xr.md`
  - `examples/cloudxr-deployment/tasks.md`

## Findings
- The portable tracking pattern is a small evidence-gated task ledger with stable task IDs, explicit owners, dependencies, evidence paths, and next actions.
- The template separates human-owned status from operational evidence. For CEASAR, GitHub Project status should be the human-facing board field while `docs/roadmap/PORTING_BACKLOG.md` remains the repo-local audit ledger.
- The template recommends narrow status values: `TODO`, `IN_PROGRESS`, `BLOCKED`, and `DONE`.
- GitHub issue titles should include the task ID so future automation can map issues back to the roadmap ledger.
- Automation should stay thin until the manual workflow stabilizes. For CEASAR, issue draft export is useful now; bidirectional project sync can wait until the first board has real usage.
- The XR-specific template confirms that CEASAR should keep delivery lane, endpoint, branch, and validation evidence distinct during Quest/OpenXR planning.

## Confidence
High. The reviewed template files are generalized process artifacts and map directly onto the current CEASAR roadmap/backlog structure.

## Open Questions
- Should GitHub Projects become the only human-owned status surface, or should status also remain manually visible in the markdown backlog?
- Who will own final status transitions for roadmap issues after the initial issue batch is created?
- Should issue creation be done manually from drafts first, or through `scripts/export_roadmap_issues.ps1 -Apply` after labels and project fields exist?

## Follow-ups
- Create the `CEASAR Roadmap` GitHub Project and base labels.
- Export issue drafts from the updated backlog and create first-wave issues.
- Replace `Uncreated` values in `PORTING_BACKLOG.md` with created issue numbers.
