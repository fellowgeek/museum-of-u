---
type: Checkpoint
title: Public source branch and optional local asset proposal
key: checkpoints/museum_public_source_split_proposal_2026_11_20
namespace: default
description: Evaluated Erfan’s proposed public source split. Source and downloadable
  exports need separate redistribution clearance.
tags:
- museum
- release
- open-source
- licensing
status: draft
generated:
  by: mcp-memory/0.2.0
  at: '2026-11-20T15:19:40Z'
created_at: '2026-11-20T15:19:40Z'
updated_at: '2026-11-20T15:19:40Z'
---

Erfan asked if a private open-source preparation branch, optional local user import instructions and a history-free public source snapshot plus binaries would work. This was an evaluation request. No branch, runtime, asset or release was changed. Baseline main 04ef7ae was clean. Git accepted open-source as branch name. The proposal can work for public source: omit restricted assets and derived textures, use redistributable fallback meshes that preserve the door and VR flashlight behavior and optional model placement, document official asset IDs/sources and local Godot conversion or override procedures, and verify import/run/export with cleared inputs only. Current door and VR flashlight hard-preload their specific GLBs and cannot simply lose those files. Export an audited tree without .git (git archive), then create a fresh independent public history. Keep engine and asset notices and choose a code license.

Compiled binary distribution is a separate rights question. Both current presets export all resources with PCK encryption disabled, so standalone bundles built from the existing project still carry model data and compilation alone does not meet the provider’s easy-extraction condition. Recommended first public artifacts are built from the same cleared tree. A separate full-art build requires verifying all relevant terms or permissions first. Checked the official [Blendkit licenses](https://www.blendkit.com/docs/licenses/) and [game FAQ](https://www.blendkit.com/docs/licenses/licensing-faq/). Earlier open-source audit lists model, media, repository license and history blockers. No new capture generated or reclaimed; captures remains 91 MiB. Related: checkpoints/museum_ignored_asset_sources_2026_11_20.
