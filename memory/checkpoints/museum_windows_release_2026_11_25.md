---
type: Checkpoint
title: Windows x64 release of the integrated museum
key: checkpoints/museum_windows_release_2026_11_25
namespace: default
description: The Windows x64 archive from main is available locally for Erfan’s native
  playtest.
tags:
- museum
- windows
- release
status: stable
generated:
  by: mcp-memory/0.2.0
  at: '2026-11-25T23:50:26Z'
created_at: '2026-11-25T23:50:26Z'
updated_at: '2026-11-25T23:50:26Z'
---

Promoted the Windows x64 release of Museum of U from clean main commit 7fe6e2177d8089c8423f0bb3b7a11e72e066fbe6. Erfan requested a Windows build of the integrated museum. The local deliverable is `build/Museum of U-Windows-x64.zip` (555,606,725 bytes). Game code and runtime inputs required no changes. The release uses the standard Balanced startup settings.

`python3 scripts/tools/test_build_release.py` passed all 19 simulated packaging tests. `python3 scripts/tools/agent_context.py --check` and `git diff --check HEAD` passed. `./build.sh windows --promote` completed with Godot 4.7.2 (ed1daf0bf). The Godot import and Windows export logs contained no warnings or errors and are retained under `captures/releases/20261125T234935Z-d_ubz5eb/`. Packaging test output, the promotion receipt and cleanup reports are in `captures/windows-release-20261125/`.

After promotion, the preview and application of `python3 scripts/tools/clean_release_payloads.py` agreed on five obsolete staged and rollback files totaling 1,640,142,154 bytes. About 142 MiB of source captures and logs remain for release history and pending player feedback. Native Windows playtesting is pending. Extract the whole ZIP, run Museum of U.exe, start a new visit, cross three main-gallery doorways and double back to check for pauses as the rooms load. The previously promoted macOS release and its player handoff are recorded in `checkpoints/imagination_gallery_streaming_frame_pacing_2026_11_25`. Related records are `checkpoints/imagination_merged_to_main_2026_11_25` and `checkpoints/museum_windows_release_2026_11_22`.
