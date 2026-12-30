# CI path filters

Heavy workflows use [`dorny/paths-filter`](https://github.com/dorny/paths-filter) with [`.github/path-filters.yml`](../path-filters.yml):

1. Every push still **starts** the workflow (so pull-request `concurrency: cancel-in-progress` can stop an outdated run).
2. A cheap `changes` job decides whether native/E2E/old-arch work is needed.
3. Expensive jobs run only when the matching filter is `true`, or on `workflow_dispatch`.

| Filter | Typical workflows |
|--------|-------------------|
| `native` | Android Build, iOS Build |
| `e2e` | E2E Tests |
| `oldarch` | Old Architecture |
| `interop` | Zip Interop |
| `js` | JS Tests (Jest) |

Documentation (`*.md`, `AGENTS.md`, `CLAUDE.md`, docs-sync script, pre-commit) does **not** match `native` / `e2e` / `oldarch`. `package.json` alone does not trigger native/E2E (it does trigger JS Tests + Zip Interop). Peer bumps that need a native rebuild should include a native/JS file change, or use **Run workflow**.

Playground lockfile-only bumps still run Android/iOS compile jobs (`native`) and skip Maestro E2E plus the RN 0.81 old-arch proof. Library, Maestro, or playground source changes still run E2E. On those E2E runs, iOS Build skips the duplicate Release simulator compile; E2E iOS is the compile proof. macOS jobs for the same ref queue on `rnza-macos-<ref>` with `queue: max` and run one at a time. Android Build still runs, because E2E Android builds `x86_64` only.
