---
type: Checkpoint
title: Bundled soundtrack and home photo libraries
key: checkpoints/museum_bundled_media_2026_11_17
namespace: default
description: First-run photo setup, packed original JPEGs and imported music are implemented,
  checked and included in the promoted macOS application.
tags:
- museum
- photos
- music
- release
- menu
status: stable
generated:
  by: mcp-memory/0.2.0
  at: '2026-11-18T00:47:14Z'
created_at: '2026-11-18T00:47:14Z'
updated_at: '2026-11-18T00:47:14Z'
---

Product commit 533e27a9742d0298e5f68e9d54b7504bab8fd1b4 on codex/bundled-museum-media was fast-forwarded into local main. The two distinct user-supplied music files were copied from the loose development build into assets/audio/music/, imported as AudioStreamMP3 and preloaded by scripts/museum/museum_world.gd. Their order, looping playlist, 0.95× playback, independent saved music gain/mute and continued playback while paused are preserved. Adjacent MP3 files are no longer needed. Erfan says these tracks are his AI generations and requested no credit change.

The 21 JPEGs Erfan provided in the root sample/ are tracked with Keep File import settings to retain the exact original bytes, names and metadata inside the Godot pack. scripts/museum/photo_folders.gd resolves an explicit --photos override first, an existing ~/Museum of U next, and an existing photos or Photos folder beside the application next. A clean install creates the home library. Windows uses the user profile and macOS resolves beside the outer app bundle. The working library is shared by the folder menu, desktop visit and VR paths. On startup and again when opening a visit, a library with no supported pictures gets a Sample album. A hidden staging directory, checked FileAccess copies, rename and a setup mutex keep concurrent title/visit calls and retries consistent. Existing files and nested private albums are preserved; a conflicting Sample folder gets a distinct album name. An unwritable empty library can still display the bundled originals. The packager no longer distributes loose photos or music or overlays portable albums. The eight superseded tracked pictures remain on disk in the developer’s portable folder. README, architecture, gallery, release and test guides describe the new behavior.

Validation on Godot 4.7.2 included source reimport, focused headless and Metal photo/audio tests, the full gallery regression with 21 pictures and 10k bounded residency, desktop menu lifecycle and synthetic VR, 16 release-tool tests, 363 packaged-document links, agent catalog and scoped diff checks. Source checks copied and compared all 21 originals, verified original bytes from a mounted PCK fixture, exercised concurrent first-run setup, both override forms, home/portable precedence, retry and album name conflicts. Both real 240.039-second MP3 streams were advanced through their endings while paused. The serialized image copy originally failed only in a virtual pack; streaming via FileAccess fixed it. Desktop teardown now asserts the mixer released the actual playback objects. Final source, import and export logs were clean.

./build.sh macos --promote built build/Museum of U.app from the clean feature commit. The exporter log records 21 original JPEG paths, two imported MP3 streams and no files from portable photos. The fresh stage contained no adjacent photos or loose MP3s. The existing development release’s portable library contains 112 images and was outside the promotion targets. Release evidence is in captures/releases/20261118T004500Z-vnpbj6po/ and source evidence in captures/bundled-media/ including gpu/sample-gallery.png. Post-promotion cleanup reclaimed about 1.57 GiB; 44.5 MiB remains for source/gallery review and logs. Erfan owns the packaged macOS/physical headset playtest; no Windows export requested. Related records: checkpoints/museum_credits_menu_2026_11_17 and checkpoints/museum_collection_galleries_facilities_2026_11_17.
