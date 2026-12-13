---
type: Checkpoint
title: Ignore authoring sources and verify shipped model credits
key: checkpoints/museum_ignored_asset_sources_2026_11_20
namespace: default
description: The authoring source folder is fully untracked. Current model credits
  reconcile with the manifests, while redistribution remains open.
tags:
- museum
- release
- credits
- licensing
status: stable
generated:
  by: mcp-memory/0.2.0
  at: '2026-11-20T15:16:38Z'
created_at: '2026-11-20T15:16:38Z'
updated_at: '2026-11-20T15:16:38Z'
---

On main, commit 384f529 fully ignores third_party_assets/, including the local .gdignore. Untracked only that scan guard and confirmed it still exists on disk. Updated the import guide to create a local guard before putting authoring inputs in a fresh checkout. No local authoring assets, runtime assets, or builds changed. git check-ignore confirmed guard and nested .blend paths; git ls-files returned no authoring paths. Catalog and all 16 simulated packaging tests passed. No task captures generated or removed; captures remains 91 MiB for existing evidence.

Cross-checked the bundled Museum contributors notice against 59 present runtime paths recorded in museum asset manifests. Every listed work and author string was present. Of 54 tracked GLBs, the only four outside those manifests are the credited John Martin animated door and Vadim Gubey flashlight (covered separately in docs/asset_attributions.md), plus two project-generated silver birch variants documented in woodland.md. XR hand CC0 and toolkit MIT notices are bundled. The earlier macOS export log and both presets record the contributor and XR notices. This checks recorded attribution, not independent campaign-wide rights validation. The remaining public-release blockers are the 18 identified Blendkit Royalty Free runtime models and asset extraction restrictions for builds, a root code license, verifying bundled media rights, and a curated public Git baseline without old album/private history. See checkpoints/museum_open_source_root_audit_2026_11_20 and checkpoints/museum_root_cleanup_main_2026_11_20.
