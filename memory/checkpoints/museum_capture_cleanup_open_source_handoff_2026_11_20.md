---
type: Checkpoint
title: Capture cleanup and fresh open-source session handoff
key: checkpoints/museum_capture_cleanup_open_source_handoff_2026_11_20
namespace: default
description: Erfan accepted the tree fix, requested removal of generated captures,
  and asked for a prompt to start the separate public-source branch.
tags:
- museum
- cleanup
- open-source
- release
status: stable
generated:
  by: mcp-memory/0.2.0
  at: '2026-11-20T16:27:57Z'
created_at: '2026-11-20T16:27:57Z'
updated_at: '2026-11-20T16:27:57Z'
---

Erfan said everything looked good after the encrypted Mac tree-grounding release for 042/043 and requested clearing captures and temporary files, followed by a prompt for a fresh session. At clean main 3caa365, confirmed no active export, Godot or compiler process. Inspected every capture family and stage/rollback inventory. Moved the sole legacy active Backrooms settings snapshot from an old release rollback into the local Museum of U Release recovery directory with 0600 mode, verified identical bytes, and cleared 2,059 generated files including superseded captures, test logs and stage/rollback support. Retained captures/.gdignore and tracked poses_1930.json and poses_1947.json. Removed regenerable Godot imported/exported/shader caches, Python bytecode and known Finder metadata outside build. Reclaimed about 545 MiB, with 8 KiB remaining in captures. Godot editor state, export credentials, local encryption key/templates, source assets, builds, current player settings, photos, screenshots and bug reports were preserved. No new build; Git status, scoped diff and tracked guards checked. Historical checkpoint links into generated captures now describe deleted evidence.

Fresh-session prompt supplied in chat. It directs the next session to create a private open-source branch from current main in isolation, produce a playable source edition with redistributable replacements and optional local import instructions, verify artist/media rights and choose a code license with Erfan, test with official Godot templates from a fresh checkout, and prepare a history-free public snapshot without publishing. The full-art encrypted downloadable release path remains on private main, subject to its own packaging rights. No preparation branch or new chat was created. Related: checkpoints/museum_open_source_root_audit_2026_11_20, checkpoints/museum_full_art_binary_proposal_2026_11_20, checkpoints/museum_encrypted_desktop_release_2026_11_20, checkpoints/museum_grounded_woodland_042_043_2026_11_20.
