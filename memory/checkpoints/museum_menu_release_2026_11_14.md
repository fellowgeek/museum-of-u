---
type: Checkpoint
title: Photo Museum naming, simplified menus and dual-platform release
key: checkpoints/museum_menu_release_2026_11_14
namespace: default
tags: []
status: stable
generated:
  by: mcp-memory/0.2.0
  at: '2026-11-15T02:05:13Z'
created_at: '2026-11-15T02:05:13Z'
updated_at: '2026-11-15T02:05:13Z'
---

Completed user-requested app/package rename, menu simplification, Windows export and generated-data cleanup. Erfan replaced .git in the same checkout mid-task; all source changes were included in his fresh initial commit d9958e2fc7f97394079d5932fd47623a40016e8d (initial museum commit). Original Backrooms repository was not touched. No agent source commit was made because the new initial commit already contained the finished edits and the working tree was clean.
Changed scripts/ui/application.gd: removed Saved Games and Presets from title/pause, Save Game from Exit, preset selection/run naming/World Setup and obsolete density summary from New Game. Retained seeds, photo-folder access, settings, VR, internal recovery/save/preset helpers and existing player data. Export names Photo Museum.app, Photo Museum.exe/.pck and Photo Museum-Windows-x64.zip; macOS bundle ID com.erfan.photomuseum. Legacy backrooms.settings.json retained for compatibility. Release promotion retires legacy bundle into rollback, with safety test. Updated export presets, build/cleanup tools, menu tests/capture harness, README and owning docs/catalog.
Validation: headless test_menu_system.gd PASS; normal test_menu_lifecycle.gd PASS; VR_MENU_ONLY=1 lifecycle PASS; GPU capture_menu_system.gd -- museum-menu PASS, small/wide title/setup and exit inspected. 14 test_build_release.py unit tests PASS, including new-name cleanup protection and legacy-bundle retirement. agent_context.py --check PASS (13 topics/85 tests); diff check passed before repository replacement. Only expected missing optional source backrooms.settings.json fallback warnings; no script/assertion errors. ./build.sh all --promote completed successfully from d9958e2, import/export diagnostics accepted, macOS and Windows promoted. No exported-game launch, --verify or package re-verification. Erfan owns Windows/macOS/headset playtest.
User explicitly requested all captures and unused old data cleanup. Inspected capture tree/symlinks; all 408 staged photo files had no unmatched image copies against source/build photos. Deleted 9781 historical generated capture/staging files and Python caches, then after successful promotion previewed/applied clean_release_payloads.py and removed remaining generated captures/logs. Deleted 823 stale .godot/imported files (1,406,914,493 bytes), unreferenced by any extant source .import sidecar. Total measured reclamation 9,499,918,453 bytes (includes this build staging/rollback); captures now 8 KiB containing only .gdignore and two tracked camera fixtures; .godot 2.2 GiB retained active imports. All source test/build results recorded here because user requested removing capture evidence. Preserved player photos/settings/saves/bug reports and current releases; prior capture evidence paths no longer exist. Previous source commit references belong to retired Git history.
Next: Erfan extracts complete build/Photo Museum-Windows-x64.zip and runs Photo Museum.exe, checks menu absence, New Game, pause/resume, settings, photo loading and VR if available. macOS counterpart build/Photo Museum.app. Earlier gallery/backstage player-feedback dependency remains pending; no player acceptance inferred.
