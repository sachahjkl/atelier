# Pure-Formula Atelier

## Purpose

This document records the architecture of the pure-Formula implementation of Atelier in `src_fm/`, `build.fm`, and `tests_fm/`. It delivers the Froment Software installer and updater with zero Odin, C, Rust, or Zig dependencies over `gt:` (`gui_toolkit/src_fm`) and the Formula standard library.

## Irreducible Constraints

1. **Zero UI thread blocking.** All network requests, SHA-256 verification, archive decompression, file extraction, directory removal, and configuration writes run on `gt:tasks` worker threads.
2. **Verify before install.** An archive's SHA-256 digest is verified in constant time (`formula:crypto`) before any file is extracted or replaced.
3. **Atomic writes and safe paths.** Every extracted file is placed with `gt:fsx.write_file_atomic`. Any archive entry containing absolute paths, backslashes, drive prefixes, or `..` traversal components aborts extraction.
4. **Zero global UI state.** Application state, catalog entries, worker jobs, and host handles live in caller-owned structs allocated explicitly.
5. **Headless verification.** All automated tests and frame benchmarks run strictly headless (`--frames=N`, `--bench`) without opening any OS window.

## Explicit State Machines

### Application Entry Status (`App_Status`)

```
Not_Installed ──► Downloading ──► Installing ──► Up_To_Date
     ▲                 │               │              │
     │                 ▼               ▼              │ (Remove)
     └────────────── Error ◄───────────┘              ▼
                       │                        Not_Installed
                       └──► Downloading (Retry)

Update_Available ──► Downloading ──► Installing ──► Up_To_Date
```

- Manifest loads compute the resting state from `installed_version` and `latest_version` using `semver_compare`.
- Active workers publish progress (`0..1000`) and stage transitions through `Atomic(u32)` fields on `App_Entry`. The UI thread reads those atomics without locks and requests redraws while work runs.

### Feed Refresh Status (`Feed_Status`)

```
Idle ──► Fetching ──► Ready
            │
            └──► Error
```

## Channel Layout and Safe Teardown

Each asynchronous concern owns a dedicated `gt:tasks` channel:

- Channel `0`: release feed HTTP fetch (`Feed_Fetch_Job`).
- Channel `1`: asynchronous JSON state persistence (`gt:config.Async_Save_Job`).
- Channels `2 ..< 2 + MAX_APPS`: per-app install, update, and removal jobs (`App_Action_Job`).

Because each app owns its own channel, multiple installs run concurrently without cancelling sibling jobs. On exit, `atelier_shutdown` calls `tasks.pool_cancel_and_wait` on every active channel before freeing heap slabs or destroying the host.

## Archive Formats

The extractor handles three pure-Formula archive pipelines:

- `.tar.gz`: RFC 1952 decompression via `formula:compress.gzip_decompress`, followed by POSIX/PAX/GNU tar iteration via `formula:tar`.
- `.zip`: Central Directory parsing and extraction (Stored, Deflated, Bzip2, LZMA, PPMd) via `formula:zip`.
- `.7z`: 7z archive parsing and folder decoding (Copy, LZMA, LZMA2, Deflate, Bzip2, PPMd) via `formula:sevenz`.

## Refused Alternatives

- **In-place file overwrite without SHA-256 check.** Writing directly while streaming risks leaving half-written or tampered binaries if a connection drops or checksums disagree.
- **Per-frame filtering or Markdown reparsing.** Both the filtered catalog view and the right-hand release notes `markdown.Document` cache their results and recompute only when inputs or selection change.
- **Large stack buffers on worker threads.** Worker stacks on Linux are 512 KiB; archive decompression and HTTP transfer buffers are allocated explicitly from OS memory and released on completion.
