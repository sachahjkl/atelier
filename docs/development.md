# Development

## The tools

- Linux: `nix develop` provides Formula, Cargo, Rust, the prebuilt `trame_native` library, Sway, `gh`, `curl`, `jq`, `patchelf` and `libwebp`.
- Windows: use the Formula version in `ext/trame/.github/actions/setup-formula` and Visual Studio's C++ tools (`lld-link`).
  Put `gh` and `curl` on the PATH. Install Cargo and Rust to verify the notices.
- macOS: Apple Silicon with macOS 13 or later. Use the pinned Darwin-capable Formula, the Xcode Command Line Tools,
  and Rust for `aarch64-apple-darwin`. See [Build for Apple Silicon](../ext/trame/docs/macos-build.md).

Every step is a command of `tools/ateliertool`. On Linux, build the tool with:

    mkdir -p build
    formula build --emit obj --collection trame=ext/trame/src --collection vendor=ext/trame/vendor tools/ateliertool -o build/ateliertool.o
    cc -no-pie build/ateliertool.o -lm -ldl -lpthread -o build/ateliertool
    rm -f build/ateliertool.o
    ./build/ateliertool <command>

`TRAME=<folder>` builds against another checkout of Trame (`trame`, its root).

## Atelier's third-party notices

Run `./build/ateliertool notices` to update `THIRD-PARTY-NOTICES` after a dependency change.
Run `./build/ateliertool notices --check` to verify it. The `check` command also verifies it.
Use Cargo and the pinned Formula distribution. Set `FORMULA_ROOT` to the Formula checkout if you built the compiler from source.
The same file covers Linux x64, Windows x64 and Apple Silicon.

On Windows, `ateliertool package` copies the verified `LICENSE-Agility-SDK.txt` from `build/D3D12` to `build/dist`
beside Atelier's self-extracting `.exe`. Trame stages the original licence with the embedded runtime's files.
`ateliertool check-release` requires the exact filename and original bytes for unsigned and signed packages.

The Trame packaging action copies Atelier's `LICENSE` and `THIRD-PARTY-NOTICES` into `Atelier.app/Contents/Resources`
before signing. If you run `trame macos` directly, pass `-application-root:.` from the repository root.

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

Without a catalogue ZIP, the Mac app opens Downloads. It uses the versions and checksums in
`src/downloads/releases.fm`. Run `./build/atelier list` to see all nine programs. Run `./build/atelier show papier`
to see Papier's version, two public links and SHA-256. The download buttons open the browser on a worker.
The person checks and installs each disk image in Finder. The public package cannot install or update another app.

### Inspect a private catalogue

A development catalogue uses the wizard and its licence viewer. The Go menu follows the wizard's steps.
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
  -application-root:. -resources:build/catalogue-resources -out:build/macos
