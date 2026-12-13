---
type: Checkpoint
title: Museum collection galleries, building services and two-track soundtrack
key: checkpoints/museum_collection_galleries_facilities_2026_11_17
namespace: default
description: Report 025/026 repairs, three additional rotating gallery plans, a walkable
  service loop, and the external music playlist are ready for macOS player review.
tags:
- museum
- gallery
- facilities
- photos
- music
- vr
- release
status: stable
generated:
  by: mcp-memory/0.2.0
  at: '2026-11-17T19:47:52Z'
created_at: '2026-11-17T19:47:52Z'
updated_at: '2026-11-17T19:47:52Z'
---

Erfan approved the daylight rooms and requested additional layouts, working building facilities, leaning photographs, fixes for reports 025/026, and playback of music1.mp3 and music2.mp3. The approved branch remains at 15b7aeb. Implementation and guide images are committed on codex/museum-collection-annexes at e88ff5a92e06386ca66572501c8bd9479a8fd071.

GalleryPlan/GalleryBuilder/MuseumManager retain the six original footprints and both orientations and add Northlight Studio, Print Cabinet, Park Loggia and a windowed passage to Back Hall. Three room families give 36 combinations before repetition. New wings hang 36 distinct public positions, and two more copies of existing works lean against Storage with floor contact, baseboard clearance and collision. At most three wings, 114 frames and 108 unique photo textures. Missing/false layout.museum_annexes retains the previous 28-position sequence and original generator identity for old bookmarks/reports. MuseumFacilities installs shared batched pump, tank and pipework geometry and collision. A tiled Plant Room and L-shaped Pipe Passage connect Preparation with Storage. Public and service doors retain the animated interaction and VR route. A T-join fix prevents old plaster end caps from interrupting tile. The lowered oak dado clears every possible framed aspect. Report 025 was a hanging spotlight at a stepped wall, and 026 was a ladder leg through shelving. Both have new clearance assertions and saved-pose source comparisons.

MuseumWorld loads external music1.mp3 followed by music2.mp3, wraps to the first, loops one playable numbered track alone, and supports older music.mp3 folders. Music retains 0.95x playback, its saved independent desktop/VR volume (10% default) and playback while paused. External files remain outside Git and exports. Player/release guides, catalog, settings example and source fixtures were updated. Architecture, service meshes and tile shader are project-authored. Source screenshots and the visible-services reference are in docs/museum_annexes.md.

Validation in Godot 4.7.2 passed. 37 expanded cases cover all 36 combinations plus repeat; 13 original cases, 10k-entry residency, remote wing 100000, interactive doors, surface/clearance audits, settings, controller/menu/save and synthetic VR lifecycle passed. Source replay of actual 025 restored its exact original pose and digest. Final GPU views include 265 on Balanced and 265 on Max Frames, 120 original-room views and four report/translated camera images. The final source PNG/JPEG reviews prompted picture, material and window improvements. Real files played across both 240.039-second end points while paused; individual numbered and legacy fixtures wrapped. Release packaging tests passed 14/14, catalog 13 topics/85 tests. Full verification commands, compact images and selected originals are in captures/museum-annex/evidence. No source errors; source menu/settings logged the expected absent optional root settings warning.

./build.sh macos --promote succeeded, with logs and manifest in captures/releases/20261117T193907Z-b693lnvm. Staging/rollback/capture cleanup reclaimed about 3.74 GiB, retaining 20.3 MiB under captures for current and previous review. Product app, active settings, 93 prior photo-folder files, both soundtrack files and bug reports were preserved. No exported app or physical headset was launched. Erfan owns desktop/headset playtesting and feedback. Use New visit, take the small winter-garden arch on three successive wings, then Preparation → Plant Room → Pipe Passage → Storage. Related checkpoints: checkpoints/museum_daylight_gallery_2026_11_17, checkpoints/museum_viewing_backstage_2026_11_14.
