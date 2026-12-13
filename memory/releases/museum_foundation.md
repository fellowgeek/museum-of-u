---
type: Checkpoint
title: Museum foundation macOS promotion and proposal handoff
key: releases/museum_foundation
namespace: default
tags:
- museum
- release
- validation
- cleanup
status: stable
generated:
  by: mcp-memory/0.2.0
  at: '2026-11-12T04:20:28Z'
created_at: '2026-11-12T04:20:28Z'
updated_at: '2026-11-12T04:20:28Z'
---

Completed requested proposal/research, separate memory, obsolete documentation/files cleanup and initial active-horror removal. Source commit b13696ddc71567d44f04049ce1eb6bf5d49551bc; source checkpoint follow-up f64f705. Proposal commit 3b7514d and memory reset 9a25757. Build command ./build.sh macos --promote succeeded on Godot 4.7.2, staged at captures/releases/20261112T041757Z-b0n1nyuh and promoted into build/. No --verify, exported app launch, package smoke test or Windows export. Existing active settings/player data preserved. The transitional bundle is build/Backrooms.app; visible application and user data are Photo Museum. Main build log captures/photo-museum-proposal/build-macos.log; import/export logs retained in the release run; no error or warning matches in them. Release build metadata retained locally without post-build re-verification.
Source evidence: implementation/museum_foundation and docs/museum_foundation.md. Headless museum policy, VR game, menu settings/lifecycle, deliberate travel, static photos, generation cache, desktop/VR streaming, physical impacts and opt-outs passed. 358 room descriptors, 243 photo-placement chunks, 3072 cache comparisons. Metal foundation assertions and three source views reviewed; inherited world only, no room-surface changes. Python context 5 + launcher 10 + release-safety 10 tests passed; catalog 13 topics/84 retained tests; 1067 local document targets/anchors and whitespace passed. Initial engine startup crash and rapid audio shutdown diagnostics have original/retry/final logs; complete reruns passed after reimport/harness audio-drain fixes. No physical-headset claim.
Cleanup: previewed then applied clean_release_payloads.py after successful promotion, removing 2,986,210,443 bytes of staged/rollback app payloads. Removed obsolete proposal render scratch/broad search scratch and redundant staged/rollback docs after inspecting names and symlinks; kept release metadata. Total reclaimed approximately 3,014,541,408 bytes (2.81 GiB). Remaining captures logical 107,966,392 bytes; du reports 107 MiB allocated. Retained source validation/failure evidence, final atlas QA, inherited-memory recovery and existing pending player/VR/bug evidence. captures/.gdignore and tracked poses preserved; cleanup never touched build/. Detailed accounting captures/photo-museum-proposal/cleanup-result.json.
Handoff: Erfan reviews proposal/atlas and asset shortlist. Architecture, external Photos loader and proposed selected assets remain unimplemented/unimported. Recommend the Sky Court + Long Gallery vertical slice next, after review. First current-package checks: start a new visit, walk/interact and save/reload without horror; X toggles neutral diagnostics; physical VR entry/movement/hands/menu/desktop return. Existing rooms/materials and referenced dormant hazard helpers are transitional. All future sourced assets must be free to obtain and commercially usable; shortlisted free CC0 BlenderKit/Poly Haven/ambientCG candidates are research, not downloaded-model validation.
