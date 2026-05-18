# Porting Backlog

## Priority Legend
- P0: Blocks foundational planning
- P1: High-value analysis tasks
- P2: Nice-to-have

## Tracking Rules
- Status values: `TODO`, `IN_PROGRESS`, `BLOCKED`, `DONE`.
- `DONE` requires an evidence path that exists and supports the completion claim.
- `BLOCKED` requires the blocker and next action to be visible in the task issue or this table.
- The `GitHub Issue` column is `Uncreated` until a numbered issue exists; replace it with `#123` after issue creation.
- Tracking conventions and project field definitions live in `ROADMAP_TRACKING.md`.

## Items
| ID | Priority | Workstream | Roadmap Phase | Task | Owner | Environment | Status | Depends On | GitHub Issue | Evidence | Next Action |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| P0-DEP-001 | P0 | Baseline | Phase 0 | Build dependency inventory from `Packages/manifest.json` and locked versions. | Team | Planning | DONE | None | Uncreated | `docs/analysis/CODEBASE_AUDIT_2026-03-11.md` | Use inventory as input to modernization baseline selection. |
| P0-CODE-001 | P0 | Codebase | Phase 0 | Document platform-specific code paths for HoloLens, Oculus, desktop, and web. | Team | Planning | DONE | P0-DEP-001 | Uncreated | `docs/analysis/CODEBASE_AUDIT_2026-03-11.md` | Use coupling notes to scope the XR interaction layer. |
| P0-GAP-001 | P0 | Platform | Phase 1 | Create platform gap matrix with current-state assessment. | Team | Planning | DONE | P0-CODE-001 | Uncreated | `docs/analysis/PLATFORM_GAP_MATRIX.md` | Feed blockers into Quest 3 baseline and milestone planning. |
| P0-BASE-001 | P0 | Baseline | Phase 2 | Choose the modernization baseline for a Quest 3 first, OpenXR-aligned port. | Team | Planning | TODO | P0-GAP-001 | Uncreated | `docs/decisions/ADR-quest3-openxr-modernization-baseline.md` | Compare Unity, package, and XR plugin baseline options; record decision. |
| P0-XR-001 | P0 | XR Architecture | Phase 2 | Define a platform-neutral XR interaction layer to replace direct MRTK and `OVRInput` coupling. | Team | Planning | TODO | P0-BASE-001 | Uncreated | `docs/analysis/XR_INTERACTION_LAYER_PLAN.md` | Define input, pointer/raycast, menu invocation, and haptics contracts. |
| P0-ASSET-001 | P0 | Assets | Phase 1 | Inventory serialized MRTK dependencies across scenes and prefabs. | Team | Unity project | TODO | P0-CODE-001 | Uncreated | `docs/research/SERIALIZED_MRTK_DEPENDENCY_INVENTORY.md` | Scan scenes, prefabs, and serialized assets; record blocker locations. |
| P1-BUILD-001 | P1 | Build | Phase 2 | Identify build pipeline constraints and required toolchains for Quest-first development. | Team | Unity project | TODO | P0-BASE-001 | Uncreated | `docs/research/QUEST_BUILD_PIPELINE_CONSTRAINTS.md` | Capture Unity, Android, OpenXR, and headset toolchain constraints. |
| P1-SETTINGS-001 | P1 | Project Settings | Phase 2 | Validate Android/XR loader settings and current project settings against the target Quest workflow. | Team | Unity project | TODO | P1-BUILD-001 | Uncreated | `docs/analysis/QUEST_XR_SETTINGS_VALIDATION.md` | Compare settings against the chosen Quest workflow and log gaps. |
| P1-REPO-001 | P1 | Repository | Phase 2 | Decide how to treat committed generated artifacts under `Build-AWS/` during active development. | Team | Repository | TODO | P0-GAP-001 | Uncreated | `docs/decisions/ADR-build-aws-generated-artifacts.md` | Decide retain, remove, or archive policy and the implementation path. |
| P1-TEST-001 | P1 | Testing | Phase 2 | Expand automated coverage around shared simulation, pin, and network behavior before major XR refactors. | Team | Unity project | TODO | P0-XR-001 | Uncreated | `docs/analysis/MIGRATION_TEST_COVERAGE_PLAN.md` | Identify test seams and first coverage targets before XR refactors. |
| P1-MILE-001 | P1 | Milestone | Phase 2 | Define the acceptance checklist for the first Quest 3 playable milestone. | Team | Planning | TODO | P0-XR-001, P1-SETTINGS-001 | Uncreated | `docs/roadmap/QUEST3_PLAYABLE_ACCEPTANCE.md` | Define build, run, interaction, and performance evidence requirements. |
| P2-SCOPE-001 | P2 | Product Scope | Phase 3 | Reassess WebGL and desktop product scope after the Quest-first XR baseline is stable. | Team | Planning | TODO | P1-MILE-001 | Uncreated | `docs/roadmap/PLATFORM_SCOPE_REASSESSMENT.md` | Revisit scope after Quest baseline validation evidence exists. |
