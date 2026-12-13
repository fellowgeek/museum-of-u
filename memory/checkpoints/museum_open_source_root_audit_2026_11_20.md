---
type: Checkpoint
title: Museum of U public source checkout audit
key: checkpoints/museum_open_source_root_audit_2026_11_20
namespace: default
description: Fresh source runtime and packaging fixtures pass without local folders.
  Asset rights and historical content block publication.
tags:
- museum
- release
- open-source
- photos
- licensing
status: stable
generated:
  by: mcp-memory/0.2.0
  at: '2026-11-20T15:11:03Z'
created_at: '2026-11-20T15:11:03Z'
updated_at: '2026-11-20T15:11:03Z'
---

Audited source snapshot 6441c8c14150424c7a503678b443a55dcbd34734 at Erfan's request. No product files, albums, settings, published remotes or builds changed. Root photos/ is an optional portable fallback after an explicit --photos option and the existing home library. Git tracks only its .gdignore today, but eight current local originals and the old album documentation appear in Git history. Preserve local photos outside any public publication. The 21 Keep File originals in sample/ are first-run content, and assets/audio/music contains the actual soundtrack.

Keep project.godot, scenes/, scripts/, runtime assets and Godot import/UID metadata, sample/, README, docs and attribution notices. Keep configs/, export presets and build/launch helpers for developer workflow. The build wrapper expects a Git checkout and Godot 4.7.x export templates. Keep tracked captures/visual pose fixtures and scan guards where local folders exist. Exclude local build payloads/player data, generated captures, .godot and .mcp_memory caches, local third_party_assets authoring inputs and tracked internal memory from a curated public baseline. The addons folder contains only Finder metadata. The tracked output PDF is byte-identical to the documented blueprint atlas and can be consolidated if the generator is changed to write one copy. Local outdoor recording overrides are optional and the birds have a bundled fallback.

The tracked tree is about 515 MiB, including 424 MiB assets and 76 MiB sample. Existing history holds 1.25 GiB of packed objects and old album media. Current project has no root source license. Two current museum asset manifests identify 16 tracked BlenderKit Royalty Free model paths, and attributions identify two additional tracked models (animated door and VR flashlight). The official [license](https://www.blendkit.com/docs/licenses/) and [game FAQ](https://www.blendkit.com/docs/licenses/licensing-faq/) make raw public delivery inappropriate without separate permission. Replace with redistributable equivalents and retain the dependency paths or update runtime references. Record permissions for remaining bundled art, recordings and music, keep upstream notices, choose a code license with Erfan and create a clean public baseline rather than making the development repo public as-is. This audit identified blockers; it did not certify every media license or review all historical content for public release.

From a Git archive with photos, build, third_party_assets, memory and output excluded, Godot 4.7.2 headless editor import passed, the headless gallery fixture with the balanced preset passed (it used the existing home album), and MUSEUM_MUSIC_REVIEW=1 without game arguments passed against an isolated empty home fixture. It confirmed 21 byte-identical photographs, both soundtrack transitions, personal and portable library behavior, and packed original copying. An initial media invocation with developer CLI flags triggered the documented title bypass; rerun with no arguments passed. All 16 simulated packager tests and agent_context.py --check passed. Logs under captures/source-release-audit/. Removed 950 MiB of isolated source, imports and fixtures; 91 MiB captures retained for final test logs and existing release/player evidence. No new export or packaged player check. Related: checkpoints/museum_bundled_media_2026_11_17 and checkpoints/museum_rounded_u_preview_2026_11_20.
