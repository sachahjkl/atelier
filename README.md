<p align="center"><img src="assets/logo_128.png" width="96" alt="Atelier logo: an orange toolbox"></p>

<h1 align="center">Atelier</h1>

<p align="center"><b>High power tools for your desktop.</b></p>

<p align="center">
<a href="https://github.com/sachahjkl/atelier/actions/workflows/ci.yml"><img src="https://github.com/sachahjkl/atelier/actions/workflows/ci.yml/badge.svg" alt="CI"></a>
<a href="https://github.com/sachahjkl/atelier/releases/latest"><img src="https://img.shields.io/github/v/release/sachahjkl/atelier?color=ec7a43" alt="release"></a>
<a href="https://atelier.froment.software/"><img src="https://img.shields.io/badge/site-atelier.froment.software-c4532a" alt="site"></a>
<a href="LICENSE"><img src="https://img.shields.io/badge/licence-MIT-555" alt="MIT"></a>
</p>

Choose from nine desktop programs by [Froment Software](https://froment.software).
On Linux and Windows, one installer includes all nine programs and their licences.
On an Apple Silicon Mac, Atelier links to each disk image and its SHA-256 file.

![Atelier's window: the programs, each with its version and a box to tick](docs/screenshots/main.png)

## What it carries

| Program | What it does |
|---|---|
| [Papier](https://papier.froment.software/) | Clipboard manager |
| [Classeur](https://classeur.froment.software/) | File manager |
| [Cliche](https://cliche.froment.software/) | Screenshots and screen recording |
| [Inspecteur](https://inspecteur.froment.software/) | System monitor |
| [Feuille](https://feuille.froment.software/) | PDF viewer and editor |
| [Plume](https://plume.froment.software/) | Text editor |
| [Galerie](https://galerie.froment.software/) | Image viewer |
| [Ardoise](https://ardoise.froment.software/) | Terminal |
| [Tower](https://tower.froment.software/) | Coding agent client |

Atelier selects the same nine versions for all three systems. The release notes list the versions.

## Download on Mac

Use an Apple Silicon Mac with macOS 13 or later.

1. Download `atelier-<version>-macos-arm64.dmg` and its `.dmg.sha256` file from the [latest release](https://github.com/sachahjkl/atelier/releases/latest).
2. In the download folder, run `shasum -a 256 -c atelier-<version>-macos-arm64.dmg.sha256`. Replace `<version>` with the release number.
3. If the check succeeds, open the disk image. Drag Atelier to Applications.
4. Open Atelier. Select **Download DMG** and **Download SHA-256 file** for the program you want.
5. Check the program's disk image. Open it and drag the program to Applications.

Apple has not notarized these locally signed apps. macOS can block the first launch.
See [Apple's advice about security alerts](https://support.apple.com/102445).

Atelier opens these links in your browser. You need an internet connection to download each program.
To list the nine programs from Terminal, run `/Applications/Atelier.app/Contents/MacOS/atelier list`.
Use `show papier` in place of `list` to see Papier's version, links and expected SHA-256.

To update Atelier, open **Settings → Updates** and select **Check for updates**.
Install the offered version, then restart Atelier when prompted. Each downloaded program updates itself separately.

## Install on Linux and Windows

1. Select **Choose programs**. Atelier shows which programs are installed. By default, it selects missing or outdated
   programs and programs that need repair. An installed program can offer **Uninstall** on its row. If the program
   is open, **Close and uninstall** closes it first. Save your work before you continue. Your settings and saved data stay.
2. Select **Next**. Read the licences of the programs you chose and of what they include, such as icons or fonts.
3. Select **Accept and install**. If Atelier lists open programs, save your work before you select **Close and install**.
   Atelier closes those programs first. Then the selected programs install side by side. Each writes to your profile
   and adds a menu entry. On Windows, each also adds an uninstaller in Settings > Apps. You do not need administrator rights.

   On the same screen, each program's line then shows its result: Open and its folder once it is installed, or the
   reason of a failure, its whole output and **Retry**. **Retry failed installs** retries all failed rows.
   Each program updates itself from then on.

| | |
|---|---|
| ![Licences](docs/screenshots/licences.png) | ![Install](docs/screenshots/installing.png) |
| The licences of what you chose | Side by side, each with its steps |
| ![Programs that are open](docs/screenshots/close.png) | ![A failed install: its reason, its output and its Retry](docs/screenshots/retry.png) |
| A program that is open is closed first | A failed install says why, on its own line |

## Atelier on Linux and Windows

Atelier is one more program of the suite: its own title bar, its settings (Ctrl+,), its command palette (Ctrl+K).

- **It installs itself** with the programs it carries: it is the first line of the programs, ticked when it is not
  installed (also the settings' Installation page, or `atelier --install`). Open it again from the menu to add a
  program later.
- **It updates itself** once installed. On the Programs step, **Check for updates** shows what a newer Atelier carries.
  **Update Atelier** updates and reopens Atelier. Use the reopened list to install program updates. Atelier preselects
  outdated programs if **Preselect programs** is on.

  ![An Atelier update offer with the newer programs it includes](docs/screenshots/update.png)
- **Its settings** are the suite's common ones (theme, language, text, window, updates) and whether the programs start
  ticked. [docs/configuration.md](docs/configuration.md) lists them.

| | |
|---|---|
| ![Settings](docs/screenshots/settings.png) | ![Command palette](docs/screenshots/palette.png) |
| The settings | The command palette |

## Download on Linux and Windows

From the [releases](https://github.com/sachahjkl/atelier/releases/latest):

- **Windows** 10 and 11 (x64): download `atelier-<version>-windows-x64.exe` and `LICENSE-Agility-SDK.txt` to the same folder. Start the installer.
- **Linux** (x64): `atelier-<version>-linux-x64`. Make it executable (`chmod +x`), then start it. The programs need a
  Wayland or X11 desktop, Vulkan and fontconfig.
- **NixOS**: Nix installs each program from its flake (`nix profile add github:sachahjkl/papier`). Atelier shows the
  line of each one.

From a terminal, without a window:

```sh
./atelier-*-linux-x64 list                  # the programs it carries, their version, what is installed
./atelier-*-linux-x64 licences papier classeur
./atelier-*-linux-x64 licences all          # full texts, including Atelier's own licences
./atelier-*-linux-x64 install papier classeur
./atelier-*-linux-x64 install all
./atelier-*-linux-x64 install all --close     # close the programs that are open first (else they are left as they are)
./atelier-*-linux-x64 uninstall papier        # uninstall one program, or all (--close closes open programs first)
./atelier-*-linux-x64 --install             # atelier itself, in your profile, with its menu entry
```

On Linux and Windows, use `licences` to read the full texts before you run `install`. Both commands accept
`--bundle <file>` in place of the embedded bundle. Installation refuses the entire selection if any declared licence
is missing, blank, unreadable or invalid.

## Build

Formula, on [Trame](https://github.com/sachahjkl/trame) (the submodule `ext/trame`).
[docs/development.md](docs/development.md) says the steps; in short:

```sh
git clone --recursive https://github.com/sachahjkl/atelier && cd atelier
nix develop
./build.sh                                   # build/atelier, no programs carried
./build/ateliertool bundle
build/atelier --bundle build/bundle-linux-x64.zip
```

## Licence

Atelier is MIT ([LICENSE](LICENSE)). Each program it carries has its own licence, which Atelier shows before it
installs anything.
