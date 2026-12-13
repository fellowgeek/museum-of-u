---
type: Checkpoint
title: Blueprint documentation copy and obsolete Markdown cleanup
key: maintenance/docs_cleanup
namespace: default
tags:
- museum
- documentation
- cleanup
status: stable
generated:
  by: mcp-memory/0.2.0
  at: '2026-11-12T13:10:42Z'
created_at: '2026-11-12T13:10:42Z'
updated_at: '2026-11-12T13:10:42Z'
---

Erfan requested a copy of the blueprint PDF in docs and removal of remaining irrelevant Markdown. Completed and committed d1ab605579d5e973af8412638c175d329bc4e6d0 (docs(museum): keep blueprints with proposal and prune obsolete Markdown). Added docs/plans/photo_museum/photo-museum-blueprints.pdf, kept output/pdf original, updated README/proposal/shopping links, and changed draw_blueprints.py to synchronize both copies on regeneration. Docs packaging now includes a locally linked atlas. Removed 17 obsolete Markdown files: PRODUCT.md, VR_UPDATES.md, docs/plans/menu_system.md and reports blind_halls_plants, ceiling_chambers, constrained_circulation, denser_dressing, lecture_hall, local_room_variety, new_generator, open_carpet_area, room_completion, room_variant_update, settings_verification, upgrade_architecture, verticality, wall-paint-odds. Retained current implementation guides, asset licenses, menu design (reframed as transitional Photo Museum UI), geometry regression and rendering/streaming investigations needed by retained source. Updated references to current owning guides/catalog rather than leaving broken history links.
Validation: regenerated atlas with bundled Python/reportlab; both copies byte-identical to the previously reviewed PDF, 14 pages via pypdf. Checked 1014 local links/anchors across 43 non-memory Markdown documents. agent_context --check: 13 topics,84 tests. Python unittest context 5 and release-safety10 passed. Temporary source-document packaging fixture confirmed bundled PDF and local proposal link; retired menu plan excluded. No export/package launch or runtime change; no build/playtest required for this docs/tooling milestone. git diff --check passed. Evidence captures/museum-docs-cleanup/*.log and removed-markdown.json. Deleted 35090-byte temporary comparison PDF; captures du 104MiB, retaining small validation logs and existing source/recovery/pending-player evidence. Original sibling repository and player data untouched.
Architecture/photo-library proposal remains awaiting review. Prior macOS foundation release and physical-headset/package playtest status unchanged; see releases/museum_foundation. Next action is Erfan's review of the proposal and asset choices.
