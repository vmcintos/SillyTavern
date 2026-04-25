# Decisions — sillytavern

Rationale for non-obvious choices in this fork.

| Decision | Rationale | Date | Status |
|----------|-----------|------|--------|
| Standalone fork — no upstream tracking | Want a private workspace with full freedom to layer on metadata (`CLAUDE.md` etc.) and local edits without juggling rebases against `SillyTavern/SillyTavern`. Trade-off: we don't get upstream bug fixes for free. | 2026-04-25 | accepted |
| Default branch stays `release` (not `main`) | Match upstream's branch name so a future re-add of `upstream` and `git pull --rebase upstream release` still works if we ever change our minds. | 2026-04-25 | accepted |
| Commit project metadata to repo | `CLAUDE.md`, `architecture.md`, `brand.md`, `decisions.md`, `claude-progress.md` are work artifacts; tracking them in git makes them survive clones and shareable across machines. | 2026-04-25 | accepted |
| Task-branch hooks installed | `.githooks/pre-push` blocks pushes to `release` directly; forces feature work onto branches via `scripts/new-task-branch.sh`. | 2026-04-25 | accepted |
