---
type: Checkpoint
title: Paused work on reports 028–029 and Erfan's bookmarked sculptures
key: checkpoints/museum_sculpture_rotation_pause_2026_11_17
namespace: default
description: The current release remains available while the next geometry and art
  iteration is paused at Erfan's request.
tags:
- museum
- flicker
- sculptures
- paused
status: stable
generated:
  by: mcp-memory/0.2.0
  at: '2026-11-17T20:11:44Z'
created_at: '2026-11-17T20:11:44Z'
updated_at: '2026-11-17T20:11:44Z'
---

Erfan requested a pause so he can play the promoted macOS app. Stop until he asks to resume. Branch codex/museum-sculpture-collection was created from 43e9f5f; the current playable build is still e88ff5a and there has been no build or promotion for the new task. No project processes running at pause. Implementation and art validation are unfinished; leave current task sources uncommitted.

Reports 028 and 029 share seed -1166061396, active wings 1/2/3 and generation ceefc9c695f99684509403c40f156c84df81cfaa012207244fb1486c65f9dd1d. Crosshairs intersect z126 at x≈-8.84 and +8.35. The green winter-garden end screen exhibits a pale strip and the Cross Gallery shows a patch of neighboring green plaster. Existing plan skipping of the incoming central room's entire end and neighboring full-depth walls/perpendicular end caps indicate an inter-wing boundary issue; diagnosis and a fix need multi-wing regression. The only changed existing game-related script is the source harness scripts/tools/test_museum_draft.gd with MUSEUM_REPORT_REVIEW=28; the source GPU run with Balanced and --seed -1166061396 generated 34 baseline camera/translated/inside/outside JPGs in captures/museum-collection-review/before. No runtime geometry change yet. Test globally across adjacent wing transforms including overhang, arch, roof joins and staggered 6/9 m heights; preserve old photo eligibility and replay identity.

All nine submitted bookmarks were checked against Blendkit's live per-asset metadata (isFree=true, royalty_free for all). Bathing Goddess is already present. Eight new requested works and two additional CC0 choices, Carved Wooden Elephant and Bronze Ray, downloaded and finished Blender conversion before the pause. Untracked task files include scripts/tools/fetch_museum_sculptures.py, docs/assets/museum/sculpture-rotation.json and ten assets/models/museum directories. The manifest pins sources, versions, file IDs, original hashes and actual license codes. No source-game model review, final art selection/orientation, room placement, geometry fix or export has been done. Royalty Free game distribution requires protection against direct extraction; local private evaluation is authorized. Reimport models, run the existing Godot asset harness, review the source model renders and adjust where necessary. Complete visual catalog, deterministic in-room rotation and focused source/GPU/VR checks before build. Reclaimed 2.09 MiB of redundant search dumps. All captures use 23.94 MiB; baseline and previous review evidence retained. Related: checkpoints/museum_collection_galleries_facilities_2026_11_17.
