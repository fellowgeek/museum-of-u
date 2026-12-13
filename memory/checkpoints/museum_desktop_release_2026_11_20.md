---
type: Checkpoint
title: Three-platform Museum of U release
key: checkpoints/museum_desktop_release_2026_11_20
namespace: default
tags: []
status: stable
generated:
  by: mcp-memory/0.2.0
  at: '2026-11-20T19:16:49Z'
created_at: '2026-11-20T19:16:49Z'
updated_at: '2026-11-20T19:16:49Z'
---

Committed 9e874b2eb43800962302839cfcb2721131acdcdd. Updated README, development guide, agent catalog, export_presets.cfg, release packager, cleanup tool and packager tests for Linux x86-64. Built the keyed Linux template from Godot ed1daf0bf with AccessKit on Ubuntu 24.04. Its runtime requires glibc 2.39+. Removed the temporary Docker build container. Ran python3 scripts/tools/test_build_release.py (19 passed), agent_context.py --check and git diff --check. ./build.sh all --promote completed from clean source; import and three export logs had no unexpected diagnostics. Evidence in captures/releases/20261120T191542Z-o1wo_g1r and captures/linux-template. Cleanup preview and apply matched for 18 payloads, 6,452,850,065 bytes; remaining captures 36 MiB including retained rollback support and prior source-review evidence. Native playtests pending. macOS notarization disabled. Previous public review handoff is separate.