```

Trame copies the ZIP before signing the app. Keep the local catalogue private. An ad hoc signature checks package
integrity. Installing a bundled program requires separate approval, redistribution rights, Developer ID signing and notarization.

### Verify macOS

On Apple Silicon, run these tests with a temporary home. Reuse the test executable for each filter.

```sh
FORMULA_TEST_FILTER=catalogue_ ./build/ateliertool test
FORMULA_TEST_FILTER=public_downloads_ ./build/test_src
FORMULA_TEST_FILTER=darwin_native_ ./build/test_src
FORMULA_TEST_FILTER=inspection_does_not_open_the_normal_profile ./build/test_src
FORMULA_TEST_FILTER=wizard_shutdown_ ./build/test_src
```

The catalogue tests exercise the reader, writer and offscreen wizard. The download tests check URL selection,
keyboard shortcuts and the error message when the browser cannot open. Native tests use private synthetic disk
images to check signatures, quarantine, copy, replacement and rollback.
The updater test checks the public feed, the manual update mode and refusal from outside an installed app.
Trame's native update test verifies the full ad hoc bundle replacement and restart.
The shutdown tests check a refused close, a close before the window opens, the watchdog during window destruction,
and the final preferences save before restart.

The [Apple Silicon workflow](../.github/workflows/darwin.yml) builds and installs Atelier without a catalogue ZIP.
It verifies the signed app, the mounted volume and the installed copy. It compares both licence files with the sources.
It checks the nine programs and their links before and after copying the app. LaunchServices opens the installed app.
The window must appear and the process must exit normally. CI keeps the decorated window and the verified DMG
in separate artifacts. This test does not establish Gatekeeper acceptance.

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

The daily **Refresh** workflow checks the published program versions and Mac pins when `master` matches the stable release.
It has read access only. Its snapshot stays in the job.
If a program changes, review its stable release, disk image, checksum and licences. Update `src/downloads/releases.fm`.
Run `./build/ateliertool behind --fragment` to prepare a changelog entry. Commit the reviewed changes.

Preview the changelog with `./build/ateliertool ship minor --dry-run`.
Enable Git signing for commits and tags. Run `./build/ateliertool ship minor` from a clean checkout.
After the checks pass, `ship` creates a local release commit and annotated tag. It pushes neither.
Replace `vX.Y.Z` with the local release tag.

1. Verify the signature with `git verify-tag vX.Y.Z`. Verify that `git rev-parse 'refs/tags/vX.Y.Z^{commit}'` matches `git rev-parse HEAD`.
2. Push only the commit with `git push --no-follow-tags origin HEAD:refs/heads/master`. This disables `push.followTags=true`.
3. Wait for branch CI and Apple Silicon to pass on that exact commit.
4. Run **Release** manually on `master` at that commit. Set `tag_object` to the output of `git rev-parse --verify 'refs/tags/vX.Y.Z^{tag}'`.
5. Wait for that qualification to pass. Review both installers. If the commit or tag object changes, qualify the new pair before pushing any tag.
6. Push only that signed tag with `git push --no-follow-tags origin refs/tags/vX.Y.Z:refs/tags/vX.Y.Z`. This starts publication.

Each Release run selects the nine stable versions once against the reviewed Mac pins.
The tag run verifies its own packages. It requires the same selection and tag object as the manual qualification.
The snapshot records each product, channel and tag. It lists each GitHub asset's name, size, SHA-256 and upload state.
Every asset must have the state `uploaded`.
Both installer jobs download the same snapshot by ID. Every checkout must match the event commit.
Each job checks the embedded catalogue and reads back each executable before signing. The snapshot stays in Actions.

To reproduce the unsigned check, use a clean output directory for each platform:

1. Run `./build/ateliertool snapshot build/snapshot.json` once with an authenticated `gh`.
2. Copy that exact file to `build/snapshot.json` on both builders.
3. On Linux, run `nix develop --command ./build/ateliertool package --snapshot build/snapshot.json`.
4. On Windows, run `./build/ateliertool.exe package --snapshot build/snapshot.json`.
5. Copy each builder's `build/dist` contents into `dist/linux` or `dist/windows` on the checking machine.
6. Run `./build/ateliertool check-release build/snapshot.json dist/linux dist/windows` with an authenticated `gh`.

Without a tag argument, `package --snapshot` builds an unsigned trial. Plain `package` selects current releases locally.
A manual Release run cannot sign or publish, even if you select a tag.
For a signed release, the workflow uses `package <tag> --snapshot build/snapshot.json` and appends the same tag
to `check-release`. Only the signing steps receive the signing key.

The check requires both packages, their exact catalogues and checksums, and, for a tag, both signed update manifests.
It reads the nine stable releases again. If a tag or asset changed, restart the entire workflow with a new selection.
A signed release must advance Atelier's stable version. Publication checks that rule before it creates the draft
and again before it makes the draft public. Both checks require a complete authenticated release list.
Any release for the same tag, including a draft, blocks creation. Drafts for other tags stay untouched.
If GitHub cannot list releases, cannot identify the current stable version, or reports a different signed tag object,
publication stops.

Both branch CI jobs and the manual qualification must finish before the initial tag run.
A retry keeps that deadline.
The tag run uses the newest successful qualification that matches its signed tag object and product snapshot.
A proof for another tag or a different valid snapshot does not replace a matching proof.
A failed lookup, invalid artifact or unreadable snapshot stops publication.
The workflow gets the DMG from the verified Apple Silicon push. It checks the archive digest and its single member.
For a tag, the signing step creates and checks `update-macos-arm64.json` and `update-macos-arm64.json.sig`.
Publication uploads the verified files to its own draft and checks GitHub's size and digest for each file.
After transfer, it checks the nine current stables and the signed tag again.
It rechecks the same draft and every asset before making the draft the latest stable release.
If the final check cannot confirm the draft or its assets, inspect the draft before retrying.
If the publish request has an uncertain result, inspect the release before retrying.
One release includes the DMG, both installers and their manifests, checksums and signatures.
Keep `LICENSE-Agility-SDK.txt` beside the Windows executable.
If publication stops, rerun verification and publication in the same attempt.

## The pictures

`ateliertool shots` starts atelier with `--demo` on each step in a sway nobody sees, then opens its settings and its
command palette, and writes `docs/screenshots/` and `site/img/`.
