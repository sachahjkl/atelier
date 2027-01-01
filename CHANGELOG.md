# Changelog

All notable changes to atelier are documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and this project adheres to
[Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [0.14.0] - 2027-01-01 17:05

### Added
- **Seven-day trial.** About shows the time left. All features stay free after the trial ends.
- **Update Atelier on Apple Silicon.** Check for updates in Settings, install the offered version, then restart Atelier to use it.
- **Downloads for Apple Silicon**: Open the disk images and SHA-256 files for nine Froment apps from Atelier, then install the apps in Finder.
- **Atelier’s third-party notices.** Read the complete notices in Atelier. The Mac app includes the same files inside the signed bundle.
On Windows, the download also includes the Microsoft Agility SDK licence beside the installer.
- **Licence review in the terminal**: On Linux and Windows, use `atelier licences` to read each selected program's full licence texts. The terminal and wizard refuse to install a selection with missing, unreadable, invalid or oversized licence texts.
- **Local catalogue inspection on Mac**: Use `atelier --bundle <zip>` to browse a development catalogue and read its licences.
The Go menu follows the steps in the wizard. External catalogues are read-only.
- **Build a macOS catalogue offline**: Package pinned disk images and licences into a read-only catalogue on Linux or macOS.
- **Mac downloads in Terminal**: Run `atelier list` to see the nine programs and their versions.
Run `atelier show <slug>` to get the disk image URL, the checksum URL and the SHA-256 digest.

### Changed
- **Application downloads.** The catalogue now includes Ardoise 0.18.3 with the terminal selection fix and Inspecteur 0.38.5 with updated download links.
- **Mac installation.** Finder shows Atelier beside the Applications folder. The background shows where to drag the app.
- **Show where Atelier is developed.** The site footer now says “Developed in France” alongside the French flag.
- **Local release preparation**: `ateliertool ship` leaves the release commit and annotated tag on your machine.
Push the commit to `master` first. Verify CI, the Apple Silicon disk image and both installers before pushing the signed tag.
- **Website downloads**: Choose Mac, Linux or Windows from one download button. Both versions of the site explain what each download contains and how to install Atelier on Mac.
- **The same nine programs on Linux and Windows.** Atelier now checks that both downloads contain all nine programs at the same verified versions.
- **Clearer installer text**: Atelier uses shorter labels, confirmations and errors in English and French. The update button names what it updates first.
- **Rysana Mono is the default monospace font.** If you selected another font, the application keeps your choice.

### Fixed
- **Single-line fields.** Text stays visible as you type. On Windows, the caret and selection stay aligned with the text while fonts load.
- **Atelier keeps valid edits when you leave Settings.** The Settings command, Back button and window close commit the current field and stop any remaining import.
- **Atelier saves large settings changes while idle.** You no longer need to interact with the window to resume a pending save or see a write error.
- **Atelier hides its windows as soon as shutdown starts.** Accepted installs and pending settings writes can finish after the windows leave the screen.
- **Atelier checks the draft again before publication.** If a file was added, removed or replaced after verification,
Atelier leaves the draft private for inspection.
- **Atelier protects unsaved preferences on restart.** If your settings changed and no preferences file is available,
Atelier closes without launching the new copy.
- **Atelier bounds the entire shutdown.** The shutdown deadline also applies while Atelier destroys its window.
- **Stable release checks**: Atelier stops publication if it cannot read the complete release list
or a newer stable version is already out. A manual check for another tag no longer hides the matching check.
- **Atelier saves preferences before restarting.** It closes the window before launching the new copy. If the final save fails, Atelier does not launch the new copy.
- **Atelier closes without waiting for update downloads.** Closing still saves the last window settings and lets local installation work finish.
- **Windows licence notices**: Atelier shows the licence notices from Windows releases before installation, including the Agility SDK licence.
It also shows the Agility SDK licence for Plume 0.20.0 and Tower 0.115.1, and the WebView2 SDK licence and notices for Tower 0.115.1.
- **macOS menu order**: Atelier processes menu choices between the input events that precede and follow them. Closing the wizard drops its remaining menu choices.
- **macOS signature verification**: Atelier checks approved signing requirements as inline expressions when it verifies an app.
- **Finder startup**: When you open Atelier from Finder, the public app shows Downloads even if macOS passes a process serial number.

## [0.13.0] - 2026-12-18 14:40

### Changed
- **Open installed programs from the command palette.** On the Programs step, press Ctrl+K and select `Open <program>` to start a program installed before this session.

## [0.12.23] - 2026-12-17 22:37

### Fixed
- **Window startup:** Atelier no longer crashes before the first screen appears on Linux.

## [0.12.22] - 2026-12-17 21:32

### Changed
- **Build Atelier with Formula 0.23.0.** The bundle tool now supports the new compiler when it writes the program list.

## [0.12.21] - 2026-12-16 23:13

### Changed
- **Formula diagnostics.** Builds now report all Formula diagnostics as errors in the project’s sources and tools.

### Fixed
- **Window resizing on Wayland.** Atelier now draws at the correct size when you switch between tiled and floating windows.
- **Build with current Formula syntax.** Atelier and its build tool now use Trame 0.427.2.

## [0.12.20] - 2026-12-13 05:27

### Changed
- **The programs' latest versions**: atelier now carries Papier 0.47.0, Classeur 0.62.1, Cliche 0.38.0, Plume 0.11.2, Tower 0.97.0.

## [0.12.19] - 2026-12-12 23:13

### Fixed
- **Install only the current selection**: Atelier ignores late replies from an earlier check of open programs.
- **Build Atelier without a Trame checkout.** The licence screen now uses the icon licence from the selected Trame input.
- **Capture Atelier in the development shell.** The screenshot tool now finds Mesa's software renderer without a system installation.

## [0.12.18] - 2026-12-12 05:27

### Changed
- **The programs' latest versions**: atelier now carries Cliche 0.37.1, Ardoise 0.13.3, Tower 0.96.5.

## [0.12.17] - 2026-12-11 05:29

### Changed
- **The programs' latest versions**: atelier now carries Classeur 0.58.0, Ardoise 0.13.2.

## [0.12.16] - 2026-12-10 05:29

### Changed
- **The programs' latest versions**: atelier now carries Ardoise 0.12.2.
- **High power tools for your desktop**: the window, the site and the README say the tagline again, in place of "Installer and updater for Froment Software apps".

## [0.12.15] - 2026-12-09 05:28

### Changed
- **The programs' latest versions**: atelier now carries Tower 0.96.4.

## [0.12.14] - 2026-12-07 12:31

### Changed
- **The programs' latest versions**: atelier now carries Tower 0.96.3.

## [0.12.13] - 2026-12-07 06:53

### Changed
- **The programs' latest versions**: atelier now carries Ardoise 0.9.0.

## [0.12.12] - 2026-12-07 06:16

### Changed
- **Formula 0.8.0 and Trame 0.383.0**: builds now use Formula 0.8.0 and Trame 0.383.0. About dialogs and diagnostics show Trame, Windows crash reports gain PE symbol fallback, and Wayland cursor timing and scaling are fixed.

## [0.12.11] - 2026-12-04 05:20

### Added
- **Pure-Formula Atelier installer and updater**: added a zero-C, zero-Odin Formula implementation (`src_fm/`, `build.fm`, `tests_fm/`) with non-blocking HTTP feed checks, constant-time SHA-256 verification, atomic `.tar.gz`/`.zip`/`.7z` extraction, dashboard UI with fuzzy search, Markdown release notes, Settings, Command Palette, and strictly headless testing and benchmarking (`--frames=N`, `--bench`).

### Changed
- **The programs' latest versions**: atelier now carries Papier 0.45.1, Plume 0.9.0, Tower 0.96.1.
- **Pure-Formula Atelier native HTTPS and streaming archive downloads.** Replaced hand-rolled raw socket HTTP fetching with `formula:http` buffered and streaming clients, adding TLS 1.3 HTTPS, DNS resolution, and automatic HTTP redirect following while dropping the duplicate 32 MiB receive slab.

## [0.12.10] - 2026-12-03 07:07

### Changed
- **The programs' latest versions**: atelier now carries Ardoise 0.8.0.

## [0.12.9] - 2026-12-03 05:27

### Changed
- **The programs' latest versions**: atelier now carries Classeur 0.56.0, Cliche 0.34.0, Feuille 0.22.0, Plume 0.6.0, Galerie 0.3.5.

## [0.12.8] - 2026-12-02 23:17

### Changed
- **Compact settings with hover tooltips, native Vulkan/Direct3D 12 rendering, and smaller executables (`gui_toolkit` 0.375.0)**: Settings show each option's description in a 500 ms hover tooltip on its name instead of an inline paragraph. Atelier now renders through native Vulkan on Linux and Direct3D 12 on Windows. Linux executables are smaller with `-Wl,--gc-sections`, and builds reuse the toolkit's prebuilt `gt_native` library.

## [0.12.7] - 2026-12-02 05:26

### Changed
- **The programs' latest versions**: atelier now carries Classeur 0.54.0, Cliche 0.32.0.

## [0.12.6] - 2026-12-01 13:19

### Changed
- **Atelier's logo in the About box, and a sliding caret**: the About box shows Atelier's logo, and the title bar draws it sharp at every scale. The caret of a text field slides to its new place (Settings > Appearance > Caret) (gui_toolkit 0.372.0).

## [0.12.5] - 2026-12-01 12:51

### Changed
- **Paper Mono and a lighter render**: the Nix lines and the install output use the Paper Mono face, which Settings > Appearance > Text can change. The window does less work on the graphics card (gui_toolkit 0.371.0).

## [0.12.4] - 2026-12-01 05:27

### Changed
- **The programs' latest versions**: atelier now carries Classeur 0.53.0, Inspecteur 0.31.0, Plume 0.4.2, Galerie 0.3.3, Ardoise 0.4.0, Tower 0.94.0.

## [0.12.3] - 2026-11-29 05:19

### Added
- **Binary cache for the development shell**: `nix develop` downloads what the CI already built from https://cache.froment.software.

### Changed
- **The programs' latest versions**: atelier now carries Papier 0.43.2, Classeur 0.52.2, Inspecteur 0.30.1, Feuille 0.19.2, Plume 0.4.1, Galerie 0.3.2, Ardoise 0.3.0, Tower 0.93.1.
- **Tower's label**: Tower is now listed as a coding agent client, since it drives several agents and not only opencode.

## [0.12.2] - 2026-11-28 15:53

### Changed
- **Cleaner Welcome heading**: the Welcome step shows only "Atelier" and "By Froment Software", without a subtitle line between them.

## [0.12.1] - 2026-11-28 15:35

### Changed
- **Short program descriptions**: Atelier and every carried program now use a plain short label (App manager, Clipboard manager, File manager, Screenshots and screen recorder, System monitor, PDF viewer and editor, Text editor, Image viewer, Terminal, OpenCode client), and the About modal drops its subtitle.

## [0.12.0] - 2026-11-28 14:54

### Added
- **Ardoise in the suite**: Atelier now carries Ardoise 0.2.0, on Linux and Windows — a terminal that keeps your shells alive across window closes and over SSH. On `gui_toolkit` 0.370.2, Recent items in the command palette are no longer repeated below.

## [0.11.0] - 2026-11-28 11:11

### Added
- **About Atelier and built-in What's new**: the command palette now offers "About Atelier" (logo, version, toolkit version, licence, diagnostics, website and online release notes, and a "What's new" button) and "What's new", which opens the embedded changelog page in Settings. On `gui_toolkit` 0.370.0, incomplete rows of the theme picker match the 3-column width and menus get a hover corridor for submenus.

## [0.10.0] - 2026-11-28 10:32

### Added
- **Uninstall from Atelier**: each installed program now has an Uninstall button on its row in the Programs step, with confirmation (closing an open program first when needed) and keeping your settings and data. From the command line, `atelier uninstall <program>… | all [--close]` does the same without a window.
- **Plume and Galerie in the suite**: Atelier now carries Plume and Galerie, on Linux and Windows, and shows every program's name with consistent capitalisation (Papier, Classeur, Cliche, Inspecteur, Feuille, Plume, Galerie, Tower). Inspecteur is now carried on Windows as well as Linux.

## [0.9.12] - 2026-11-28 05:19

### Changed
- **The programs' latest versions**: atelier now carries Classeur 0.51.1, cliche 0.29.7, feuille 0.18.0, Tower 0.91.0.

## [0.9.11] - 2026-11-27 18:48

### Changed
- **Tower in place of opencode native**: opencode native is now Tower, and atelier carries Tower 0.90.0 on Linux and Windows. An opencode native already installed moves to Tower by its own update.

## [0.9.10] - 2026-11-27 15:01

### Changed
- **A faster start**: atelier's window opens about three times faster. The menus of the settings are narrower at their sides, and an open list shows its rows whole (gui_toolkit 0.366.0).

## [0.9.9] - 2026-11-27 05:20

### Changed
- **The programs' latest versions**: atelier now carries Classeur 0.50.0, cliche 0.29.0, Inspecteur 0.30.0, feuille 0.13.0, opencode native 0.88.0.

## [0.9.8] - 2026-11-26 20:25

### Changed
- **Clearer checkmarks and settings that keep what you type**: the ticks of the programs' boxes keep a readable contrast in every theme. A text field of the settings keeps its edit when you click elsewhere or press Tab. On Linux, the System theme follows the desktop's light or dark choice from its settings portal (gui_toolkit 0.361.0).

## [0.9.7] - 2026-11-26 05:20

### Changed
- **The programs' latest versions**: atelier now carries Classeur 0.47.0, cliche 0.28.2.

## [0.9.6] - 2026-11-25 05:20

### Changed
- **The programs' latest versions**: atelier now carries Classeur 0.46.1, opencode native 0.85.1.

## [0.9.5] - 2026-11-24 11:04

### Fixed
- **Restart after an update starts the new atelier**: on Linux, Restart and "Update atelier and the programs" could start the old copy again, kept beside the new one. They now start the copy that the update put in place.

## [0.9.4] - 2026-11-23 05:21

### Changed
- **The programs' latest versions**: atelier now carries Classeur 0.45.1, feuille 0.10.1.

## [0.9.3] - 2026-11-22 05:19

### Changed
- **The programs' latest versions**: atelier now carries Papier 0.43.0, Inspecteur 0.27.0, opencode native 0.83.0.

## [0.9.2] - 2026-11-21 18:14

### Changed
- **Wheel controls in settings and clearer selected rows**: in Settings, the mouse wheel steps through closed menus, switches, font pickers and numeric fields; selected rows keep readable contrast on secondary text and underline matched letters (gui_toolkit 0.341.1).

## [0.9.1] - 2026-11-21 10:12

### Changed
- **The update badge shows its download**: when a new atelier is on offer, its badge in the title bar turns from Install to a bar that fills as the download goes, then to Restart.

## [0.9.0] - 2026-11-21 08:30

### Added
- **feuille in the suite**: atelier now carries feuille 0.8.0, on Linux and Windows. It opens a PDF at once, arranges its pages and puts text on them.

## [0.8.4] - 2026-11-21 05:19

### Changed
- **The programs' latest versions**: atelier now carries Papier 0.41.0, Classeur 0.42.0, cliche 0.27.0, Inspecteur 0.25.1, opencode native 0.82.0.

## [0.8.3] - 2026-11-20 05:19

### Changed
- **The programs' latest versions**: atelier now carries Papier 0.40.1, Classeur 0.41.1, cliche 0.26.1, Inspecteur 0.24.1, opencode native 0.79.1.

## [0.8.2] - 2026-11-19 05:20

### Changed
- **The programs' latest versions**: atelier now carries Papier 0.39.0, Classeur 0.39.0, cliche 0.25.1, Inspecteur 0.23.1, opencode native 0.78.0.

## [0.8.1] - 2026-11-18 13:45

### Changed
- **Corners and selections follow the theme**: the wells, the cards and a chosen row take the shape and the colours of the theme in use; the toolkit adds the theme Old Head (gui_toolkit 0.316.0).

## [0.8.0] - 2026-11-18 09:37

### Changed
- **A new tagline: high power tools for your desktop**: the window and the site say it in place of "the working man's tools"; the site's footer credits htmx, whose words it borrows.

## [0.7.5] - 2026-11-18 05:20

### Changed
- **The programs' latest versions**: atelier now carries Papier 0.36.0, opencode native 0.74.1.

## [0.7.4] - 2026-11-17 23:54

### Changed
- **Atelier opens without Vulkan on Linux**: on a machine whose Vulkan driver is missing, its window draws with OpenGL instead of saying it cannot draw (gui_toolkit 0.307.0).

## [0.7.3] - 2026-11-17 12:53

### Changed
- **gui_toolkit 0.299.0**: a wide tool bar of the settings no longer pushes the panels beside it out of the window; sizes read with a space that never breaks from the number ("12 MB").

## [0.7.2] - 2026-11-17 11:39

### Changed
- **The suite's newest toolkit**:
  - Buttons, fields and lists to choose from have one height, so the controls side by side line up.
  - In a narrow window, the title bar cuts its steps and keeps the window's buttons, and a long program name is cut before the program's state at the end of its row.
  - The sheet of the keys (F1) and the other dialogs called by a key appear at once, at their size.

## [0.7.1] - 2026-11-17 05:19

### Changed
- **The programs' latest versions**: atelier now carries Papier 0.32.1, Classeur 0.32.2, cliche 0.17.1, Inspecteur 0.16.1, opencode native 0.69.1.

## [0.7.0] - 2026-11-16 13:32

### Changed
- **The settings, the palette and the setup of the suite's newest toolkit**:
  - In the command palette, Enter on a setting that is no switch opens its control under its row; Shift+Enter shows the setting in the settings page.
  - The setup page (`atelier --setup`, Settings > Installation) shows Atelier's logo, its state beside its version, and its options as switches.
  - A logout or a shutdown while Atelier runs no longer shows a crash report at the next start.
- **The suite's spacing, cards and wells**: Atelier's pages use the same spacing, cards and lists as the other programs of the suite. The cards have the suite's rounder corners, and a failed install's output is a well carved in its row, as the licences' texts are.
- **Atelier installs itself in Froment Software's folder**, as every program of the suite: `%LOCALAPPDATA%\Programs\FromentSoftware\Atelier` on Windows, `~/.local/opt/FromentSoftware/Atelier` on Linux. On Windows an install made before stays where it is. On Linux, Atelier 0.6.1 or earlier installed in `~/.local/share/atelier`: after this update its row reads "Repair" and is ticked. Install it once more and the menu opens the new copy; then you can delete the folder `~/.local/share/atelier`.

## [0.6.1] - 2026-11-16 05:21

### Changed
- **The programs' latest versions**: atelier now carries Papier 0.29.0, Classeur 0.29.0, cliche 0.13.0, Inspecteur 0.13.0, opencode native 0.64.0.

## [0.6.0] - 2026-11-15 20:37

### Added
- **By Froment Software in the setup**: the install's dialog and the settings' Installation page say who makes Atelier, with its mark; the name opens froment.software.
- **Your own keys and aliases for any command**: in the command palette (Ctrl+K), Ctrl+Enter on a command records a key for it, one key or two in a row (Ctrl+M, then T). Alt+Enter makes the letters typed an alias of the command: typed whole, the alias puts the command first. A program's "Open" line takes a key too. The tooltips and the sheet of the keys (F1) show your keys. Settings > Keys holds them, where a reset removes them.

### Changed
- **Each thing said once**: the lines that repeated what a step, a button or a mark already shows are gone: the welcome's paragraphs, the Programs and Licences instructions, "Failed" under a red step, "in the applications menu" on Atelier's own row.
- **When the copy was made, in words**: the first step says when the carried programs were put together, with the hour, as one says it ("made today 21:30", "made Nov 10, 18:42").
- **Atelier's name capitalised, and its files in the vendor's folder**: the window, the palette, the setup and the settings say "Atelier". The settings, the state, the logs and the scratch folder are now in `FromentSoftware/Atelier` (`~/.config/FromentSoftware/Atelier`, `~/.local/state/FromentSoftware/Atelier`...). The settings start fresh there once (the theme, the window's place), and the palette forgets once which commands you chose most often.

## [0.5.1] - 2026-11-15 18:00

### Changed
- **A cleaner layout**: one spacing scale, no frame inside a frame, buttons inside their panels. The programs and the
installs are one list each, their rows split by thin lines; a failed install's details show in a tinted area under its
reason.

### Fixed
- **A program to repair shows "Repair"**: the programs built on the newest gui_toolkit say "to repair" with the same exit code as "not installed"; atelier reads the words, and offers the repair as before.

## [0.5.0] - 2026-11-15 17:21

### Changed
- **The install's progress and its result are one screen**: a failed program shows why, and its Retry, on its own line. Its "Details" show the program's whole output and its exit code (a Windows code in hex, such as 0xC0000135 for a missing DLL), with a Copy button. Each failure is also written to atelier's log, and `atelier install` prints the exit code of a failed install.

### Fixed
- **Windows programs installed whole**: atelier now carries and installs what each Windows release puts beside its program (the toolkit's gt_webp.dll, the `<program>.com` console launcher), so WebP images load and the program's command works in a terminal.

## [0.4.0] - 2026-11-15 15:44

### Added
- **Update the suite from atelier**: "Check for updates" on the programs' step looks for a newer atelier. When there is
one, a banner names the programs it carries at a newer version, each such program shows the version available, and
"Update atelier and the programs" updates atelier, then opens it again on the programs with those to update ticked.
- **`atelier --quit`** closes the atelier that runs and waits for it to end.
- **Retry a failed install**: a program whose install failed has a Retry button, and the last step has "Retry the failed
ones". A retry runs the program's whole install again, from the look for a copy that runs.

### Fixed
- **A program that runs no longer makes its install fail**: before it installs, atelier looks for the programs chosen
that are open, names them, and closes them once you agree ("Close them and install"). On the command line,
`atelier install --close` closes them; without it, a program that runs is left as it is.

## [0.3.1] - 2026-11-15 14:35

### Changed
- **Rounded rows**: the selected and hovered rows (the settings' pages, the menus, the palette) are rounded faces that follow the rounding setting (gui_toolkit 0.273.0).

## [0.3.0] - 2026-11-15

### Changed
- **atelier is the first line of the programs**: no dialog asks to install it at its start. Its row has its state, its box,
its licences and its install, as each program of the suite; the Done step says that it is in the applications menu.
`atelier list` shows it, and `atelier install atelier` or `install all` installs it.

### Fixed
- **No more see-through window on Windows, states drawn in each control**: an opaque theme no longer shows the desktop through atelier; the boxes and buttons show hover and press in their own design (gui_toolkit 0.271.0).

## [0.2.0] - 2026-11-15

### Added
- **atelier installs itself**: atelier goes in your profile with its menu entry and its uninstaller, with the programs it carries, so you open it again from the menu to add a program later. Use the settings' Installation page, `atelier --install` (also `--uninstall`, `--status`, `--setup`), or on Windows the offer at its first start.
- **atelier updates itself**: the installed atelier downloads its new release, checked against its signed manifest, with the new versions of the programs it carries. The settings' Updates page checks at once on request.
- **Its own title bar, settings and command palette, as in the suite's other programs**: the window has atelier's own title bar with the steps and their icons (the system's on request), Ctrl+, opens the settings (theme, language, text, window and the rest of the suite's common settings, and whether the programs start ticked), and Ctrl+K opens the command palette over the steps, the boxes, the settings and the programs just installed. Only one atelier runs at a time: a second start brings the first to the front.

### Changed
- **A sharper mark**: atelier's logo is a workbench and its vise in steel, with a square of orange stock held in it.

## [0.1.2] - 2026-11-15

### Changed
- **The programs' latest versions**: atelier now carries Classeur 0.24.0.

### Fixed
- **A program installs even when atelier runs with a library path of its own**: the programs atelier installs start without its LD_LIBRARY_PATH and LD_PRELOAD (Linux), which loaded foreign libraries into them.

## [0.1.1] - 2026-11-15

### Fixed
- **The Windows download**: the release has its Windows file again (atelier-<version>-windows-x64.exe).

## [0.1.0] - 2026-11-15

### Added
- **atelier, the working man's tools**: one download carries papier, classeur, cliche, inspecteur (Linux) and opencode native. Choose the programs, read their licences, and each one installs itself at once; a program already installed at the same version stays as it is, an older one is updated. `atelier list` and `atelier install <program>… | all` do the same without a window. A new atelier is published on the day a program publishes a new version.

[0.14.0]: https://github.com/sachahjkl/atelier/releases/tag/v0.14.0
[0.13.0]: https://github.com/sachahjkl/atelier/releases/tag/v0.13.0
[0.12.23]: https://github.com/sachahjkl/atelier/releases/tag/v0.12.23
[0.12.22]: https://github.com/sachahjkl/atelier/releases/tag/v0.12.22
[0.12.21]: https://github.com/sachahjkl/atelier/releases/tag/v0.12.21
[0.12.20]: https://github.com/sachahjkl/atelier/releases/tag/v0.12.20
[0.12.19]: https://github.com/sachahjkl/atelier/releases/tag/v0.12.19
[0.12.18]: https://github.com/sachahjkl/atelier/releases/tag/v0.12.18
[0.12.17]: https://github.com/sachahjkl/atelier/releases/tag/v0.12.17
[0.12.16]: https://github.com/sachahjkl/atelier/releases/tag/v0.12.16
[0.12.15]: https://github.com/sachahjkl/atelier/releases/tag/v0.12.15
[0.12.14]: https://github.com/sachahjkl/atelier/releases/tag/v0.12.14
[0.12.13]: https://github.com/sachahjkl/atelier/releases/tag/v0.12.13
[0.12.12]: https://github.com/sachahjkl/atelier/releases/tag/v0.12.12
[0.12.11]: https://github.com/sachahjkl/atelier/releases/tag/v0.12.11
[0.12.10]: https://github.com/sachahjkl/atelier/releases/tag/v0.12.10
[0.12.9]: https://github.com/sachahjkl/atelier/releases/tag/v0.12.9
[0.12.8]: https://github.com/sachahjkl/atelier/releases/tag/v0.12.8
[0.12.7]: https://github.com/sachahjkl/atelier/releases/tag/v0.12.7
[0.12.6]: https://github.com/sachahjkl/atelier/releases/tag/v0.12.6
[0.12.5]: https://github.com/sachahjkl/atelier/releases/tag/v0.12.5
[0.12.4]: https://github.com/sachahjkl/atelier/releases/tag/v0.12.4
[0.12.3]: https://github.com/sachahjkl/atelier/releases/tag/v0.12.3
[0.12.2]: https://github.com/sachahjkl/atelier/releases/tag/v0.12.2
[0.12.1]: https://github.com/sachahjkl/atelier/releases/tag/v0.12.1
[0.12.0]: https://github.com/sachahjkl/atelier/releases/tag/v0.12.0
[0.11.0]: https://github.com/sachahjkl/atelier/releases/tag/v0.11.0
[0.10.0]: https://github.com/sachahjkl/atelier/releases/tag/v0.10.0
[0.9.12]: https://github.com/sachahjkl/atelier/releases/tag/v0.9.12
[0.9.11]: https://github.com/sachahjkl/atelier/releases/tag/v0.9.11
[0.9.10]: https://github.com/sachahjkl/atelier/releases/tag/v0.9.10
[0.9.9]: https://github.com/sachahjkl/atelier/releases/tag/v0.9.9
[0.9.8]: https://github.com/sachahjkl/atelier/releases/tag/v0.9.8
[0.9.7]: https://github.com/sachahjkl/atelier/releases/tag/v0.9.7
[0.9.6]: https://github.com/sachahjkl/atelier/releases/tag/v0.9.6
[0.9.5]: https://github.com/sachahjkl/atelier/releases/tag/v0.9.5
[0.9.4]: https://github.com/sachahjkl/atelier/releases/tag/v0.9.4
[0.9.3]: https://github.com/sachahjkl/atelier/releases/tag/v0.9.3
[0.9.2]: https://github.com/sachahjkl/atelier/releases/tag/v0.9.2
[0.9.1]: https://github.com/sachahjkl/atelier/releases/tag/v0.9.1
[0.9.0]: https://github.com/sachahjkl/atelier/releases/tag/v0.9.0
[0.8.4]: https://github.com/sachahjkl/atelier/releases/tag/v0.8.4
[0.8.3]: https://github.com/sachahjkl/atelier/releases/tag/v0.8.3
[0.8.2]: https://github.com/sachahjkl/atelier/releases/tag/v0.8.2
[0.8.1]: https://github.com/sachahjkl/atelier/releases/tag/v0.8.1
[0.8.0]: https://github.com/sachahjkl/atelier/releases/tag/v0.8.0
[0.7.5]: https://github.com/sachahjkl/atelier/releases/tag/v0.7.5
[0.7.4]: https://github.com/sachahjkl/atelier/releases/tag/v0.7.4
[0.7.3]: https://github.com/sachahjkl/atelier/releases/tag/v0.7.3
[0.7.2]: https://github.com/sachahjkl/atelier/releases/tag/v0.7.2
[0.7.1]: https://github.com/sachahjkl/atelier/releases/tag/v0.7.1
[0.7.0]: https://github.com/sachahjkl/atelier/releases/tag/v0.7.0
[0.6.1]: https://github.com/sachahjkl/atelier/releases/tag/v0.6.1
[0.6.0]: https://github.com/sachahjkl/atelier/releases/tag/v0.6.0
[0.5.1]: https://github.com/sachahjkl/atelier/releases/tag/v0.5.1
[0.5.0]: https://github.com/sachahjkl/atelier/releases/tag/v0.5.0
[0.4.0]: https://github.com/sachahjkl/atelier/releases/tag/v0.4.0
[0.3.1]: https://github.com/sachahjkl/atelier/releases/tag/v0.3.1
[0.3.0]: https://github.com/sachahjkl/atelier/releases/tag/v0.3.0
[0.2.0]: https://github.com/sachahjkl/atelier/releases/tag/v0.2.0
[0.1.2]: https://github.com/sachahjkl/atelier/releases/tag/v0.1.2
[0.1.1]: https://github.com/sachahjkl/atelier/releases/tag/v0.1.1
[0.1.0]: https://github.com/sachahjkl/atelier/releases/tag/v0.1.0
