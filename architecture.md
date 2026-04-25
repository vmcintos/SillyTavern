# Architecture — sillytavern

> Local annotated map of [SillyTavern](https://github.com/SillyTavern/SillyTavern) v1.17.0. Refresh as we make changes.

## Module Map

```
sillytavern/
├── server.js                     Express entry — port, auth, CSRF, static, routes
├── post-install.js               Postinstall hook (data/, default config)
├── recover.js                    Account recovery utility
├── plugins.js / plugin-loader.js Server plugin host
├── webpack.config.js             Electron build only
├── src/
│   ├── command-line.js           CLI flag parser (yargs)
│   ├── config-init.js            config.yaml bootstrap
│   ├── constants.js              Shared constants (paths, defaults)
│   ├── express-common.js         Shared Express helpers
│   ├── additional-headers.js     Static asset headers (CSP etc.)
│   ├── healthcheck.js            /health endpoint
│   ├── prompt-converters.js      LLM prompt format adapters
│   ├── character-card-parser.js  PNG character-card metadata parsing
│   ├── charx.js                  CharX (V3) character format
│   ├── byaf.js                   BYAF format support
│   ├── png/                      PNG chunk read/write helpers
│   ├── git/                      isomorphic-git wrappers
│   ├── jimp.js                   Image-processing wrapper
│   ├── fetch-patch.js            Node fetch shim (proxy/agents)
│   ├── endpoints/                REST handlers (chat, characters, presets, …)
│   ├── middleware/               auth, CSRF, whitelist, multer, etc.
│   └── electron/                 Electron wrapper
├── public/
│   ├── index.html / login.html   Single-page entry points
│   ├── script.js                 Bootstrapper
│   ├── style.css / css/          Stylesheets
│   ├── lib/  lib.js              Vendored libraries (jQuery, etc.)
│   ├── scripts/                  Frontend modules (vanilla JS, jQuery)
│   ├── locales/                  i18n strings
│   ├── img/  webfonts/  sounds/  Static assets
│   └── manifest.json             PWA manifest
├── tests/                        Node test runner (built-in)
├── default/                      Shipped defaults copied to data/ on first run
├── data/                         Runtime user data (chats, characters, settings)
├── plugins/                      Server-side plugins (load order matters)
├── docker/  Dockerfile           Container bits
├── colab/                        Google Colab notebooks
├── backups/                      Auto-rotated user-data backups
├── Start.bat / start.sh          Convenience launchers
└── Update*.bat / *.cmd           Self-update scripts (Windows)
```

## Data Flow

```
Browser (public/) ──HTTP──> server.js ──> src/middleware (auth/CSRF) ──> src/endpoints/* ──> upstream LLM API
                                                                       └──> data/ (filesystem persistence via node-persist)
```

User content (chats, characters, presets) lives on disk under `data/`; no SQL database. Plugins can register additional Express routes during `plugin-loader.js` boot.

## Key Interfaces

- **HTTP API**: `src/endpoints/*.js` — each file mounts under `/api/...`. Auth via cookie-session + CSRF token. See `server.js` for the route table.
- **CLI**: `node server.js [flags]` — flags defined in `src/command-line.js` (`--port`, `--listen`, `--disableCsrf`, `--global`, …).
- **Plugin API**: `plugin-loader.js` exports a registry; plugins in `plugins/` export an `init(router)` style hook.
- **Frontend ↔ Backend**: REST + Server-Sent Events for streaming completions.

## External Dependencies

Runtime stack (see `package.json`):
- **Express 4** — HTTP server
- **handlebars** — template engine for prompt assembly
- **node-persist** — JSON-on-disk store
- **isomorphic-git** — git ops (chat history, plugin updates)
- **multer** — multipart uploads (character cards, images)
- **jimp** — image processing (avatar/card processing)
- **helmet, cors, csrf-sync, rate-limiter-flexible** — security middleware
- **chevrotain** — parser combinators (regex/macro engine)

Optional runtimes: **Deno**, **Bun**, **Electron** (each has a dedicated start script).

## What's Ours vs Upstream

This is a clone, not a fork yet. Treat `src/` and `public/` as upstream; record local divergence in `decisions.md` and link any patches from `claude-progress.md`.
