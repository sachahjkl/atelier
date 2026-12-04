# atelier

Atelier is the installer and updater for Froment Software desktop applications.
It is written in pure Formula on the `ext/gui_toolkit` submodule (`--collection gt=ext/gui_toolkit/src`).

Read first: [README.md](README.md), [src/md/README.md](src/md/README.md), [docs/development.md](docs/development.md).

## Build and test

Every automation step is a command of `tools/ateliertool` (`ateliertool help` lists them):

- Linux: enter `nix develop` first (`flake.nix` provides pinned `formula`, `ateliertool`, runtime libraries, and `prek`).
- `./build.sh [--release]` (or `build.bat`) builds `tools/ateliertool` and compiles `build/atelier` (`build/atelier.exe` on Windows).
- `formula --collection gt=ext/gui_toolkit/src --out build build build.fm` builds a static Linux ELF64 executable (`--release` for optimized, `--target windows` for Windows x86-64 PE32+).
- `./build/atelier --headless-test` verifies UI rendering, wizard flow, French i18n, and debug panels without opening a window.
- `ateliertool check` checks `CHANGELOG.md`, `changelog.d/`, `ROADMAP.md`, `APP_VERSION` in `src/types.fm`, and runs all Formula tests in `tests/`.
- `ateliertool test [--release]` runs the Formula test suites (`tests/test_atelier.fm` and `tests/test_parity.fm`).
- `ateliertool site build site _site` builds and verifies the static website and every internal link.
- `ateliertool changelog <check|preview|new|section|assemble>` manages `changelog.d/` fragments.
- `ateliertool release <patch|minor|major|x.y.z>` bumps `APP_VERSION`, assembles `CHANGELOG.md`, tags, and pushes.
- `ateliertool version [-short]` prints `APP_VERSION` from `src/types.fm`.
- `ateliertool programs` lists the Froment Software suite programs carried by Atelier.
- `nix flake check` runs `pre-commit` (`prek`: `alejandra`, `deadnix`, `statix`) and all Formula tests in debug and release modes plus `atelier --headless-test`.

## Rules

- Each program in the suite installs itself with `--install` and answers `--status` (`gt:setup`). Atelier never installs a program in its own way.
- Put shared code needed by more than one program in `gui_toolkit` with docs, tests, and a changelog fragment, then update `ext/gui_toolkit`.
- Write every user-visible change as one fragment in `changelog.d/`. Never edit `CHANGELOG.md` by hand.
- Tests never install anything into the user's home directory: they write to scratch folders only.
- Automation is a command of `tools/ateliertool`, never a shell, batch, PowerShell, Python, or Node script (`build.sh` and `build.bat` stay thin shortcuts).
- Write comments and commit messages in English. Comments say why.
- Commits use author and committer `sachahjkl <sacha@sacha.house>`, with no attribution trailer and no session link.

## Changelog

- `CHANGELOG.md` follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/) and semantic versioning. Never edit it by hand.
- Write each user-visible change as one fragment in `changelog.d/` in the same commit: `<yyyymmdd-hhmmss>-<subject>.md`, line 1 `type: <Added|Changed|Deprecated|Removed|Fixed|Security>`, an empty line, then one entry starting with a bold summary describing what changed for the user.
- `ateliertool changelog check` and `ateliertool check` verify fragments, `CHANGELOG.md`, and `ROADMAP.md`.

## Roadmap

- `ROADMAP.md`, beside `CHANGELOG.md`, holds Atelier's planned work: `# Roadmap`, then `## Now`, `## Next`, and `## Later`, each as a list. Each entry starts with a bold summary followed by one or two sentences on what it gives the user. No dates, no front matter.
- When work is done, remove its entry in the same commit as its changelog fragment.
- Put work that touches several programs in `gui_toolkit/ROADMAP.md`.
- `ateliertool check` checks `ROADMAP.md` format together with the changelog.

## Intent

This project follows <https://srcmd.org>, with the Markdown in `src/md`. Read `src/md/README.md` first.

- Change the intent first, then derive the code and tests. A design change updates its intent file in the same commit.
- Record what the code does not show: purpose, design decisions, refused alternatives, and subtle points.
- `src/md/README.md` lists every other file of the folder in its `## File Index`.
- Keep user documentation and developer how-tos in `docs/`; link to them from `src/md`.
