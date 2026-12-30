# macOS distribution and installation

macOS uses the same AppKit and Metal wizard, program rows, licence consent, results, settings and command palette.
The installed unit is an entire application bundle. The adapter does not invoke a carried program with installer or
status arguments. It checks the per-user destination and refuses to close an open program on the person's behalf.

The macOS entry point lets Trame remove the LaunchServices process serial number before it selects a command.
A Finder launch with only that argument opens the wizard. Explicit catalogue commands still run without a window.
Use native path syntax for the executable, catalogue, quarantine source and installation target.
A backslash in a directory name is part of the name on macOS. ZIP entries keep their archive syntax.

An application bundle keeps code and data separate. Atelier looks for `bundle-darwin-arm64.zip` in
`Contents/Resources`, relative to the running executable in `Contents/MacOS`. A development run can pass an explicit
ZIP path. macOS never reads an archive appended to its executable. Atelier uses the existing ZIP manifest schema.
Each Darwin entry refers to an intact Trame disk image, with the attribution and licence files beside it in the ZIP.

The loader checks the Darwin platform, strict ZIP structure, program uniqueness, image size and digest, and licence
contents before making a snapshot available. These are consistency checks. They do not prove who published an image.
Only the validated catalogue and its licence pages cross to the window. The window does not reopen the archive.
An explicit ZIP is for inspection. Installation requires the embedded resource and release approval independent of
the manifest. An ad hoc development signature and a reproducible catalogue do not grant install authority.
An inspection window uses the normal settings controls with a memory-only profile. It does not open the normal
preferences, themes, palette history, view state or crash session. The normal window restores its view state on
the startup worker before it opens. The shutdown worker flushes the views and palette before the profile paths
are released.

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

The visible window uses Trame's integrated title bar. AppKit keeps its close, minimize and zoom buttons on the left.
An offscreen build does not need window chrome. Licences are listed under the selected programs.

The Go menu uses the same step guards as the wizard. The View menu opens the command palette. AppKit keeps the standard
application, editing and window commands. A queued step command expires when its wizard context changes.
The wizard Host delivers each menu choice between complete builds. Earlier input can open Settings or change the wizard
step before the choice runs. Later input sees the action's result. An accepted close retires the remaining menu choices.
The loop closes the Host after delivery returns.
The licence view builds one page of the expanded notice.

The first frame can precede the catalogue reply. Publishing program rows invalidates the command table, even when
the new catalogue has the same number of rows. The palette publishes that table and its disabled flags together.
It recomputes row availability when the wizard or row state changes. A queued choice must still match its command ID.

The window can close while the instance service starts. Drain the chores before stopping the service, because a
chore either transfers the instance owner to the service or leaves it for shutdown. macOS does not start shared Setup.
Keep the instance service independent of DevTools. An inspection session owns no instance service and still needs
the same window capture and shutdown path.

Trame's shutdown pump lets AppKit deliver native completions without dispatching more wizard actions. Its independent
deadline covers the whole worker, including joins and storage writes. Budget for a full catalogue of transactions at
the install tool timeout and reap limit, with time for filesystem work. This covers queued jobs without relying on
their running in parallel. On timeout, Trame exits before it releases storage that a worker still uses.

The program log outlives the window and its workers. Close the log and free the profile paths in a second
shutdown call. This phase only has local files to close. Give it a separate deadline and report a failed launch
of its worker as an unsuccessful exit. An unbounded join here can hang even after the wizard has closed.

The Linux and Windows updater replaces an executable. It cannot replace a signed application bundle. macOS uses a
new signed Atelier package as the source of new program versions. It offers the release page instead of running the
single-executable updater. The Installation page explains the application-bundle destination and trust decisions.

## Approved installation

The install pin binds the approved image digest and all displayed notices to the expected bundle name, identifier,
executable, version and Developer ID signing requirement. The install table is separate from the development producer
table. No development image in that table authorizes installation. Release review must supply the install pins.
Approval matching is pure. Linux can test it with synthetic catalogues, without any native install authority.

After consent, a worker checks the same payload again, preserves quarantine, and mounts the approved image read-only.
The mounted image must contain the expected application and the packaging link. Atelier does not follow that link.
It checks the application layout, version, signing requirement and macOS assessment before copying. Validate the
staged copy independently before it can enter the private `~/Applications/Froment Software` folder. Keep quarantine
copied with the app. If the copy has no quarantine record, use the staged image's record. Do not remove quarantine
to check or open an app.

The pin holds requirement source text. Pass it to `codesign` with the leading `=` that selects inline text.
Without that prefix, `codesign` treats the argument as a file path.

The destination must be empty or contain an application with the same approved signing identity. An exclusive rename
publishes a fresh application. An atomic exchange keeps the previous application available for rollback during an
update. Atelier confirms the installed identity before discarding the old copy. If verification fails, Atelier
reports the previous version only after restoring its entry. If the app is open or its running state is unknown,
Atelier leaves the previous copy in staging. Opening is a separate action. A LaunchServices refusal leaves the
installation in place. If detachment fails,
Atelier keeps the staging directory and reports its path. A recursive cleanup starts only after the mount point
is gone. Removal rechecks the identity before using Trash. It restores the app to a vacant destination if Trash
fails. Atelier refuses to change an open application. A person can close it and retry.

Atelier itself uses the standard Finder installation from its signed disk image. Trame's executable installer and
updater cannot install or replace the signed outer application bundle. The Installation settings page gives the Finder
instructions and opens release information. It does not expose the executable setup choices.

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

## Verification without install authority

The producer's round-trip test creates a catalogue with inert payload bytes. Branch and pull request builds use it.
Trame installs the outer app into a private temporary directory and tests its signed resource, executable,
visible window and normal exit. Require the disk image and window capture before retaining the capture alone.

An owner can request a private test image on master. A public workflow artifact is readable by other GitHub users.
Encrypt the verified image on the runner for one age recipient. Keep the identity on the reviewer's machine.
Only the encrypted image can leave the runner. A public recipient is sufficient to encrypt it.
For a catalogue review, fetch the two fixed build artifacts and the notices at their source revisions.
The catalogue writer checks the existing pins before packaging. A missing artifact must fail the review.
Neither test path changes the installation approval table.

Offscreen tests exercise the shared wizard with the empty production approval table. A separate native fixture
mounts a private synthetic disk image read-only and copies its ad hoc signed app. It detaches the image before
exercising the real replacement and rollback code. It checks signatures, status and quarantine without adding an
approval or modifying system trust settings. These fixtures never enter the CI package.
Check layout, signature and version on the source, mounted app and detached copy. Test that a valid signature
fails a different inline requirement. Report native signature errors only for these synthetic apps.
The shutdown fixture closes an offscreen wizard with a queued reply and an accepted chore. It checks that shutdown
discards the replies while the window state is alive and saves the open view before returning.
Also close a prepared server before a window exists. Run file fixtures on workers because a previous
offscreen window can leave the test runner marked as the interface thread.
Developer ID, Gatekeeper acceptance, notarization and redistribution rights need separate review.
