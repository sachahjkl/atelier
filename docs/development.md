# Development

## The tools

- Linux: `nix develop` gives Formula (pinned), prebuilt `trame_native`, sway (the pictures), `gh`, `curl`, `jq`, `patchelf`, and `libwebp`.
- Windows: Formula (pinned in `ext/gui_toolkit/.github/actions/setup-formula`), Visual Studio's C++ tools (`lld-link`), `gh` and `curl` on the PATH (`trame build_native` fetches the prebuilt native library; Rust is needed only to rebuild it locally with `TRAME_NATIVE_BUILD_LOCAL=1`).

Every step is a command of `tools/ateliertool`:

    mkdir -p build
    formula build --emit-obj --collection trame=ext/gui_toolkit/src --collection vendor=ext/gui_toolkit/vendor tools/ateliertool -o build/ateliertool.o
    cc -no-pie build/ateliertool.o -lm -ldl -lpthread -o build/ateliertool
    rm -f build/ateliertool.o
    ./build/ateliertool <command>

`TRAME=<folder>` builds against another checkout of Trame (`gui_toolkit`, its root).

## The program and the bundle

`ateliertool build` makes `build/atelier`, which carries no programs. `ateliertool bundle` makes
`build/bundle-<platform>.zip` from the programs' latest releases (`gh` reads them; set `GH_TOKEN` in a CI). Run the
program on it:

    build/atelier --bundle build/bundle-linux-x64.zip
    build/atelier --bundle build/bundle-linux-x64.zip --demo --step licences    # made-up states, nothing runs

`ateliertool package` writes the release's file: `build/dist/atelier-<version>-<platform>`, the release build with the
bundle after it, and its `.sha256`. A Windows file is made on Windows.

With `UPDATE_SIGNING_KEY` set, `package` also writes `build/dist/update-<platform>.json` and its `.sig`: the update
manifest of that whole file, which the installed ateliers read. `package <version>` (a release) refuses to run without
the key. The key pair:

    ateliertool update keygen <file outside the repository>   # prints the public key: src/update/product.fm
    ateliertool update pubkey                                 # the public key of $UPDATE_SIGNING_KEY
    ateliertool update verify build/dist/update-linux-x64.json -

The private key (the file's text) is the repository's secret `UPDATE_SIGNING_KEY`.

## The window during development

`build/atelier --bundle build/bundle-linux-x64.zip` is a full Atelier: its settings are in
`$XDG_CONFIG_HOME/FromentSoftware/Atelier`, and one Atelier runs at a time (a debug build has its own instance).
`--demo` owns no instance and writes no settings.

## A program in the suite

A program joins the suite with one line in `tools/ateliertool/programs.fm`. Its release must have:

- the single file that its updater downloads, named by `update-<platform>.json` (or `update-<platform>-stable.json`);
- a Linux archive `<slug>-<version>-linux-x64.tar.gz` whose files beside the program are its licences;
- `assets/logo_64.png` in its repository at the release's tag;
- `--install` and `--status` from Trame's `trame:setup`; `Setup_Options.quit` too, so that atelier closes the program
  cleanly before it installs it (without it, atelier ends the program's process).

## A release

`ateliertool ship patch` (or `minor`, `major`) assembles the changelog's fragments, commits, tags and pushes. The tag
starts `.github/workflows/release.yml`: on Linux and on Windows, `ateliertool package <tag>`, then the GitHub release
with both files.

## The pictures

`ateliertool shots` starts atelier with `--demo` on each step in a sway nobody sees, then opens its settings and its
command palette, and writes `docs/screenshots/` and `site/img/`.
