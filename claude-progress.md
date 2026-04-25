# claude-progress.md

Per-session handoff. Update at session end.

## Current State
- Forked clone. Remotes: `origin = https://github.com/vmcintos/SillyTavern.git`, `upstream = https://github.com/SillyTavern/SillyTavern.git`.
- Branch `release` tracks `origin/release` (HEAD `004f1336e`).
- Task-branch workflow installed: `scripts/new-task-branch.sh`, `.githooks/pre-push`, `core.hooksPath = .githooks`. Upstream `CONTRIBUTING.md` left intact.
- Layered project metadata (untracked, none exist upstream): `CLAUDE.md`, `architecture.md`, `decisions.md`, `brand.md`, `claude-progress.md`.
- Verified: `npm install` succeeds (827 packages, postinstall ran), `npm start` boots on `127.0.0.1:8000` (root returns HTTP 200, ~730 KB).

## Last Session (2026-04-25)
- Ran `/begin` → Setup; bootstrapped a fresh project under `sillytavern/`.
- User clarified intent: clone of upstream SillyTavern → fork.
- Stashed metadata docs to `/tmp/sillytavern-bootstrap/`.
- Wiped bootstrap dir, cloned `SillyTavern/SillyTavern`, restored metadata docs.
- Created GitHub fork at `vmcintos/SillyTavern`; configured `origin` (fork) / `upstream` (canonical) remotes.
- Re-ran `scaffold-task-branch.py`; it auto-skipped the existing `CONTRIBUTING.md`.
- Verified clone boots end-to-end via `npm install && npm start`.
- Updated `CLAUDE.md` and `architecture.md` to reflect the real Node/Express + vanilla-JS stack.

## Next Priorities
- Record clone-vs-fork rationale in `decisions.md`.
- Decide on a working branch policy — branch from `staging` (upstream dev) or from `release`? Use `scripts/new-task-branch.sh` to create the first feature branch.
- Decide whether to commit the metadata docs (`CLAUDE.md`, etc.) to `origin` (your fork) or keep them gitignored locally. Recommendation: commit on a `meta/claude-context` branch so they don't pollute upstream-tracking branches.
- Pull upstream regularly: `git fetch upstream && git merge upstream/release` (or `upstream/staging`).

## Known Issues
- None.
