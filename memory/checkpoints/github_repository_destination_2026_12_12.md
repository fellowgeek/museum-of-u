---
type: Checkpoint
title: GitHub push destination clarified
key: checkpoints/github_repository_destination_2026_12_12
namespace: default
description: Confirmed that the older museum-of-u GitHub repository differs from this
  checkout's configured push destination.
tags:
- git
- github
- repository
status: stable
generated:
  by: mcp-memory/0.2.0
  at: '2026-12-13T03:21:18Z'
created_at: '2026-12-13T03:21:18Z'
updated_at: '2026-12-13T03:21:18Z'
---

Erfan was viewing `https://github.com/fellowgeek/museum-of-u`, whose live default `main` points to 92fb5ccc5d5cee6dd6ec86915b282c3535fcf5b1. The active checkout pushes to `https://github.com/fellowgeek/photo-museum.git`, whose live default `main` points to d5879413cdf01a428997bf110bef4e92bc1dbfd7. GitHub metadata returned distinct repository IDs. Both display the Museum of U project name in context, but the updated README and recent commits from the push are at `https://github.com/fellowgeek/photo-museum`. This resolves the display discrepancy reported in checkpoints/github_main_push_2026_12_12, recorded in local memory commit e5755fb. Erfan asked for confirmation of the destination. No push, remote settings, source or runtime files changed. Checked `git remote -v`, live `git ls-remote --symref` for both repos, GitHub repository metadata, and `git diff --check`. Captures remained at 165 MiB with no generated files from this check.
