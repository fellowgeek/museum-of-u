---
type: Checkpoint
title: Mac distribution notarized
key: checkpoints/macos_notarization_2026_11_20
namespace: default
tags: []
status: stable
generated:
  by: mcp-memory/0.2.0
  at: '2026-11-20T19:47:11Z'
created_at: '2026-11-20T19:47:11Z'
updated_at: '2026-11-20T19:47:11Z'
---

Apple accepted Museum of U macOS submission ed3a1df0-9d4c-4eca-94fc-432abc3032bd. The staged app from 811c10b (editor-modified checkout) was signed with the valid Developer ID Application identity, hardened runtime and timestamp. Signature passed strict verification, Apple returned no issues, and stapler validated the attached ticket. Promoted the app, refreshed BUILD_INFO.json and the stapled distribution archive build/Museum of U-macOS.zip. Keychain profile museum-notary is configured for future submissions. Commit 7ba10cf configures Developer ID signing in the Godot preset. Future Mac releases still need separate submission and stapling. Release packager tests passed (19). Cleanup finished, captures 36 MiB. Logs under captures/releases/20261120T193734Z-sbvvs3t1. Native playtesting remains pending; existing Linux and Windows releases remain available. Prior checkpoint checkpoints/museum_desktop_release_2026_11_20.
