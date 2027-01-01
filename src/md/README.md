# atelier: the intent

About shows a seven-day trial. The wizard never uses its status to select programs or accept licences.
All features stay free under the MIT licence after expiry. Only interactive sessions with a persistent profile
start the clock. Trame reads and updates it on workers so saving and closing remain independent of its status.

atelier is the suite of Froment Software's desktop programs as one download. A person downloads one file, chooses the
programs, reads their licences, and the programs install at once. This folder records why atelier is made the way it is.
The user's documentation is the [README](../../README.md); the developer's how-to is [docs/development.md](../../docs/development.md).

## The irreducible constraints

The Windows runtime belongs to Atelier's build directory. Its toolkit checkout is a read-only input.

1. Linux x64 and Windows x64 releases each use one file. Apple Silicon uses an application bundle in a disk image.
2. The person chooses what to install. A program that is already there at the same version is not installed again.
3. The person sees the licence of each program chosen, and of what each one includes, before anything is written.
4. On Linux and Windows, each program installs itself with Trame's `<program> --install`. On macOS, the installed unit
   is an application bundle. The [public Mac app](macos-catalogue.md) links to disk images for manual installation.
5. atelier looks and behaves like the programs it installs: trame's window, theme and widgets. It is a program of
   the suite itself: its title bar, its settings, its command palette, its install and its updates are the toolkit's,
   made the way papier makes them (below, "A program like the others").

## The Linux and Windows bundle: a zip after the program

