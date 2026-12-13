---
type: Checkpoint
title: Windows x64 build and local promotion
key: checkpoints/museum_windows_release_2026_11_22
namespace: default
description: Windows-only release export from the current checkout and local promotion.
tags: []
status: stable
generated:
  by: mcp-memory/0.2.0
  at: '2026-11-22T20:06:30Z'
created_at: '2026-11-22T20:06:30Z'
updated_at: '2026-11-22T20:06:30Z'
---

Erfan explicitly requested Windows. `./build.sh windows --promote` completed with Godot 4.7.2 (ed1daf0bf) and promoted the 467,932,123-byte `build/Museum of U-Windows-x64.zip`. Export source was 447e72ca2456dd0f2ec429bf216bf9b96e76060d plus pre-existing `project.godot` and 16 texture `.import` edits, all preserved. No task-owned source changes or source commit. `python3 scripts/tools/test_build_release.py` passed all 19 simulated release tests. `python3 scripts/tools/agent_context.py --check` and `git diff --check` passed. Import and Windows export logs had no warning/error diagnostics and remain under `captures/releases/20261122T200556Z-4xyz3ln6/`. Cleanup preview and `--apply` matched for four staged payloads totaling 996,887,429 bytes; captures now use 36 MiB, mainly prior release logs and GPU evidence. Native Windows playtest pending: extract the complete ZIP, run Museum of U.exe, start a new visit and check that sample photographs appear in a fresh library. Promotion was local. Related checkpoints: `checkpoints/desktop_release_docs_2026_11_20` and `checkpoints/museum_desktop_release_2026_11_20`.
