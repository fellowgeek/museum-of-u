# Museum development topics

Use the context tool to open one topic at a time. Run GDScript checks through the source engine. Run Python checks with unittest discovery in `scripts/tools/`.

## docs

Visitor setup, current gallery behavior, packaged guides and focused context lookup.

[Visitor README](../README.md) · [Guide index](README.md) · [Gallery and photo library](museum_draft.md#start-a-visit-and-add-photos) · [Development](development.md) · [Architecture](architecture.md)

- [test_agent_context.py](../scripts/tools/test_agent_context.py) — Focused entry points and catalog drift.

## settings

Launch defaults, menu ownership, preferences and saved visits.

[Schema](../scripts/settings/settings_schema.gd) · [Loader](../scripts/settings/settings_loader.gd) · [Application](../scripts/ui/application.gd) · [Credit reader](../scripts/ui/credits_menu.gd) · [Settings guide](settings.md)

- [test_settings.gd](../scripts/tools/test_settings.gd) — Defaults, v1 projection, presets, layout identity and CLI.

- [test_menu_system.gd](../scripts/tools/test_menu_system.gd) — Save rotation, revision recovery, journal limits, controller focus, title, settings, embedded attribution and license text.

- [test_menu_lifecycle.gd](../scripts/tools/test_menu_lifecycle.gd) — Desktop start, safe spawn, bookmarks across rebasing, previous-version door journals, graphics reload, music playback teardown and measured output at 80%, 20% and mute through the paused Settings slider. VR_MENU_ONLY=1 exercises synthetic headset menus, controller rays, notice scrolling, loading, tracking loss and desktop recovery.

- [test_launch_menu.py](../scripts/tools/test_launch_menu.py) — Development launcher selection, strict CLI values, shell paths and execution stubs.

For graphical title, new visit, credits and license reader captures at 800 × 600 and 1600 × 900, run [capture_menu_system.gd](../scripts/tools/capture_menu_system.gd). Set `MUSEUM_MENU_CAPTURE_DIR` to choose a folder under captures.

## props

Gallery furniture, sculpture selection, asset import and licensing.

[Illustrated catalogs](assets/museum/catalog.md) · [Asset library](../scripts/museum/asset_library.gd) · [Shared door](../scripts/props/interior_door.gd)

- [test_museum_assets.gd](../scripts/tools/test_museum_assets.gd) — Load the selected models, materials and sky; assert mesh bounds and collision. MUSEUM_ASSET_IDS selects a subset.

## surfaces

Gallery layout, lighting, collision, wall joins and floating origin.

[Gallery builder](../scripts/museum/gallery_builder.gd) · [Wing manager](../scripts/museum/museum_manager.gd) · [Photo folders](../scripts/museum/photo_folders.gd) · [Geometry and GPU checks](testing.md#gallery-geometry-and-rendering)

- [test_museum_draft.gd](../scripts/tools/test_museum_draft.gd) — Photos, door streaming, floor and arch clearance, joins and synthetic VR. MUSEUM_ALL_ANNEXES=1 covers 36 layout combinations. MUSEUM_STREAM_REVIEW=1 measures six gallery crossings, checks walkable floors during loading, reverses an ordinary and a landmark build in progress, and checks a distant jump on a rebased origin. Metal mode draws an offscreen viewport and captures both sides of the shared doorway. Use --photos "$PWD/sample" for the 21-photo fixture. MUSEUM_COURT_REVIEW=1 checks the three reported ramp junctions, furnished courts, the album-backed landmark photograph, and the seeded sculpture’s support and identity after a wing reload. Seeds 0, 1, 5, 6 and 13 exercise the five works. GPU views include both sides of the plinth and the slope of the weathered ramp. Replay report 001 from seed -1787899297 for the six exact and translated report views, oblique corner checks, and paired woodland fog captures on High and Low. GPU checks verify the outdoor key with fog on and off and restore gallery lighting on return. MUSEUM_EXPOSURE_REVIEW=1 covers both basement levels, the sky lounge and Lantern Cinema, shelf and wall corners, screen headroom, four ramp routes, magnolia root contact, bookmarks, slides and room-local water reflections. GPU mode captures both sides of joins, measures screen, ceiling and floor brightness in each theater, compares matched lit and unlit beam views, and checks the slide click from a sofa on the impacts audio bus. Use MUSEUM_REPORT_REVIEW=41 with --replay-bug pointing to report 041 for the original plaster junction. Replaying report 044 in exposure review also captures the adjacent corners in 045 and 046. [Exposure Wing source review](exposure_wing.md#source-review). MUSEUM_OUTDOOR_REVIEW=1 checks the full woodland walk, court enclosure, water, outdoor saves, sourced seating, root contact and audio fades. Run seeds 1930 and 1931 for all six layouts. The source GPU run captures both sides of the outdoor arch in two wing orientations. Use seed 1515555273 for reported ground gaps 032 and 035. Seed 1277263287 reproduces reports 037–039 at the service wall and the two fence ends. Seed 465843256 checks the fir roots in reports 042 and 043 against terrain collision and captures the reported, shifted and oblique views. Outdoor checks cover separated fence and coping geometry, connected capsule sweeps and save restoration in the pathless woods, airborne pool clearance, the seeded sculpture, birds and canopy motion. Both orientations include waterline, spill, trail edge and fallen wood views. Ground checks include per-garden planting masks, rock clearance from trunks and deadwood contact at the center and both ends. The gallery checks both faces of the service exterior at its 3 m and 6 m heights. MUSEUM_MUSIC_REVIEW=1 checks home and portable libraries, first-run samples, bundled fallback and custom playlist transitions for both folder names. Run this mode without game arguments. MUSEUM_DRAFT_CAPTURE_DIR redirects output under captures. See the gallery guide for source GPU review modes.

## player

Keyboard, mouse and controller input, movement and window behavior.

[Player](../scripts/player/player.gd) · [Controls](controllers.md)

- [test_controller_input.gd](../scripts/tools/test_controller_input.gd) — Device priority, input isolation, movement, look and controls hints.

- [test_museum_seating.gd](../scripts/tools/test_museum_seating.gd) — Placed benches, chairs and sofas, desktop interaction, clear sit and stand transitions, stationary seated camera and yaw limits. The graphical run captures both transitions, the forward view and both yaw limits for each model.

- [test_controls_guide.gd](../scripts/tools/test_controls_guide.gd) — Startup hints, independent visibility and fade.

- [test_crouch_clearance.gd](../scripts/tools/test_crouch_clearance.gd) — Standing clearance under a 1.35 m obstruction.

- [test_fullscreen_toggle.gd](../scripts/tools/test_fullscreen_toggle.gd) — F11 toggles between fullscreen and the prior geometry of an ordinary window. Run in a graphical source session.

- [test_window_sizing.gd](../scripts/tools/test_window_sizing.gd) — Desktop fitting, resolution, fullscreen and XR exclusion.

## vr

OpenXR player, tracked menus and source-only headset verification.

[VR setup](vr.md) · [Rig](../scripts/vr/vr_game.gd) · [Headset menu](../scripts/vr/vr_menu.gd) · Synthetic coverage is in the settings and surfaces topics.

## diagnostics

Screenshots, bug reports and reproducible camera poses.

[Capture guide](bug_capture.md) · [Capture owner](../scripts/diagnostics/developer_capture.gd)

- [test_bug_capture.gd](../scripts/tools/test_bug_capture.gd) — Report schema, input gating, sequential files, exact saved pose and replay. Append -- --replay-bug with a compatible report to exercise replay.

## release

Linux, Mac and Windows packaging, settings migration, promotion and cleanup.

[Release builds](development.md#release-builds) · [Packager](../scripts/tools/build_release.py)

- [test_build_release.py](../scripts/tools/test_build_release.py) — Museum artist credits, encrypted export presets and key/template pairing, Windows and Linux archive contents, package naming and Linux executable permissions, bundled media placement, portable library preservation, retirement of duplicate guides and soundtrack files, previous installation migration, atomic rollback and capture cleanup. Uses simulated exports.
