# Sparkle Provenance

- Version: 2.10.1
- Upstream: https://github.com/sparkle-project/Sparkle/releases/tag/2.10.1
- Release archive: `Sparkle-2.10.1.tar.xz`
- Archive SHA-256: `1a856d2a9edb8e628de88121d7be04cf0e2167f8641650b78fca00b14244cf27`
- Retrieved: 2026-12-11

`Sparkle.framework`, the command-line tools, `LICENSE`, and `INSTALL` come from
that official archive. The universal framework remains inside the repository's
existing `Sparkle.xcframework` wrapper so both SwiftPM and the Xcode project use
the same pinned binary.

To update Sparkle, download the next official release archive, verify and record
its SHA-256 before extraction, replace only the vendored Sparkle files, and run
the focused build and signature checks. Never generate or rotate Battery Panic's
private update key as part of a framework update.
