# Upstream sync

`UPSTREAM_COMMIT` is the commit of storytold/gridcraft that ADD Grid was last taken from
(GridCraft 0.19.1). The weekly sync reads it, renames the newer upstream changes the same way
and merges them, then moves it forward.

## Renames

| Upstream | ADD Grid |
|---|---|
| GridCraft, Gridcraft, GRIDCRAFT (display name, any casing) | ADD Grid |
| `gridcraft` (binaries, packages, folders, kebab ids, MCP server name) | `add-grid` |
| `gridcraft_` / `_gridcraft` / `gridcraft::` (Rust crate names, snake ids, log targets; log-filter directives use `add_grid*`) | `add_grid_` / `_add_grid` / `add_grid::` |
| `GridCraft<Name>`, `Gridcraft<Name>`, `…::GridCraft` (identifiers, WiX ids) | `AddGrid<Name>`, `…::AddGrid` |
| `gridcraft<Name>` (camelCase) | `addGrid<Name>` |
| `GRIDCRAFT_` (environment variables, e.g. `GRIDCRAFT_BUILD_CHANNEL`, `GRIDCRAFT_NO_PREFS`) | `ADD_GRID_` |
| Windows registry classes `GridCraft.Workbook`, `GridCraft.TextData` | `AddGrid.Workbook`, `AddGrid.TextData` (a class name takes no space) |
| `ai.storyteller.gridcraft` (bundle, app and desktop id, `.nightly-v1` included) | `com.addindividualsolutions.add-grid` |
| storytold/gridcraft (any case), getartcraft.com/apps/gridcraft | DanielPierre2023/add-grid |
| storytold/craft-libs (Cargo.toml, Cargo.lock) | DanielPierre2023/craft-libs, same revision |
| `CARGO_BIN_EXE_gridcraft…` | `CARGO_BIN_EXE_add-grid…` (Cargo keeps the dash) |
| `Programs\ArtCraft\GridCraft`, MSI suite folder `ArtCraft` | `Programs\ADD\ADD Grid`, `ADD` |
| "ArtCraft Launcher" | "ADD Launcher" |
| Manufacturer / vendor / developer Learning Machines LLC, registry key `Software\GridCraft` | ADD Individual Solutions Ltd, `Software\ADD Grid` |
| the default author and user name "GridCraft User", the document property `Application` "GridCraft" | "ADD Grid User", "ADD Grid" (shown to the user; nothing reads them back) |

"a ADD" in English text becomes "an ADD". The WiX UpgradeCode and the `AddGridApp` component GUID
are ADD Grid's own and must never take upstream's values, so ADD Grid installs beside GridCraft.

### The name has a space

Upstream's display name and binary name fold to the same word (`GridCraft` → `gridcraft`).
"ADD Grid" and `add-grid` do not, so every place that derived one from the other by changing case
needs care after a sync:

- quote "ADD Grid" in shell scripts (`packaging/macos/nightly-lib.sh`);
- log targets are Rust module paths, so a log line and a filter directive name `add_grid`, not
  `add-grid` (`apps/add-grid/src/logging/tests.rs`); the log file is `add-grid.log`;
- an environment-variable prefix takes the underscore (`ADD_GRID_…`);
- `packaging/linux/nightly-tar-launch.sh` is pinned by hash
  (`TAR_LAUNCHER_SHA256` in `packaging/linux/nightly-linux-launch-tests.py`): the pinned bytes
  are upstream's with the binary name, the profile id and "ADD Launcher" in one comment. When
  upstream changes the launcher, rename it the same way and pin the new hash;
- data-folder fences name `ADD Grid` on Windows and macOS and `add-grid` on Linux
  (`apps/add-grid/src/profile_root.rs`, `app_dirs.rs`).

## Kept as upstream wrote them

Workbooks, pages and the shared craft-libs crates depend on these:

- file types: `.xlsx`, `.xlsm`, `.xls`, `.csv` and the native JSON workbook (`.json`, `.scjson`)
  carry no app name, and the file associations are unchanged;
- what ADD Grid writes into an XLSX workbook for itself, so a workbook saved by either program
  opens whole in the other: the equation marker `gridcraft:latex:` in a drawing's description
  (`crates/xlsx/src/drawing.rs`), the extension namespaces
  `https://github.com/storytold/gridcraft/ns/pivot/2026` (`crates/xlsx/src/pivot.rs`) and
  `https://gridcraft.app/ns/spreadsheetml/2026/filter` (`crates/xlsx/src/sheet_write/parts.rs`),
  `<fileVersion appName="gridcraft"/>` (`crates/xlsx/src/write.rs`), and the Solver's hidden
  defined names `gridcraft_solver_evals` and `gridcraft_solver_stall`
  (`crates/engine/src/cmd/solver/model.rs`). The rename script protects these spellings; after a
  sync, check that no new marker of this kind was renamed (the `crates/xlsx` and Solver tests
  fail when one is);