The release of atelier is the atelier program with a zip written after its own bytes
([trame:archive](https://github.com/sachahjkl/trame/blob/master/docs/archive.md), `zip_begin(after = ...)`). The zip's
offsets are the whole file's, so the program opens its own executable as a zip (`archive.open_as(exe, .Zip)`).

Refused alternatives:

- **`#load` of every program into the source.** The compiler holds the bytes in memory and in the object file: a build of
  100 MB of data is slow and needs gigabytes. Each new version of a program would need a new compile of atelier.
- **A download at install time.** The person wants one file that works offline, and the version that is offered must be
  the version that is installed. Each program updates itself after its install anyway (`trame:update`).
- **A format of our own after the program.** A zip is read by the toolkit already, and `unzip -l atelier-…` shows what a
  release carries.

The zip holds `atelier/bundle.json` (the manifest, below) and, per program, a folder `<slug>/` with the program's single
file of its release (the same file that its updater downloads), its logo, and its licence files.

```json
{"schema": 1, "platform": "linux-x64", "made": "2026-11-15",
 "programs": [{"slug": "papier", "name": "Papier", "tagline": "Clipboard manager",
   "version": "0.23.2", "repository": "https://github.com/sachahjkl/papier", "site": "https://papier.froment.software/",
   "file": "papier/papier", "size": 27685760, "sha256": "…", "logo": "papier/logo.png",
   "licences": [{"title": "MIT License", "file": "papier/LICENSE"}, {"title": "Lucide icons", "file": "papier/LUCIDE-LICENSE.txt"}]}]}
```

The Linux and Windows producers require all nine programs. Each program's latest stable tag selects one release.
Both builds verify the original Linux manifest and its detached signature because both use the Linux archive.
Windows also verifies the Windows manifest. Tower uses the stable channel. The other products have no channel.
Each public key comes from the product's source. Release metadata cannot replace that key.

The signed manifest authenticates the program, including its exact version, name, size and digest. GitHub's asset
digest covers the complete archive, including cached copies and licences outside the program signature.
Each archive must contain exactly one matching executable. Check duplicate paths before indexing can hide them.
Tower publishes a standalone Windows program. From 0.116.0 its separate Agility licence must match the release
digest and the SDK licence pin. For both installers, the complete third-party notices from the Linux archive
must match the digest of the separate `THIRD-PARTY-NOTICES` asset in the same release. Keep all original line endings.

The Linux tarball remains the source of the common licences. It supplies every file except the program, README and
changelog. A Windows bundle also reads licences and notices from the same verified ZIP that supplies the files beside
the program. The bundle lists both sets on the Licences step before installation.

Two Windows releases need notices from their SDK distributions. Plume 0.20.0 carries the Direct3D 12 Agility SDK.
Tower 0.115.1 carries the same SDK and the WebView2 loader. The producer pins the exact executable of each release.
It refuses a different executable at the same version. Other versions use their own release files.

The producer checks the NuGet archive and each selected member against their SHA-256 pins. It keeps the original text
bytes and stages them under distinct names with the other licences. A missing member or a failed check stops the bundle.

The tool keeps one copy when filenames match without regard to case and the bytes match. It refuses matching names
with different bytes, because flattening the archive paths would hide one of the files. The common licences keep their
order. The Windows ZIP notices follow in ZIP order, then any notices from pinned SDK distributions.
The program's own `LICENSE` comes first when present.

On Linux and Windows, licence review on the command line reads the same texts as the wizard. It needs no extracted
program, installed state or preferences. Atelier's own notices come from the executable, as in the wizard.
Before an install can start, every declared licence in the selection must be readable, non-blank UTF-8.
If a program's `licences` member is present, it must be an array of declarations with readable titles and non-empty
paths. A malformed declaration blocks only that program. A selection that includes it cannot start an install.
The licence check does not relax the other manifest checks.
Linux and Windows use the macOS text budgets: 16 notices per program, 1 MiB per notice (packed or unpacked),
2 MiB per program and 8 MiB per bundle in unpacked text. The reader checks the ZIP index before reading a program's
notices. It checks programs in manifest order, regardless of the selection. A failed program releases its texts
and does not spend the bundle budget. The program and notice counts also bound the total read attempts.
Programs without declared licences pass. Linux and Windows cap the manifest at 256 KiB, with up to 16 programs
and 16 companion files per program.
The wizard's worker keeps the accepted texts and the result for each row. The terminal uses the same checks.
The wizard and the macOS catalogue use the same page boundaries, including for Atelier's own notices.
A page keeps the original bytes, including CRLF, and never divides a UTF-8 character.
The command line prints the original text without paging.
The startup job owns its texts until delivery, even if the window closes before delivery. The shutdown worker
releases the texts after the last build.

### What goes beside a program

A Windows release puts files beside the program: the toolkit's `trame_webp.dll` (trame's `desktop.TOOLKIT_FILES`,
which the program loads from its folder) and the console launcher `<slug>.com`. Its install copies them from beside the
running file when they are there, and does not fail when they are not. So a bundle that carried the `.exe` alone
installed programs without them: no WebP images, no `<slug>` command in a terminal. The bundle now carries them in
`<slug>/beside/`, each named in the manifest's `beside` list with its size and SHA-256. The producer checks the
Windows ZIP against GitHub's asset digest. The release checker requires each declared companion to be under
its program's `beside` directory. It checks the complete member against its declared size and SHA-256.
Extraction checks each companion file again before installation.

Refused: the release's ZIP as the only source of the program. Tower has no Windows ZIP.
The update manifest stays the single signed name of the program's file.

### A single selection for both platforms

A release starts with one snapshot of the nine published stable tags and their GitHub assets. Each asset has a
name, size, SHA-256 and upload state. GitHub can report a size and digest before the upload completes.
Require `uploaded` for every asset at selection, when reading the snapshot and at the final stable check.
The product list fixes the order, repositories, channels and public keys. A workflow artifact carries the snapshot
between jobs. Only the release jobs need it. It adds no public download.

Resolve each stable tag through GitHub's API. Require a verified annotated tag with the exact version name and
a direct commit target. Read the logo by that commit's SHA, because a raw URL by tag can return a cached version.
Record the tag object, commit and logo SHA-256 in the snapshot. Read the tag ref again after reading its logo.
A fresh selection compares all three values, even when the logo bytes do not change. Assembly can use cached
bytes that match the digest. Refuse snapshots that lack any of the three values.

Each selection reads one release, one tag object and two refs per product. Use serial GET requests through
GitHub CLI so Refresh can use its existing read-only token and a failed request cannot start an unbounded retry.

The selection also binds each stable release to the [public Mac download pins](macos-catalogue.md#public-release-verification).
The tool checks the two Mac asset records when selecting, loading and rechecking releases. It downloads neither Mac file.

The Linux and Windows producer, release checker and installer share one limit for the uncompressed catalogue JSON.
Reject oversized output before opening the destination. An installer must be able to read what the producer writes.
The separate macOS catalogue keeps its own budget.

Each producer uses those exact tags and digests. Looking up the latest release independently during assembly can
give two platforms different versions or logos. Before signing, reopen the finished package and check the nine
entries, their executable bytes and their logo bytes against the snapshot. Both installers use the same logo
path and digest for each program. A standalone local bundle can still resolve its own releases.

Before publication, check both downloaded packages, their external catalogues, checksums and signed updates.
Read the carried licences in manifest order with the installer's parser and text budgets. A release must declare
each program's own licence. Recheck staged licences and companion files when writing the ZIP. On Windows, verify
the separate Atelier Agility licence and Tower's required notices.
A manual run checks unsigned packages on both platforms. Read the nine stable releases again after checking the
packages and immediately before release creation. GitHub has no atomic transaction across repositories:
a stable can still change after the last read.

Publish all three platforms in one new release. Read every page of the authenticated release list before creation.
A draft, prerelease or published release for the same tag blocks creation. Drafts for other tags stay untouched.
Stop if the list cannot be read. Recheck the tag object immediately before creation: the same tag name can point
to a different object even if the commit is unchanged.

## Keep the catalogue and installers on the same releases

A Linux or Windows installer has a catalogue and a signed update manifest. The Mac app has nine download pins.
A new stable program can change all three. Refresh checks the current stable release daily. It reports differences
and checks the public pins. It has read access only. Its local snapshot cannot approve a new release.
The maintainer reviews the pins and licences before preparing a fragment with `ateliertool behind --fragment`.

The release commit must include reviewed Mac pins. Its push to `master` must start branch CI and Apple Silicon.
A push with the workflow token starts neither workflow. An automatic patch tag can therefore name an untested commit.
`ateliertool ship` uses Trame's `prepare_only` option to create the release commit and annotated tag locally.
The maintainer enables Git signing and pushes only the commit to `master`. The tag starts publication, so it must wait
for both workflows and the manual Release check of the installers and Apple Silicon DMG on that exact commit.
Use the creation time of the initial tag run as the deadline, including on retries. The successful manual verification
job must have completed before that deadline. A later manual check cannot qualify the existing tag run.
Publish the tested DMG. Rebuilding it at tag time loses the link to the tested app.

Each Release run selects one snapshot against the reviewed pins. Each checkout must match the event commit.
The successful manual verification on master records the snapshot, the Darwin artifact ID and the DMG digest.
Tag verification reads that evidence from the exact workflow run and attempt through GitHub Actions. The completion
time of the verification job orders successful qualifications before the deadline. If any selected release asset
or the tested Darwin artifact changes, qualify the new selection before pushing its tag.
Both installer jobs use the same snapshot by ID. An empty ID can make the download action fetch every artifact,
so validate the IDs before any download. Publication uses the installer and notes IDs from verification.
Verify the Apple Silicon image before uploading it for publication. Check its digest again before creation.
Publication requires a fresh comparison with the stable releases. If an asset changes, discard the selection and
repeat verification. Approval applies only to artifacts checked in the same attempt. A manual run cannot sign
or publish, even when it runs on a tag.

## The install of one program

Every program the person chose installs at the same time, each on a worker of its own. One program's install shares
nothing with another's: its own file, its own folder, its own process. Each install has four phases, which its
stepper shows (trame's `ui.stepper`):

0. **Close**: the copy of the program that runs is closed (below, "A program that runs"). The phase is `Skipped` when
   no copy ran, so every stepper has the same nodes;
1. **Unpack**: its file is taken out of the bundle into atelier's scratch folder (`<cache>/FromentSoftware/Atelier/<slug>-<version>/`),
   mode 755 on Linux, and its SHA-256 is checked against the manifest (a file taken out at the start is checked again);
2. **Install**: atelier runs `<file> --install`: the program copies itself into its install folder, writes its menu
   entry, its system record and its own parts (the start with the session, the PATH), as its own Install button does.
   The exit code says the result (0 installed); the output is kept to show when it failed;
3. **Check**: `<file> --status` again: the carried version must now be the installed one.

The scratch file is deleted once the program is installed. After a failure it stays: a retry checks it again and uses
it. A global bar counts the programs done.

## A program that runs

On Windows, a program's file cannot be replaced while the program runs: its `--install` fails. On Linux the file is
replaced, but the copy that runs keeps the old version until it ends. So on both systems atelier closes a running
program before it installs it, once the person agrees. (Intent of the toolkit's part:
[trame's src/md/features/quit.md](https://github.com/sachahjkl/trame/blob/master/src/md/features/quit.md).)

1. **The look.** Right before the installs start ("Accept and install", or a retry), a worker reads `--status` of each
   program again: the state may have changed while the person read the licences. `running: true` says that a copy runs;
   `program:` is the installed copy. When a copy runs, the worker also reads the installed copy's own `--status`: its
   `quit: yes` says that the copy that runs understands `--quit`.
2. **The question.** When at least one copy runs, a confirmation (`ui.confirm_open`) names the open programs.
   For one program, it says "This program is open: Papier." It warns that unsaved work can be lost and saved data stays.
   The buttons are "Close and install" and "Back". Back returns to the licences (or, for a retry, leaves the row failed).
   No question appears when no copy runs.
3. **The close** (the Close phase, on the program's worker):
   - with `quit: yes`, atelier runs `<installed copy> --quit`: the copy that runs ends as its own Quit does;
   - then the processes whose executable is the installed copy's file (`process.processes_of`, by the full path, never
     by the name) are ended (`process.signal_process`: Terminate, then Kill), each wait bounded;
   - then atelier waits, bounded, until the file can be opened for writing: on Windows a process that is ending still
     holds it.

   A program built before the toolkit's `--quit` says no `quit:` line. Its `--quit` would open its window or fail, so
   atelier never runs it: it ends the program's process.
4. **atelier itself** never runs beside this atelier: one atelier at a time (`trame:instance`), and a second start hands
   itself over to the first. Its own row has no look, and its Close is `Skipped`.

Refused: an install that skips a running program without a word, and a close without a question. The person may have
unsaved work in it.

The window check in `ateliertool live` requires the installed Papier from the bundle to run.
It checks the confirmation, clicks "Close and install", and checks that the tracked process ends.
Outside NixOS, Papier and its `--status` use the same environment without development library and driver overrides.
An empty driver override still prevents the Vulkan loader from using its default search.
The loader also searches `XDG_DATA_DIRS` for driver manifests. The Nix shell can point it at drivers that need a newer glibc.
Only the installed Papier uses the system search path. It keeps the test session's private home, runtime and data folders.
If Papier cannot start, the check fails and gives the path to its log.

## A failed install, again

A failed row says why on its own line, under its stepper: the reason (below), in the danger tone with the icon
`ALERT_CIRCLE`, and at the line's end a "Details" toggle that shows the whole output under it, monospace, in a tinted
area with a Copy button in its corner. Its "Retry" (the icon `ROTATE_CCW`) is at the row's end, right of the stepper,
above Details. Once the installs are over, the status card at the top also
has "Retry the failed ones". A retry runs the row's whole way again: the look, the question when the program runs, then
Close, Unpack, Install and Check. Its stepper starts again in place: the row neither moves nor leaves the step. One look
at a time: the Retry buttons wait while a look or its question is under way.

The reason is the first line of the output that says something (`failure_reason`): the program's `--install` output, or
atelier's own why for the other phases. Lines that are advice and not a cause ("on NixOS a Nix package is the better
install") are skipped. When the program said nothing, the reason names the phase and the exit code: "The install did not
finish: the program gave no reason. Its exit code: 3". The row keeps the exit code for it, and Details shows it too.
A Windows exit code above 255 is an NTSTATUS: it is shown in hex, with its meaning when atelier knows it
(`0xC0000135`: a DLL that it needs is missing; `0xC0000005`: it crashed). A decimal 3221225781 says nothing to anyone.

Every failed phase is also written to atelier's log (`trame:log`): the program, the phase, the exit code and the whole output.
The window's lines go when atelier ends; the log stays, so a failure can be found again and sent. `atelier install`
prints the exit code beside "failed".

Refused: the reason in the Retry button's tooltip only (0.4.0). A person on Windows saw the failure and no cause.

Every child process (`--status`, `--quit`, `--install`, `--uninstall`) runs through `trame:process` (`process.run`),
which holds the toolkit's spawn lock with non-inheritable pipes and reads standard output and error concurrently. Programs
install side by side without handle-inheritance deadlocks or temporary output files.

The state of a program before the choice is `<file> --status` of the carried file: its exit code (0 installed, 2 to
repair, 1 not installed) and its line `version: …` (the installed copy's version). The status is read for every program
at the start, on a worker; the files are taken out once and kept in the scratch folder until atelier ends.

Why the carried file answers `--status` and not a guess from the disk: the place, the manifest and the record of an install
are the program's identity (`desktop.Identity`), which only the program knows. A copy of that identity in atelier would
drift from the program's.

## The states of a program in atelier

| State | When | Its box |
|---|---|---|
| `Reading` | the status is not known yet | disabled |
| `Absent` | not installed | ticked |
| `Older` | installed, an older version | ticked: "Update from 0.23.1" |
| `Current` | installed, the same version | not ticked: "Installed" |
| `Newer` | installed, a newer version (it updated itself) | not ticked, disabled: "0.24.0 installed" |
| `Repair` | the install is incomplete | ticked: "Repair" |
| `Unknown` | the status could not be read (the file does not run here) | not ticked, the reason under it |

On NixOS, Nix is the better install: it updates the programs with the system. atelier says so above the programs, with
each program's `nix profile add github:sachahjkl/<repository>`, which the person copies. The boxes stay: a carried file
runs where `/lib64` has an interpreter (nix-ld), and `trame:setup` makes the installed copy run by itself on NixOS. A file
that does not run there reads as `Unknown`, as on any system.

## Uninstall from Atelier

A program that is installed (`Older`, `Current`, `Newer` or `Repair`, and not installed by Nix) has a quiet Uninstall
button at the end of its row on the Programs step. Atelier never deletes a program's files itself: it runs the program's
own `--uninstall` (for a carried program, from the carried file in the scratch folder so that Windows does not try to
delete a running file; for Atelier itself, `setup.uninstall` with `setup.remove_later` when files stay until exit).

1. **The look.** When the person clicks Uninstall on a carried program, a worker checks whether a copy runs (`open_read`,
   as before an install). Atelier's own row skips this look.
2. **The confirmation.** One modal confirmation (`ui.confirm_open`, danger intent) asks before anything is removed.
   When a copy runs, the confirmation names that it is open and offers "Close and uninstall"; otherwise it offers
   "Uninstall". Both say that settings and data stay.
3. **The uninstall** (on a worker): if a copy runs, `close_program` closes it first (`--quit`, then `processes_end`,
   then wait for the file to be free); then `<scratch> --uninstall` runs, and `--status` is read again. Meanwhile the
   row shows a spinner ("Uninstalling…"), its box is disabled, and the Programs step waits before advancing to Licences.
4. **Afterward.** Once uninstalled, the row's state becomes `Absent` and its box stays unticked: a person who just
   removed a program does not want Atelier to tick it for reinstall at once. A toast announces the result; a failure logs
   the full output.

Refused: a second uninstall step or a batch-uninstall checkbox mode. Programs are uninstalled one by one from their row,
with confirmation.

## atelier's own row

atelier is the first row of the Programs step, as one program of the suite: its logo, its name, the line "App manager", its version and its state, with the same badges
and the same box rules (`state_ticked`, `programs.ticked`). The person installs atelier as they install the others, in
the same list, after the same licences, with the same stepper. Nothing asks it at the start.

Refused: the toolkit's setup dialog at the start of a copy that is not installed (`prefs_page.install_offer` with an
offer, on Windows). It was an installer in front of the installer: a second window over the first step, with its own
words and buttons, which asked a question that the list asks anyway. `--setup`, the settings' Installation page and
Settings > Apps' Uninstall still open the toolkit's page or dialog, as in every program: those are about atelier alone.

Its row differs from a carried program's in what runs, not in what it shows:

- **Its state** is `trame:setup`'s facts (`setup.facts(setup_options())`, on a worker), not a `--status` of a file:
  atelier is the running process. `prefs_page.Install` keeps only whether this is the installed copy, so the row reads
  the facts itself; the read is a few `stat`s. The facts map onto the states:

  | `setup.State` | State |
  |---|---|
  | `Not_Installed`, `Removal_Scheduled` | `Absent` |
  | `This_Copy` | `Current` |
  | `Other_Copy` | the installed version against `APP_VERSION`: `Older`, `Current` or `Newer` |
  | `Repair` | `Repair` |
  | `Nix_Package` | `Current`, without a box: the Nix configuration installs it |

- **Its licences** are in atelier itself. The bundle does not carry atelier.
  Embed the MIT text and the generated third-party notices in the executable. The licence reader works without a catalogue.
- **Its install** has the same three phases. Unpack is `Skipped`: the source is the running file, which holds nothing to
  take out, and a stepper that marks it done would claim work that never ran. Install is "Copy":
  `setup.install(setup_options(), desktop_shortcut = false)` copies the running file (the program and its bundle) into
  its folder, writes its menu entry and its record. Check reads the facts again: the installed copy's version must be
  `APP_VERSION`.
- **Installed**, its row offers no Open: atelier is open. Its row says that it is in the applications menu.
- The NixOS notice lists the carried programs only: atelier from Nix carries no bundle.

## The steps of the window

Trame's `ui.Wizard` owns navigation. Welcome, Programs and Licences are its three pages.
The rows hold the selection across Back and Next. Checking is the pending validation of Licences.
The worker and the confirmation carry the original request. A late reply cannot change the current batch.
Back in the confirmation rejects that request and leaves Licences open. Only Finish starts the first install.
Retries belong to Installing and never reopen the wizard.

```
Welcome <-> Programs <-> Licences <-> Checking -> Installing
```

Installing is the last step: the install's progress and its result are one screen. Its own stage (`Install_Stage`,
`stage_next`) says whether the installs are under way:

```
Running -> Finished -> Retrying
              ^           |
              +-----------+ (all ended)
```

- **Running**: the first installs; some row is Waiting or Installing.
- **Finished**: no row is busy. The status card is the summary.
- **Retrying**: a retry is under way. The status card stays the summary, its "Retry the failed ones" busy, its counts
  live: going back to the progress would move the whole screen for one row.

Refused: a Done step after Installing (until 0.4.0). Every row's stepper disappeared at once for another list, a failed
row's Retry took the person back to the other screen, and the reason of a failure was one tooltip away. One row per
program, from its first phase to its result, keeps each program where the person watched it.

Each chosen program has its own result (`Result`, `result_next`):

```
None -> Waiting -> Installing -> Installed
          |            |
          v (Back)     v
        None         Failed -> Retrying -> Installing
                                   |
                                   v (Back)
                                 Failed
```

The look for running copies (`Look`, `look_next`) is one at a time:

```
Idle -> Reading -> To_Ask -> Asking -> Idle (the answer)
           |
           +-> Idle (none runs)
```

`To_Ask` exists because a dialog opens in a build: the worker's answer sets it, the next build opens the question.

- **Welcome**: what atelier is, by Froment Software, and the number of programs it carries. One button: Choose the programs.
- **Programs**: one row per program, atelier's own first: its box, logo, name, tagline, version, state. "Select all"
  and "Select none". Next is enabled when a box is ticked.
- **Licences**: the licences of the chosen programs, one section each (atelier's first), its text in a scroll view.
  Next is "Accept and install".
- **Checking**: the Licences step while the look for running copies reads, and while its question is open. Its button
  turns. The title bar shows Licences.
- **Installing**: one row per chosen program, all installing at once, each with its stepper (Close, Unpack, Install,
  Check) from the first phase to the end, in one list. Above them, the status card: while Running, the count and a bar for the whole; once
  Finished, in place, the summary ("5 programs are installed", or "4 installed, 1 failed"), the menu's note and "Retry
  the failed ones". The only button under it is Close: an install that started ends, so no Back.

  A row keeps its stepper the whole time; what changes is in place. Its end is an area of a fixed width, reserved from
  the start, so that no stepper shifts when a button appears there:
  - installed: "Open" at the end (atelier's own: none), and under the stepper the installed path, weak, with `FOLDER`;
  - failed: "Retry" at the end, and under the stepper the reason, "Details" and the output (above);
  - retried: the reason goes, its stepper starts again.

  The lines under the stepper grow the row's height. The toolkit has no size animation: they appear plainly.

Closing the window stops wizard actions. Accepted installs finish even if the window closes before their jobs start.
After the last frame, the main thread arms one Trame watchdog before detaching views or hiding the Host.
Admission is also required if startup stopped before the window opened. A refusal leaves the App and its resources
untouched. A caller that retries uses the same absolute deadline.
The interface saves the main window placement, then withdraws all Hosts on the Shared so the windows leave the
screen before any worker wait. Trame closes every post queue before it dismisses native panels. It keeps each
Host alive for its producers. The interface detaches shared Setup before closing the views that own its dialog.
It then begins retirement of the main Host. The shutdown worker joins the producers, drains detached storage
and waits for Host retirement, including detached views.
The instance stops accepting messages but keeps its name during this wait.

The interface finishes Host retirement while the log and profile still belong to this process. A worker then releases
the profile and the instance, completes any requested launch and closes the log. Both workers inherit the original
deadline. The watchdog stays armed during native destruction between workers and ends after the final worker returns.
Expiry after admission exits with status 124, even if a native destructor has not returned.
A failed final preferences write prevents both Restart and Setup's launch of the installed copy. Use the writer's final
result even if the interface already reported a write error.
An empty preferences path disables Trame's writer. For a profile that requires persistence, compare the current
user version with the writer's startup version. If they differ, the user's edits have nowhere to go and block relaunch.
Inspection profiles and demos do not require persistence.

The interface binds the preferences writer to the main window's wake target after startup and before the first
save. A batch that temporarily exceeds the available buffer can otherwise wait for unrelated input. The writer
wakes the idle interface when it can retry or when a write fails. The interface consumes each failure notification once.

## A program like the others

The startup worker prepares the task pool and one DevTools server before the wizard opens.
The first window owns that server even if the environment disables it or the connection fails.
Detach it after the last build. Finish it on the shutdown worker before draining the pool.
If the wizard fails to open, retire the prepared server without a window or a UI state.

On Linux and Windows, keep a `--setup` request until the wizard builds its views.
Only that build has the current UI state that the installation dialog needs.

atelier is a meta program, but the person meets it as one more program of the suite. Each part below is the toolkit's,
wired as papier wires it (`src/settings.fm`, `settings_view.fm`, `actions.fm`, `setup_view.fm`, `updates.fm`).
A part that atelier made in its own way would drift from the programs it installs.

- **The window**: its own title bar (`integrated_title`), with atelier's mark and name, the steps, the update's badge,
  the palette's and the settings' buttons and the window's buttons. The standard setting `window.system_title` gives the
  system's title bar instead, at once. The window's place is kept (`prefs_page.Placement_Keeper`).
- **One atelier at a time** (`trame:instance`, `host.instance_serve`): a second start encodes its launcher's activation
  token (`instance.launch_encode`) and hands it to the first, whose window comes to the front, and ends. Two ateliers
  would race to install the same programs. `--demo` owns nothing: it is for the pictures. `host.instance_serve` handles
  `instance.MESSAGE_PING`, `instance.MESSAGE_QUIT` (`atelier --quit` closes the atelier that runs, as it closes every
  program of the suite) and raising the window on a second start.
- **The settings** (Ctrl+, or the gear): `prefs_page.Page` in place of the steps, with the standard settings (theme,
  atelier's own `atelier` first, language, text, window, updates, installation, diagnostics) and atelier's own
  (`programs.ticked`). Program files and preferences start through `prefs_page.program_files` and
  `prefs_page.prefs_open` (`memory = true` in `--demo`, so demo runs read and write no user files). The file is
  `<config>/FromentSoftware/Atelier/prefs`: atelier's folders are its vendor's, then its title (`APP_FOLDER`). An older
  atelier's folders (`<config>/atelier`...) are not moved: they hold only preferences, and on Linux
  `~/.local/share/atelier` is the install of atelier 0.6.1 and before (below).
  The runtime folder keeps `atelier`: an old and a new copy still meet on the instance's socket. `docs/configuration.md` lists every preference, and a test checks it.
  Leave the page before hiding it with the Settings command or the title bar's back button. Escape uses Trame's
  editor-first rule and leaves the page only when the editor does not need the key. A modal over Settings or a
  jump within Settings keeps the page open. Once window shutdown is admitted, leave Settings before taking the
  final preferences snapshot. Leaving cancels the rest of an import and commits any valid pending field.
  A normal save keeps an active import. The Downloads profile omits wizard-only preferences, so applying an edit
  there must not read the wizard's preselection preference.
- **The command palette** (Ctrl+K): `ui.Command_Palette` over atelier's actions (the steps, the boxes, the settings, the
  updates, the install of atelier) and the settings (`:`). On the Programs step, "Open <program>" also works for an
  existing installation when Atelier knows its path and it needs no repair. Each command
  has an id, the person's keys and aliases are stored by (`ui.Keymap`, the settings `keys.custom` and `keys.aliases`).
  An "Open" line's id is `open.<slug>`: the bundle's slug stays from one version to the next, its name and the language
  do not. Its keys are read with the steps' actions, from the table the palette is given (made once per language).
- **About and What's new** (`ui.about_modal`, `prefs_page.Changelog`): "About Atelier" in the command palette opens
  the toolkit's About modal with Atelier's logo, version, toolkit version, licence, diagnostics (bundle platform,
  program count and date), website and online release notes, and a primary "What's new" button that jumps straight to
  the embedded `CHANGELOG.md` page in Settings (`prefs_page.CHANGELOG_PAGE`). After an update, a notice offers to
  open What's new once (off in `--demo`).
- **Its own install** (`trame:setup` through `prefs_page.Install`): `--install`, `--uninstall`, `--status`, `--setup` and
  the Installation page. No offer at a start: atelier's own row of the Programs step installs it (above, "atelier's own
  row"). The person opens atelier again from the menu to add a program later. The install copies the running file, which is the program and its bundle: the installed copy carries its
  programs. Its identity names no NixOS libraries: the toolkit would patch the file with patchelf, and the bundle after the
  ELF must stay byte for byte. It is the person's only (`scopes = {.User}`), never for everyone: the programs it
  installs are each in the person's profile, and a copy for everyone is updated by an administrator alone, so the suite's
  update (its own file, then the programs) could not run from it.
- **Its updates** (`trame:update`): the release's file *is* the update. The signed manifest (`update-<platform>.json` and
  `.sig`) names `atelier-<version>-<platform>[.exe]`, the program with its bundle after it, which is exactly the name
  `update.expected_file_name` expects. An installed atelier that updates itself gets the new programs too. The product's
  `max_binary` is 1 GiB: the toolkit's 256 MiB bound is for a program alone, and a bundle grows with the suite.
- **Its install folder** is the toolkit's default, the vendor's folder as for every program:
  `%LOCALAPPDATA%\Programs\FromentSoftware\Atelier`, `~/.local/opt/FromentSoftware/Atelier`. atelier gives no folder of
  its own (until 0.6.1 it gave `atelier`, beside the default).

  On Windows an older install stays where it is: the system's record names its folder. Linux has no record, so after the
  update an atelier of 0.6.1 or before, which runs from `~/.local/share/atelier`, finds no install in the new folder.
  Its own row reads `Repair` (the menu entry and the icons are there, but they run another file) and is ticked; until it
  is installed again, the copy is not the installed copy and does not update itself. Its install writes the new folder
  and points the menu entry there. The old folder (the program and its bundle) stays on the disk: the person deletes it.
  Refused: a move of the old install, or its removal by atelier. The project keeps no compatibility layer, and the
  row already says what to do.

  The carried programs install into the folder of their own release's toolkit: a release built before trame
  0.282.0 goes to `$XDG_DATA_HOME/<slug>`, a newer one to the vendor's folder. atelier reads `--status`, never a path, so
  both work; `ateliertool live` looks for both.

Refused: an update file of atelier without the bundle (the toolkit's `release.package_` writes the program alone). The
installed copy would then carry no programs, or the programs of its first install for ever.

### The suite's updates, from atelier

The person updates the programs from atelier in two moves: atelier updates itself, then installs what its new bundle
carries. The only trusted channel is atelier's own signed update: a new atelier release carries the programs' latest
versions. Each release checks its selection. The installed Atelier verifies the signature and SHA-256 through
`trame:update`.

1. **Check.** "Check for updates" (a button in the Programs step's head, the palette's command) asks the updater now.
   Its button turns while the updater checks.
2. **What is newer.** When a newer atelier is on offer, a worker downloads the small manifest published beside that
   release, `atelier-<version>-<platform>.json` (the new bundle's `bundle.json`). It is not signed: it decides only what
   is *shown*, never what is installed. A banner above the list says "A newer suite is available (atelier 0.4.0): Papier
   0.25.0, cliche 0.9.0 are newer than what this copy carries", and each such row has a note "0.25.0 available". When
   the manifest cannot be read, the banner names atelier's version alone.
3. **Update.** "Update atelier and the programs" asks the updater to download, check and put the new file in place
   (`update.install_now`; the updater's rules decide where: the running file, installed or not). Once it is in place,
   atelier closes and starts its new copy with `--after-update`. When the updater already put it in place by itself,
   the button requests the same restart. Both paths use the normal shutdown and require a successful preferences save.
4. **After the update.** `--after-update` opens on the Programs step with the line "atelier is up to date: choose what to
   update.". The rows whose installed version is older than the new bundle's are ticked by the usual rule (`Older`).
   The person installs as always, with the question about the programs that run.

The check and install buttons queue requests through Trame. A worker takes the updater's lock so the window can keep
drawing. An install request names the offer shown in the window. If the offer changes before the worker takes the
request, the updater rejects it and the person can choose again.

At shutdown, let Trame finish local placement and record the version under its lock. Keep one updater
reference until the final status is copied. Only a successful install of the requested version can start
the suite with `--after-update`. The catalogue never delegates an installation of another program to this path.

When atelier is already the latest, the answer to the check is "Everything is up to date" (a toast), and the rows that
are `Older` already offer "Update from …". When the check fails (offline), the toast says "The updates cannot be
checked:" and the reason. Nothing waits for it.

The pure parts are in `src/suite.fm` (what is newer, the banner's words), tested by `suite_test.fm`.

Refused: reading each program's own update manifest from atelier and installing those files. That is a second way to
install a program, beside the bundle, with as many keys as programs; the bundle's file is already signed as a whole.

### Everything is read from the bundle at the start

The bundle is read by its path, at the offsets of its index. The updater puts a new file at that path while atelier
runs (Linux renames over it; Windows renames the running file aside). A read after that would read the new file at the
old offsets. So the start's task reads all that atelier will need: the logos, the licences (a few kilobytes each), and
each program's file taken out to the scratch folder. After it, a run never reads the bundle again. A file taken out
again at an install (its first try failed) is checked against its SHA-256, so a new bundle under it fails clearly.

### The debug panels

A build with the devtools has four panels (`trame:debug`, Ctrl+Alt+Shift+D), registered at the window's start
(`debug_panels.fm`):

- **Steps**: the step, the install stage, the look and its batch. The acts are the step buttons' own (Next, Back, Select
  all, Select none, Retry failed), with the same guards (`action_enabled`).
- **Programs**: one section per row: its state, its result, its phase, its file taken out, its output. "Read status"
  asks its `--status` again, as at the start. The state can be set by hand, to see a row in a state that no run gives.
- **Bundle**: what the manifest says. "Delete the files taken out" empties the scratch folder while no row is busy: the
  next install then takes its file out again and checks it, the path of a retry after the bundle changed.
- **Updates**: the updater's phase and the newer suite on offer. "Check now" is the Programs step's button; "Read this
  suite" reads the manifest of the version typed, as an offer of the updater does.

A failure on demand goes through the real path: with "Fail the next install" on, the next install job ends before its
Unpack with a reason that says so, and the row shows its Retry. A failure faked by setting the row's result would skip
the job and its answer, which are what Retry starts again. No panel reads the disk or the network on the window's
thread: each act that does is a task, as the buttons' are.

## The command line

- `atelier`: the window.
- `atelier list`: atelier, then the programs carried, their version and state, no window.
- `atelier install <slug>… | all [--close]`: those programs installed without a window (what the CI's live check runs).
  The slug `atelier` is atelier itself; `all` includes it. The exit code is 0 when each one installed. A command line
  asks no question: a program that runs is reported and left as it is (exit 1), unless `--close` allows atelier to close
  it first, as the window's "Close and install" does.
- `atelier uninstall <slug>… | all [--close]`: those programs uninstalled without a window (exit 0 when each one
  uninstalled or was not installed). The slug `atelier` is Atelier itself; `all` includes it. A program managed by Nix
  is left as it is. A program that runs is left as it is (exit 1), unless `--close` allows Atelier to close it first.
- `atelier --install`, `--uninstall`, `--status`, `--quit`, `--setup`: Atelier's own install (`trame:setup`), as in every
  program.
- `atelier prefs`, `atelier set <name> <value>`, `--pref name=value`: the preferences.
- `atelier --bundle <file>`: read the programs from another file (a bundle built by `ateliertool bundle` without the
  program: development).
- `atelier --look=dark|light`: `--pref appearance.mode=dark|light` for this run (the pictures).
- `atelier --after-update`: the window on the Programs step after atelier updated itself (the suite's updates, above).
- `atelier --demo --demo-case failure|update`: the demo with a failed install, or with a newer suite on offer (the
  pictures).
- `atelier --version`, `atelier --help`.

These installer and updater commands describe Linux and Windows. On macOS, the public window updates Atelier itself.
`list` and `show <slug>` read the public pins or a private catalogue. See [macOS distribution and installation](macos-catalogue.md).

## The layout

Every gap and inset of atelier's views is a step of the toolkit's spacing scale (`ui.SPACE_1` 0.25 to `ui.SPACE_6` 1.5
font sizes), through the toolkit's role for it (`ui.space(ui.CARD_PAD)`): the page's margin, a card's inset (the same on
its four sides), a list row's inset, the gap between groups, between lines, between an icon and its words, between
buttons. The scale is the suite's ([trame's src/md/features/spacing.md](https://github.com/sachahjkl/trame/blob/master/src/md/features/spacing.md)):
atelier keeps no scale of its own, so its pages and the programs' line up. The scale was atelier's until 0.6.1; the
toolkit took it, with the card, the list card and the well. Until 0.5.0 each place had its own value (0.3, 0.45, 0.6,
0.9): no two places lined up, and a button touched its panel's edge.

Three gaps are no role and stay a bare step or a hand-made gap: the page's top under the title bar (`SPACE_4`, as the
toolkit's settings), the title bar's insets, and the body's right margin, which is `PAGE_MARGIN` less the scroll bar's
room. The page's margins are set once, around the step's column: the cards and the lines inside it fill it.

One level of framing:

- a group (a notice, the install's status) is one card (`ui.card`); its button sits inside its inset, centred on its
  line;
- a list (the programs, the installs, the welcome's programs) is one list card (`ui.list_card`, `ui.card_row`) whose
  rows are split by hairlines, never a stack of framed rows;
- nothing framed goes in a card: a failed install's output is a well without its edge (`ui.well(edge = false)`), on
  the row's text column;
- what is not a group stays on the page, unframed: the welcome's head, the list's head, the licences' sections. A
  licence's text is a well on the page, not in a card.

The cards end on the page's margin, where the bottom buttons end. The body's scroll bar sits in that margin: the right
margin of the body's lines is the page's margin less the bar's room, so nothing moves when the body starts to scroll.

Refused until 0.6.1: the toolkit's `ui.card`, whose inset differed above (0.9) and at the sides (1.1) and which added
a gap after it. Since trame 0.282.0 its card has one inset on four sides and no gap after it, so atelier uses it.

The well's text keeps its inset above and below inside its scroll view, not as the well's `pad`: the text then scrolls
to the well's edge instead of being cut at the inset. In the machined finish a well without its edge still shows its
carved lip; that is the toolkit's well, the same as the licences'.

## Subtle points

- The scratch folder is atelier's, under the user's cache folder, never `/tmp`: on many systems `/tmp` is in memory, and
  the bundle is more than 100 MB.
- A Windows program of the GUI subsystem writes its `--status` text to the pipe atelier gives it
  (`process.console_write` writes to a usable standard handle first).
- atelier's `--status` is its own install's. The `--status` atelier runs is a carried program's, in a process of its own.
- Only the installed copy updates itself (`update.auto`), as in every program: a file run where it was downloaded is
  updated by the settings' Check now.

A tag push must name a signed annotated tag and the source version. Check the tag object again before publication.
A manual Release run on master checks both packages and the Apple Silicon artifact without signing or publishing them.
Run the Linux installer's licence check outside the Nix shell. The installer uses the system loader.
The shell can mix Nix libraries with an incompatible system glibc.
Tag publication requires a successful manual Release run on master for the exact commit.
The final job must use the same verification attempt and the exact package artifacts that passed verification.
Create one release with the Linux and Windows files, the DMG, its checksum and its signed update manifest.

The site takes its version from the changelog. Trame uses one download list for the modern chooser and the classic links.
Both pages distinguish the bundled Linux and Windows installers from the Mac catalogue, where each app needs a separate download and manual installation.
The custom footer uses Trame's origin credit so both versions show it once. The classic home keeps its tagline in the main content.
Keep the current site until the release files, checksums and signed updates are public.
Recheck master after Release finishes.

## Mac installation

Keep the workshop blueprint in the Atelier repository. The image contains the product name and installation text.
Trame supplies the Finder layout. Keep the artwork outside the signed application.

## File Index

- [macos-catalogue.md](macos-catalogue.md): public downloads, private catalogue and macOS trust boundary.
- [infrastructure/release-publication.md](infrastructure/release-publication.md): link the signed tag, qualified product snapshot and public installers.
- [third-party-notices.md](third-party-notices.md): Atelier's executable notices and their inclusion in the Mac package.
