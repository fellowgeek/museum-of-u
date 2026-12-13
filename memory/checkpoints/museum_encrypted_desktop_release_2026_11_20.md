---
type: Checkpoint
title: Encrypted desktop export and release folder cleanup
key: checkpoints/museum_encrypted_desktop_release_2026_11_20
namespace: default
description: Keyed Mac and Windows templates provisioned, encrypted Mac build promoted,
  and redundant release files retired.
tags:
- museum
- release
- encryption
- cleanup
status: stable
generated:
  by: mcp-memory/0.2.0
  at: '2026-11-20T15:34:52Z'
created_at: '2026-11-20T15:34:52Z'
updated_at: '2026-11-20T15:34:52Z'
---

User approved resource encryption for full-art builds from private main and requested removal of unnecessary files in build/. On main, e2dce41 configured AES-256 pack directory and contents encryption for both release presets, added key/template pairing checks, and documented local templates. 5b93dcc normalized hex keys for Godot's lowercase parser and stopped producing duplicate root guides. Mac promotion transactionally retires unchanged aliases and loose soundtrack files byte-identical to bundled originals while preserving edited docs/tracks, active settings and user data.

Built local custom export templates from Godot 4.7.2-stable ed1daf0bf: release macOS arm64 + x86_64 combined as Universal 2, and Windows x86_64 via LLVM-MinGW. Key stored outside Git with 0600 mode; no key value was printed or tracked. Templates and required Windows DLLs installed under ignored third_party_assets/export_templates. The compiler warned about SDK/library deployment target differences on Intel; older Intel Mac compatibility was not independently tested. Key pairing preflight passed for both templates. The first macOS export failed signing due to AppleDouble files in the local template ZIP. Repacked that template without Finder metadata and reran successfully. No template or key installed into stock Godot paths.

Source checks: Godot headless MUSEUM_MUSIC_REVIEW=1 test_museum_draft verified 21 byte-identical samples, library behavior, soundtrack transitions and mounted fixture. A minimal Godot export-pack fixture, with unencrypted control, confirmed encrypted directory flag and absence of plaintext path and payload. 19 Python release assertions (including duplicate removal and edited file preservation), agent catalog and diff checks passed. No export package was separately launched, smoke-tested or audited. ./build.sh macos --promote passed from 5b93dcc. Import and export logs zero diagnostics at captures/releases/20261120T153349Z-xr9kwavd/. Mac player verification pending: launch app, confirm title and New visit, see artwork, hear soundtrack, check Credits & Licenses. Windows template is ready, but the existing Windows ZIP is unchanged and predates encryption. No new Windows game export was requested.

Verified the two removed loose MP3s exactly matched source tracks and four removed top-level aliases exactly matched their generated documentation. Retained build README, canonical docs, presets, active/example settings, BUILD_INFO, scan guard, Mac app, Windows ZIP, screenshots and bug reports. Removed root Finder metadata. Capture cleanup preview/applied keep 0, removed 1,819,683,678 bytes of staged/rollback payloads and deleted local compiler/source fixture scratch and duplicate rollback audio/guides. About 6.3 GiB total reclaimed, 121 MiB captures remains with source checks, compile/build logs, release support and pending player evidence. See captures/encrypted-release/ and checkpoints/museum_full_art_binary_proposal_2026_11_20. No vendor confirmation of the extraction condition has been obtained.