- the native JSON workbook format lives in craft-libs' `craft-gridcraft-format` crate, which
  also words the "not a GridCraft JSON workbook" error (`crates/engine/tests/golden/bad.error.txt`
  holds that text as the library writes it);
- the web page API: `window.gridcraft` (`const APP` in `apps/add-grid-web/src/api.rs` and
  `host.rs`), so pages written against upstream keep driving the web build;
- the ADD Launcher's on-disk layout: the `ArtCraftLauncher` directory literals in
  `apps/add-grid/src/profile_root.rs` and `xdg-data/ArtCraft/versions` in the Flatpak manifests
  (the launcher's own folder names, not this app's);
- other storytold repositories: storytold/egui and storytold/winit (URLs unchanged at upstream's
  revisions), storytold/craft-fonts in upstream's docs and messages, craft-contrib, and links to
  numbered upstream issues and pull requests;
- authorship: "GridCraft contributors" in ATTRIBUTION.md, the licences, NOTICE and
  `docs/contributors.md`; upstream's screenshots in `docs/images/` (taken of GridCraft before the
  rename).

## Not taken from upstream

- The ArtCraft brand: `docs/brand/`, the Discord links (About, the macOS Help menu's "Join the
  ArtCraft Discord…" item, the catalogs' row for it) and the Discord, getartcraft.com, SonarCloud,
  CodeRabbit and "Crafting Apps" parts of the README.
- The placeholder ledger-page icon: `assets/app-icon/` is the ADD mark with the GRID label
  (`add-grid.svg`, `add-grid-small.svg`), rendered by `packaging/icons.sh` (resvg; the Nightly
  variants are the same artwork on a deeper tile); upstream's `packaging/nightly-icons.py`,
  `add-grid-nightly.svg` and `nightly-provenance.json` are gone. The macOS DMG background
  (`packaging/macos/dmg/`) is retitled and recoloured, and its TIFF and Finder layout are
  regenerated from it.
- Upstream's workflows (`.github/workflows/*`), `.github/dependabot.yml`, the nightly-signing
  policy and Linux public key, their contract test (`packaging/nightly-release-tests.py`, and
  its line in `packaging/nightly-tests.py`), `docs/nightly-release-preparation.md` and
  `sonar-project.properties`. CI is `.github/workflows/build.yml`.
- `omastore.toml` lists the Linux tarballs upstream publishes. This fork publishes Windows builds
  only, so nothing reads the file; it is kept, renamed, for when Linux builds are published.
- LICENSE-MIT, NOTICE, README.md, AGENTS.md's "This repository" section, ATTRIBUTION.md's
  policy paragraph and icon rows, `assets/app-icon/README.md` and `LICENSE.txt`, and the head of
  `docs/releasing.md` carry ADD's own text: merge upstream changes into them by hand.

## ADD's own additions

- Self-update from this repository's releases, with the ADD icon, navy accent, developer and
  bundle id (`UPDATE_APP` in `crates/ui-egui/src/lib.rs`, in place of upstream's
  `craft_update::suite::GRIDCRAFT`); the Windows version resource's CompanyName and
  LegalCopyright (`apps/add-grid/build.rs`).
- About: "ADD Individual Solutions Ltd's version of GridCraft by the ArtCraft team." and a
  "Report a problem" link to this repository's issues (`crates/ui-egui/src/dialogs/about.rs`);
  the macOS Help menu's "ADD Grid on GitHub" and "Report a Problem…" items
  (`apps/add-grid/src/native_menu.rs`).
- Romanian (`crates/ui-egui/src/i18n/ro.rs`) covers every key of the other catalogs. When
  upstream adds English strings, add their Romanian rows (`cargo xtask i18n-report` lists the
  gaps, 50 per language at a time).
- The Windows MSI installs under the `ADD` suite folder with its own upgrade code and component
  GUID (`packaging/windows/add-grid.wxs`, `install-policy.json`, `install-policy.wxi`), and the
  profile-root fences follow those folders (`apps/add-grid/src/profile_root.rs`).
- The build needs ADD's craft-fonts copy for one test: CI checks out DanielPierre2023/craft-fonts
  at the pinned commit and sets `CRAFT_FONTS_DIR` (`.github/workflows/build.yml`).
