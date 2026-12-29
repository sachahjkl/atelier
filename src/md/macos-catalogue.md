# The macOS catalogue

Linux and Windows use the installer. macOS uses a separate AppKit and Metal entry point for the read-only catalogue.
It has no install state. It never extracts, opens or runs a carried program. Selection identifies the program whose
version and licences are shown. There is no setup, removal, update or background release check.

The macOS entry point lets Trame remove the LaunchServices process serial number before it selects a command.
A Finder launch with only that argument opens the catalogue. Explicit catalogue commands still run without a window.

An application bundle keeps code and data separate. Atelier looks for `bundle-darwin-arm64.zip` in
`Contents/Resources`, relative to the running executable in `Contents/MacOS`. A development run can pass an explicit
ZIP path. macOS never reads an archive appended to its executable. Atelier uses the existing ZIP manifest schema.
Each Darwin entry refers to an intact Trame disk image, with the attribution and licence files beside it in the ZIP.

The loader checks the Darwin platform, strict ZIP structure, program uniqueness, image size and digest, and licence
contents before making a snapshot available. These are consistency checks. They do not prove who published an image.
Only the read-only snapshot crosses to the window. The window does not reopen the archive.

Each licence can use up to 1 MiB. This leaves room for the largest current redistribution notice (513,588 bytes)
and for growth. Each program can use up to 2 MiB of licence text, including its MIT licence and redistribution notice.
The catalogue can use up to 8 MiB of licence text across all programs, independent of the ZIP size limit.
These limits count uncompressed bytes. The reader also bounds each licence's packed size by the per-licence limit.
The reader checks ZIP entry sizes and the producer checks local file sizes before either reads payloads.
A staged file that changes size after that check must be rejected.

The loader paginates validated UTF-8 before it publishes the snapshot. Pages keep the original bytes and line breaks.
Each page is at most 2,048 bytes. A page ends at a newline when possible, or at a UTF-8 character boundary.
The render thread reads only the selected page from memory and never scans the licence text of the other pages or programs.

## Window and menus

The visible window uses Trame’s integrated title bar. AppKit keeps its close, minimize and zoom buttons on the left.
An offscreen build does not need window chrome. The catalogue scrolls below the title bar. Compact arrow buttons keep
program, licence and page navigation available at narrow widths.

The Go menu changes the selected program. The View menu changes the licence and page. The menus and buttons share the same
selection rules: changing a program selects its first licence and page; changing a licence selects its first page.
Navigation stops at each end. Pending, failed or closed windows accept no catalogue commands.

The menu model belongs to the window. It changes when an action becomes available or when its program or licence changes.
AppKit keeps the standard application, editing and window commands. A queued licence or page command expires when its
selection context changes. Closing the window discards pending commands and does not wait for the catalogue reader.

## Local production

The source-controlled table in `tools/ateliertool/catalogue/pins.fm` is the release input. Each row gives the program's
slug, display name, version, official repository, full commit and DMG filename and SHA-256. It also names each verified
licence copied from that repository, with its display title, local filename and SHA-256. Release review checks the app
identity, signature and attribution before adding a row. The command checks the pinned bytes. It does not decide which
publisher to trust.

`ateliertool catalogue <input-directory> <resources-directory>` runs on Linux and macOS. Put each named DMG and licence
in `<input-directory>/<slug>/`. The table alone selects the inputs. The command refuses an empty table, missing licences
and bytes that do not match a pin. It does not resolve a release or take a manifest from the network.

The command writes `bundle-darwin-arm64.zip` in the existing resources directory. It keeps the order of the pins and
stores their bytes without compression. The standard ZIP writer fixes the member timestamps. The manifest has no build
time. Thus the same pins and file bytes give the same ZIP on both hosts. The writer holds the ZIP in memory up to the
reader's size limit. It writes the final ZIP atomically so a failed run cannot replace a previous catalogue. No payload
is mounted or executed.

Trame copies the resource before it signs the outer app and verifies the finished disk image. An ad hoc signature
checks the contents for local tests. Public distribution needs a separate rights review, Developer ID and notarization.

The local pins identify development images by commit and digest. A version alone cannot distinguish two test builds.
Keep the disk images and notices out of the source tree. The first pair uses the complete MIT and third-party texts
from the two source revisions. Do not select additional programs until their notices cover their Darwin dependencies.

CI checks the installed window with a test-only resource. The producer's round-trip test can write its fixture to a
fresh staging directory. Its image is inert. This exercises the actual reader, resource lookup and outer signature
without downloading, republishing or depending on expiring application artifacts. Do not publish this test image.
