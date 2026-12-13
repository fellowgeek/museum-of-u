---
type: Checkpoint
title: Museum root cleanup and main fast-forward
key: checkpoints/museum_root_cleanup_main_2026_11_20
namespace: default
description: Removed redundant root folders, archived eight originals and fast-forwarded
  outdoor into main.
tags:
- museum
- cleanup
- release
- credits
status: stable
generated:
  by: mcp-memory/0.2.0
  at: '2026-11-20T15:14:32Z'
created_at: '2026-11-20T15:14:32Z'
updated_at: '2026-11-20T15:14:32Z'
---

Erfan authorized deletion of unneeded root items and requested merging the work to main. Cleanup commit 9e122e9 on outdoor was fast-forwarded into local main from 802fe8f. That also brought in outdoor's existing woodland and branding commits. No runtime behavior changed and no new build or packaged test ran.

Removed root addons/ (only Finder metadata), output/ (duplicate atlas and scan guard), and root Finder metadata. Moved all eight local photo originals to ~/Pictures/Museum of U Source Album and verified each against its earlier Git blob. Removed the tracked empty guard and kept both photos/ and Photos/ ignored. Documented how to add a portable album back, and preserved the home library, portable discovery, all 21 bundled sample originals, builds, runtime assets, authoring inputs and local Godot state including export settings. The blueprint generator now writes one PDF beside the proposal. Its regenerated 18-page output matched the tracked docs copy byte-for-byte.

Confirmed that Credits & Licenses → Museum contributors is available from title and pause. Both export presets include the contributor file and upstream XR notices. The prior macOS export log records inclusion of all three. The simulated packager checks every existing model path enumerated by museum asset manifests for its name and artists in the notice. Crediting the creators and permission to redistribute their raw assets are separate; the public-source audit blockers remain.

Godot 4.7.2 headless test_menu_system.gd and MUSEUM_MUSIC_REVIEW=1 test_museum_draft.gd passed with the root photos folder absent. Verified offline credits, first-run 21 byte-identical samples, portable/home precedence, soundtrack transitions and packed sample copying. All 16 Python packaging tests, agent catalog, both ignore rules and scoped diff checks passed. Logs: captures/root-cleanup/. Removed about 84 MiB of verification fixtures; captures now about 91 MiB including retained release/player evidence. Related: checkpoints/museum_open_source_root_audit_2026_11_20 and checkpoints/museum_credits_menu_2026_11_17.
