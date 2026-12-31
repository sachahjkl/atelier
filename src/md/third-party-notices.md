# Atelier's third-party notices

Atelier owns one notice file for its executable. Generate it from the pinned Trame checkout and the Formula licence.
Trame also reads the locked Cargo dependencies of Atelier's native text backend on Linux and Apple Silicon.
Windows uses DirectWrite. The development shell needs Cargo and Rust for metadata, even with prebuilt native code.
Keep the same notice file for all three targets. Compare it with fresh output in `check`.
The installer reads Atelier's own licence texts from its executable. Each program in its catalogue retains its own notices.

The Mac packager takes Atelier's `LICENSE` and `THIRD-PARTY-NOTICES` from the application root. It copies them into
`Contents/Resources` before signing. These files describe Atelier and do not depend on a catalogue or its contents.

The first signed Atelier commit (`354795d6`) includes the Froment Software mark under `site/img` and the project's
MIT licence. The installer uses a byte-identical copy under `assets`. Keep the mark with Atelier's own artwork.
Only the dependency notices come from the pinned libraries.

## The Windows Agility SDK licence

The Windows executable embeds the Agility SDK runtime. Its package carries the SDK's original licence beside the
executable. Use the local licence staged by Trame with the runtime in `build/D3D12`. Verify its raw bytes against the
existing SDK notice pin. This ties the notice to the embedded runtime without a second download or a second digest.

Both unsigned package verification and the signed publication gate require the exact filename and pinned bytes.
Only the Windows package adds this file. The notices of the bundled programs remain separate.
