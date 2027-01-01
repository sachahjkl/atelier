# macOS distribution and installation

The public Mac app uses the suite's AppKit window, settings and command palette to offer nine downloads.
The links select pinned public GitHub releases. Neither the app nor its CLI fetches files, embeds other apps or
grants install authority. The person installs each app in Finder. A local signature does not establish notarization.
The source pins pair each version with its DMG digest. The view and CLI derive links from those pins, never from ZIP metadata.
The view and the packager share the English descriptions. Translate them only when drawing a row.
Register only window commands for public shortcuts, so a custom key for a wizard command cannot mask a public command.
Both download controls dispatch their direct asset URL on a worker. If the browser does not open, show feedback in the window.

The private catalogue uses the shared wizard, program rows, licence consent and results.
The installed unit is an entire application bundle. The adapter does not invoke a carried program with installer or
status arguments. It checks the per-user destination and refuses to close an open program on the person's behalf.

The macOS entry point lets Trame remove the LaunchServices process serial number before it selects a command.
A Finder launch without a catalogue opens downloads. A present embedded catalogue or an explicit ZIP selects
the wizard. An invalid catalogue stays in that mode and reports an error. CLI commands use public pins unless
an explicit ZIP selects inspection. They run without a window.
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

## Public release verification

The public download module supplies the suite's product order, slugs, names and descriptors to the release tool.
Snapshot creation, snapshot loading and the final publication check require the same pinned Mac release for each product.
Each release must contain one DMG and one checksum file at the exact HTTPS URLs used by the app.
The DMG asset digest must equal the public pin. Both assets must have a positive size and a completed upload.

The tool checks the checksum file's size and SHA-256 metadata against the canonical line:
the pinned digest, two spaces, the DMG basename and a final line feed.
This binds the checksum file to the pin without fetching it or the image. These checks cover release selection
only. They cannot authorize installation or change the approval table.

## Window and menus

The visible window uses Trame's integrated title bar. AppKit keeps its close, minimize and zoom buttons on the left.
An offscreen build does not need window chrome. Licences are listed under the selected programs.

The Go menu uses the same step guards as the wizard. The View menu opens the command palette. AppKit keeps the standard
application, editing and window commands. A queued step command expires when its wizard context changes.
The downloads view has no Go menu or wizard commands. It sends link requests through a worker and reports refusals.
The wizard Host delivers each menu choice between complete builds. Earlier input can open Settings or change the wizard
step before the choice runs. Later input sees the action's result. An accepted close retires the remaining menu choices.
The native Settings command must commit the focused field and cancel an unfinished import just like the Back button.
Test this path on macOS because headless keyboard input alone does not dispatch an AppKit menu choice.
The loop closes the Host after delivery returns.
The licence view builds one page of the expanded notice.

The first frame can precede the catalogue reply. Publishing program rows invalidates the command table, even when
the new catalogue has the same number of rows. The palette publishes that table and its disabled flags together.
It recomputes row availability when the wizard or row state changes. A queued choice must still match its command ID.

The window can close while the instance service starts. Drain the chores before stopping the service, because a
chore either transfers the instance owner to the service or leaves it for shutdown. macOS does not start shared Setup.
Keep the instance service independent of DevTools. An inspection session owns no instance service and still needs
the same window capture and shutdown path.

### Interface shutdown

The [shared shutdown](README.md#the-steps-of-the-window) withdraws all windows on the main thread after the last
frame. The native pump can then complete platform work without building another frame.

One Trame deadline covers the shutdown worker, including local installs, the last profile write and the log close.
Keep the window and worker inputs alive until the worker returns. A startup that never opened a window uses the
same deadline. Budget for a full Mac catalogue at the install tool timeout and reap limit, with time for local
filesystem work. On expiry, Trame exits while the worker still owns its inputs.

Stop Atelier's updater before draining the chores. Do not join the network thread. Trame controls active placement
and its atomic replacement. On Linux and Windows, preserve the installed version even if the updater publishes it
after the last frame. Restart only for the exact install the person requested. Release the instance before restarting.
The unsigned suite manifest only informs the banner. Its fetch owns its inputs and an independent post link, so
shutdown can discard the result without joining the fetch. The fetch never borrows the catalogue, window or log.

### Atelier updates on macOS

The public Downloads window checks Atelier's own update feed on request. The private catalogue and its inspection
profile have no updater. The nine product rows keep their separate download links and do not use Atelier's update key.
Check for updates is a window command. It stays disabled when there is no updater.

The Mac updater authenticates Atelier's DMG with Atelier's existing manifest key. Trame checks the installation and
replaces the full application bundle on a worker. An installed update only takes effect when the person restarts
Atelier. Release the instance before opening the same installed app through LaunchServices. Do not start its inner
executable or request a handoff. An installation does not require Developer ID, and the updater does not change
quarantine or grant Gatekeeper approval.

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

The first installation of Atelier still uses Finder. Its updater handles later installs of Atelier only.
The private catalogue's Installation settings give the Finder instructions and link to release information.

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

Trame copies the private catalogue before it signs the outer app and verifies the finished disk image.
An ad hoc signature checks package integrity. It does not grant redistribution rights or establish notarization.

The local pins identify development images by commit and digest. A version alone cannot distinguish two test builds.
Keep the disk images and notices out of the source tree. The first pair uses the complete MIT and third-party texts
from the two source revisions. Do not select additional programs until their notices cover their Darwin dependencies.

## Verification without install authority

The producer's round-trip test creates a catalogue with inert payload bytes. Its window and CLI tests use
a private directory. None of those files belongs in the public package. No fixture changes the approval table.

Offscreen tests exercise the shared wizard with the empty production approval table. A separate native fixture
mounts a private synthetic disk image read-only and copies its ad hoc signed app. It detaches the image before
exercising the real replacement and rollback code. It checks signatures, status and quarantine without adding an
approval or modifying system trust settings. These fixtures never enter the CI package.
Check layout, signature and version on the source, mounted app and detached copy. Test that a valid signature
fails a different inline requirement. Report native signature errors only for these synthetic apps.
The shutdown fixture closes an offscreen wizard with an accepted chore and a reply queued on a detached view.
It checks that shutdown withdraws both windows, discards the replies before destruction and saves the view state.
The offscreen preferences fixture checks that a large settings batch resumes without input and saves before shutdown.
Also close a prepared server before a window exists. Run file fixtures on workers because a previous
offscreen window can leave the test runner marked as the interface thread.
Developer ID, Gatekeeper acceptance, notarization and redistribution rights need separate review.

## Public Apple Silicon build

An archive fixture still exercises the explicit `--bundle` reader. It stays in the test scratch directory.
The private profile and native transaction tests keep their own fixtures. None enter the application, disk image or capture.

The build checks Atelier's licence and regenerates the notice text for comparison before packaging.
Only Atelier's own resources go into the public app. Compare the signed app, the read-only disk image and
the installed copy to catch resource substitutions after signing. The installed copy runs outside the checkout
after detaching the image, so it cannot use a relative catalogue or a resource on the image.

Use the source commit's download pins as the reference for the CLI. Require exactly nine ordered rows and
check each program's release URL, checksum URL and digest. Verify the app version against the same source commit.
The installed launch test observes the downloads window with a fresh profile. The window capture and disk
image are separate artifacts, so the public release can take only the disk image from a successful build.

The manual Release run on the exact source commit checks the tested Apple Silicon DMG without signing it.
Tag publication uses that commit's verified Darwin push artifact. After verification, the signing step creates and
checks the Darwin update manifest against the staged DMG. Publication verifies it again with Atelier's public key.
