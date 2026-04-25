# sillytavern — Project Context

> Local clone of upstream [SillyTavern/SillyTavern](https://github.com/SillyTavern/SillyTavern) on the `release` branch. Parent `/Volumes/DLDrive/CLAUDE.md` provides drive-level context; this file is project-scoped.

## What This Is

SillyTavern v1.17.0 — a Node.js/Express server (`server.js`) that proxies to LLM APIs and serves a vanilla-JS browser frontend (`public/`). No build step for the frontend; backend modules live in `src/`. Tests in `tests/` (Node's built-in test runner). ESLint for linting.

## Quick Start

```bash
npm install              # postinstall runs node post-install.js
npm start                # node server.js
npm run start:no-csrf    # disable CSRF (dev only)
npm run debug            # node --inspect server.js
npm run lint             # eslint src/ public/ ./*.js
npm run lint:fix
```

Alternate runtimes: `npm run start:deno`, `npm run start:bun`, `npm run start:electron`.

## Architecture

See `architecture.md`. Quick map:
- `server.js` — Express entry, port/CSRF/auth setup
- `src/endpoints/` — REST handlers grouped by API family (chat, characters, presets, etc.)
- `src/middleware/` — auth, CSRF, whitelist, multer
- `src/electron/` — Electron wrapper
- `public/` — frontend (no bundler; static assets, vanilla JS, jQuery)
- `public/scripts/` — frontend modules
- `data/` — runtime user data (chats, characters, settings)
- `default/` — shipped defaults copied into `data/` on first run
- `plugins/` — server-side plugin host (`plugins.js`, `plugin-loader.js`)
- `tests/` — Node test runner

## Key Files

- `server.js` — main entry
- `src/constants.js` — shared constants
- `src/command-line.js` — CLI flag parsing
- `src/config-init.js` — config bootstrap
- `default/config.yaml` — default config template
- `webpack.config.js` — only used for Electron build

## Conventions

Upstream conventions; observe before changing. See `brand.md` for our project-side notes layered on top.

## Session Continuity

- `claude-progress.md` — per-session handoff
- `decisions.md` — local rationale for our changes (not upstream's)
- `architecture.md` — our annotated map of the codebase

## Gotchas

- Default branch is `release`, not `main` or `master`. The dev branch is `staging`.
- Frontend has **no bundler** (except Electron); edits to `public/scripts/*.js` are picked up on reload.
- Plugins in `plugins/` are loaded at server start; restart after install.
- CSRF is on by default; use `--disableCsrf` only for local debugging.

## Coding Principles (Karpathy)

### 1. Think Before Coding
Surface assumptions and tradeoffs explicitly. State uncertainties rather than hiding them, present multiple interpretations when they exist, and stop to clarify confusion instead of proceeding with assumptions.

### 2. Simplicity First
Write minimal code solving the actual problem. Avoid speculative features, unnecessary abstractions, unrequested flexibility, and error handling for impossible cases. The standard: "Would a senior engineer call this overcomplicated?"

### 3. Surgical Changes
When editing: only modify what's necessary to fulfill the request. Match existing code style, don't refactor unbroken code, and remove only the unused elements that YOUR changes created — not pre-existing dead code.

### 4. Goal-Driven Execution
Transform requests into measurable success criteria. For multi-step work, outline a plan with verification checkpoints. Each step should have a clear verification method. Strong criteria enable independent iteration. Weak criteria ("make it work") require constant clarification.
