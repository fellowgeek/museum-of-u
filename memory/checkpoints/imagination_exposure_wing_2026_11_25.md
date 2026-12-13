---
type: Checkpoint
title: Exposure Wing and woodland water on imagination
key: checkpoints/imagination_exposure_wing_2026_11_25
namespace: default
description: Two underground levels, a sunlit lounge and improved woodland water are
  available in the promoted macOS build.
tags:
- museum
- architecture
- projection
- water
- release
- imagination
status: stable
generated:
  by: mcp-memory/0.2.0
  at: '2026-11-25T15:16:33Z'
created_at: '2026-11-25T15:16:33Z'
updated_at: '2026-11-25T15:16:33Z'
---

Erfan requested an expansion that preserves the existing galleries. Main's existing Godot settings and import changes were committed in 980f02b before branching. The Exposure Wing is committed on imagination at 7cbcb34f085b6550777a7d93862b28c8aebf6eee. Related checkpoints are checkpoints/imagination_baseline_2026_11_25 and checkpoints/museum_windows_release_2026_11_22.

The entrance stands behind the starting position in the Arrival Gallery. Aperture Court at −4.5 m has a brass armillary sculpture and the original Night Herbarium cyanotype. Its concealed Silver Archive has an enlarger, hanging negatives and a working 8 mm projector. Two ramps pass a magnolia under a triangular concrete lightwell to Camera Obscura at −7.5 m. Three projectors display distinct resident gallery photographs at native aspect. Photo colors reach the lamps and beams during half-second dissolves. At +6 m the Afterimage Sky Lounge has roof slots, brass reflectors and a distant ridge. The outdoor basin combines wind and inlet waves, a refracted slate bed and a court reflection. Forward+ High and Balanced enable screen-space reflections near the basin. Low and XR use a per-eye court panorama. New visits enable layout.exposure_wing. Older visits preserve their saved layout and identity.

The principal files are scripts/museum/exposure_plan.gd, exposure_geometry.gd, exposure_wing.gd, negative_court.gd and exposure_projection.gd. Gallery geometry, terrain, water, resident photo lighting, settings and focused review coverage changed with them. The visitor route, architectural and game references, Poly Haven CC0 credits, Blender adaptations and original ImageGen prompt are in docs/exposure_wing.md. The tracked six-view source image is docs/images/museum-draft/exposure-wing.jpg.

Godot 4.7.2 headless editor import passed. The exposure mode of scripts/tools/test_museum_draft.gd passed seeds 1930–1935 with four ramp round trips, actual capsule routes, restored poses, rooted magnolia, roof and wall faces, projector sequencing and water reflection assertions. Its general suite passed 13 plan and circulation checks, doors, 10k photo entries, wing 100000 and synthetic VR. Its outdoor mode passed seeds 1930 and 1931. test_settings.gd, test_menu_system.gd and agent_context.py --check passed. Desktop source GPU High/1930 and Low/1934 produced 59 views each, including 40 translated close-ups of 10 joins. Both sides, materials, sky slots, plant grounding, projection and the water were inspected. Source and export logs contained no engine warnings or errors. Evidence is in captures/imagination/source-checks.log and the gpu folder.

./build.sh macos --promote succeeded. The promotion receipt is captures/imagination/macos-promotion.log. Release logs are in captures/releases/20261125T151505Z-q60tlq_a. Capture cleanup reclaimed 890.9 MiB and left 51.5 MiB for source views, logs and prior evidence. Erfan owns packaged macOS playtesting. Start a new visit, turn around, descend past the cyanotype, watch a picture change in Camera Obscura, and return up the other ramp to the lounge. The existing Windows package is from the preceding release.
