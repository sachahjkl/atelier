# Development

## The tools

- Linux: `nix develop` gives Formula (pinned), prebuilt `trame_native`, sway (the pictures), `gh`, `curl`, `jq`, `patchelf`, and `libwebp`.
- Windows: Formula (pinned in `ext/trame/.github/actions/setup-formula`), Visual Studio's C++ tools (`lld-link`), `gh` and `curl` on the PATH (`trame build_native` fetches the prebuilt native library; Rust is needed only to rebuild it locally with `TRAME_NATIVE_BUILD_LOCAL=1`).
- macOS: Apple Silicon with macOS 13 or later. Use the pinned Darwin-capable Formula, the Xcode Command Line Tools,
  and Rust for `aarch64-apple-darwin`. See [Build for Apple Silicon](../ext/trame/docs/macos-build.md).

Every step is a command of `tools/ateliertool`. On Linux, build the tool with:

    mkdir -p build
    formula build --emit obj --collection trame=ext/trame/src --collection vendor=ext/trame/vendor tools/ateliertool -o build/ateliertool.o
    cc -no-pie build/ateliertool.o -lm -ldl -lpthread -o build/ateliertool
    rm -f build/ateliertool.o
    ./build/ateliertool <command>

`TRAME=<folder>` builds against another checkout of Trame (`trame`, its root).

## The macOS catalogue

Build the tool and the application on an Apple Silicon Mac:

```sh
mkdir -p build
formula build tools/ateliertool --target darwin --emit obj --collection trame=ext/trame/src --collection vendor=ext/trame/vendor -o build/ateliertool.o
clang -arch arm64 -mmacosx-version-min=13.0 build/ateliertool.o -framework AppKit -framework QuartzCore -lobjc -o build/ateliertool
./build/ateliertool build
./build/atelier --version
./build/ateliertool test
```

Trame builds the text library, prepares the Lucide subset, and links the application's AppKit and Metal frameworks.
`ateliertool check` also checks the Darwin source when run on Linux or Windows.

Atelier opens an AppKit and Metal window for browsing the catalogue and selecting a program to read its licences.
It reads `Contents/Resources/bundle-darwin-arm64.zip` when it runs from an application bundle. To inspect an
existing catalogue with a development executable, pass `--bundle <zip>`. Add `list` or `show <slug>` to avoid opening a window.
The ZIP uses schema 1 with platform `darwin-arm64`: each `file` is a complete disk image under its program's slug.
It must be a standalone ZIP32 archive with stored or Deflate members and no data descriptors.
Atelier checks the image size and SHA-256, then reads each declared UTF-8 licence. These checks detect damage to the
catalogue; they do not establish the publisher's identity. The tests generate temporary archives with opaque image bytes.
The reader accepts up to 16 programs in a ZIP of at most 1 GiB. Each disk image can use up to 128 MiB.
Each program can have up to 16 licences. The text limits are 1 MiB per licence, 2 MiB per program and 8 MiB overall.
The window shows one page at a time. Use the Go menu to change programs. Use View to change licences or pages.
Installation, removal, installed-state queries and updates are unavailable on macOS.

### Prepare a local catalogue

On Linux or macOS, read the pins in `tools/ateliertool/catalogue/pins.fm`.
For each program, put the named disk image, `LICENSE` and `THIRD-PARTY-NOTICES` in `build/inputs/<slug>/`.
Use the licence files from the exact source commit. The two initial images are development builds of
[Galerie](https://github.com/sachahjkl/galerie/actions/runs/52568183352) and
[Feuille](https://github.com/sachahjkl/feuille/actions/runs/52568185710). CI artifacts expire.

```sh
mkdir -p build/catalogue-resources
./build/ateliertool catalogue build/inputs build/catalogue-resources
```

The command checks every digest before replacing `bundle-darwin-arm64.zip`. It does not download the files.
On macOS, check the program list and a complete set of licences:

```sh
./build/atelier --bundle build/catalogue-resources/bundle-darwin-arm64.zip list
./build/atelier --bundle build/catalogue-resources/bundle-darwin-arm64.zip show galerie
```

For a local test package, pass `-resources:build/catalogue-resources` to `./build/trame macos`.
Trame copies the ZIP before signing the app. Keep the local catalogue private.
Public distribution requires a rights review, Developer ID signing and notarization.
The Apple Silicon workflow uses an inert test fixture and retains only a screenshot of the installed window.

## The Linux and Windows program and bundle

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
