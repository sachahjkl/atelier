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
formula build tools/ateliertool --target darwin --os-minimum 13.0 --emit obj \
  --collection trame=ext/trame/src --collection vendor=ext/trame/vendor -o build/ateliertool.o
clang -arch arm64 -mmacosx-version-min=13.0 build/ateliertool.o \
  -framework AppKit -framework CoreFoundation -framework CoreGraphics -framework Network -framework QuartzCore \
  -lobjc -o build/ateliertool
./build/ateliertool build debug
./build/atelier --version
```

Trame builds the text library, prepares the Lucide subset, and links the application's AppKit and Metal frameworks.
`ateliertool check` also checks the Darwin source when run on Linux or Windows.

Atelier uses the same wizard, settings and command palette on macOS. The Go menu follows the wizard's steps.
The View menu opens the command palette. The licence view has page controls for long notices.
It reads `Contents/Resources/bundle-darwin-arm64.zip` when it runs from an application bundle. To inspect an
existing catalogue with a development executable, pass `--bundle <zip>`. Add `list` or `show <slug>` to avoid opening a window.
The ZIP uses schema 1 with platform `darwin-arm64`: each `file` is a complete disk image under its program's slug.
It must be a standalone ZIP32 archive with stored or Deflate members and no data descriptors.
Atelier checks the image size and SHA-256, then reads each declared UTF-8 licence. These checks detect damage to the
catalogue; they do not establish the publisher's identity. The tests generate temporary archives with opaque image bytes.
The reader accepts up to 16 programs in a ZIP of at most 1 GiB. Each disk image can use up to 128 MiB.
Each program can have up to 16 licences. The text limits are 1 MiB per licence, 2 MiB per program and 8 MiB overall.
Use a development catalogue to browse programs and read their licences. Program installation is unavailable.
An external catalogue is read-only. The production approval table is empty, so embedded development entries also
have no install authority. When installation is available, Atelier checks, installs and removes approved application
bundles in `~/Applications/Froment Software`. Close an open program before you update or remove it.
To update the catalogue, get a newer Atelier package.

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

For a local test package, build the Trame tool with the same Formula and Clang flags used for `ateliertool`.
Use `ext/trame/tools/trame` as the package and `build/trame` as the executable. Then run:

```sh
./build/trame macos build/atelier -name:Atelier -id:software.froment.atelier \
  "-version:$(./build/atelier --version | cut -d ' ' -f 2)" -icon:assets/logo.png \
  -resources:build/catalogue-resources -out:build/macos
```

Trame copies the ZIP before signing the app. Keep the local catalogue private. An ad hoc signature checks package
integrity. Public distribution requires a rights review, Developer ID signing and notarization.

### Verify macOS

On Apple Silicon, run these tests with a temporary home. The second command reuses the test executable built by the first.

```sh
FORMULA_TEST_FILTER=catalogue_ ./build/ateliertool test
FORMULA_TEST_FILTER=darwin_native_ ./build/test_src
```

Expect 20 catalogue tests and three native tests. The catalogue tests exercise the reader, writer and offscreen wizard.
The native tests use private synthetic disk images and ad hoc signed bundles to check copy, signature, quarantine,
replacement and rollback. They also check that the worker queue drains before shutdown.

The [Apple Silicon workflow](../.github/workflows/darwin.yml) uses the pinned Trame actions to build and install Atelier.
Automatic builds package the inert catalogue generated by the producer test. On the macOS 26 runner, Trame mounts the disk image,
copies Atelier to a temporary directory, verifies its signature and launches it through LaunchServices.
The test waits for the loaded wizard and requires a normal exit. Automatic builds retain only the screenshot.
The tests do not establish Gatekeeper acceptance or redistribution rights.

### Request a private test image

Use `age-keygen -o review.key` on the review machine. Keep `review.key` private.
Run the Apple Silicon workflow on `master`. Enter only the public `age1…` recipient in `recipient`.
For a review of Galerie and Feuille, select `catalogue`. Both pinned artifacts must still be available.
If you leave it clear, the wizard shows the inert test entry. Neither catalogue permits installation.

Download `atelier-private-darwin-arm64` within one day. Extract `Atelier.dmg.age`.
Run `age --decrypt -i review.key -o Atelier.dmg Atelier.dmg.age`.
Compare `shasum -a 256 Atelier.dmg` with the digest in the encryption step. Keep the image private.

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

Register each program and its public update key in `tools/ateliertool/programs.fm`. Its release must have:

- the standalone executable and signed `update-<platform>.json` with its `.sig` (Tower uses `update-<platform>-stable.json`);
- a Linux archive `<slug>-<version>-linux-x64.tar.gz` with the signed executable and common licences;
- a Windows archive `<slug>-<version>-windows-x64.zip` with the signed executable, notices and companion files.
  Tower has no ZIP. From 0.116.0, Tower publishes `LICENSE-Agility-SDK.txt` separately;
- `assets/logo_64.png` in its repository at the release's tag;
- `--install` and `--status` from Trame's `trame:setup`; `Setup_Options.quit` too, so that atelier closes the program
  cleanly before it installs it (without it, atelier ends the program's process).

## A release

`ateliertool ship patch` (or `minor`, `major`) assembles the changelog fragments, commits, tags and pushes.
A tag push starts `.github/workflows/release.yml`. Refresh calls the same workflow with its new tag.
To test both platforms without signing or publishing, run **Release** manually.

The workflow selects the nine stable versions once. Its snapshot records each product, channel, tag and every
GitHub asset's name, size, SHA-256 and upload state. Every asset must have the state `uploaded`.
Both jobs download the same artifact by ID and build the same Atelier commit.
Each job checks the embedded catalogue and reads back each executable before signing. The snapshot stays in Actions.

To reproduce the unsigned check, use a clean output directory for each platform:

1. Run `./build/ateliertool snapshot build/snapshot.json` once with an authenticated `gh`.
2. Copy that exact file to `build/snapshot.json` on both builders.
3. On Linux, run `nix develop --command ./build/ateliertool package --snapshot build/snapshot.json`.
4. On Windows, run `./build/ateliertool.exe package --snapshot build/snapshot.json`.
5. Copy each builder's `build/dist` contents into `dist/linux` or `dist/windows` on the checking machine.
6. Run `./build/ateliertool check-release build/snapshot.json dist/linux dist/windows` with an authenticated `gh`.

Without a tag, `package --snapshot` always builds an unsigned trial. Plain `package` selects current releases locally.
For a signed release, the workflow uses `package <tag> --snapshot build/snapshot.json` and appends the same tag
to `check-release`. Only the signing steps receive the signing key.

The check requires both packages, their exact catalogues and checksums, and, for a tag, both signed update manifests.
It reads the nine stable releases again. If a tag or asset changed, restart the entire workflow with a new selection.
A signed release must advance Atelier's stable version. The publication job only creates a release for a new tag.

## The pictures

`ateliertool shots` starts atelier with `--demo` on each step in a sway nobody sees, then opens its settings and its
command palette, and writes `docs/screenshots/` and `site/img/`.
