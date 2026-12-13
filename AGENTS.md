# Agent workflow

This checkout is Museum of U. Preserve the original sibling project and its memory.
The museum proposal lives in `docs/plans/photo_museum/proposal.md`, and the visitor
quick start is the root README. Current source and the settings schema define
the implemented experience. Keep technical artifacts professional.

All sourced assets must be free to obtain and permitted for commercial game use.
Prefer CC0; check each asset's actual license and distribution conditions.
BlenderKit is installed in Blender 5.2. Search free assets and verify `isFree`
and `license`; do not assume its Royalty Free terms are equivalent to CC0.

Use detailed sourced bench models. For a custom bench, show Erfan a concept
image and obtain his approval before modeling it in Blender.

Godot 4.7 (locally 4.7.2), GDScript runtime, Blender 5.2 asset pipeline.
Keep technical artifacts professional. Current source/schema define behavior;
historical plans and memory are evidence, not authorization.

## Start with a bounded context

1. First project action: MCP `memory_get_last`. Every memory call uses
   `project_root="/Users/erfan/Game Development/photo-museum"` and namespace `default`.
   If the checkout moves, resolve and use its current absolute root before any
   memory call; stale roots can create a separate memory database.
2. Run `git status --short`, inspect relevant diffs and recent commits. Preserve
   unrelated edits/deletions; stage explicit task-owned paths or hunks.
3. Run `python3 scripts/tools/agent_context.py` to list topics, then select the
   closest topic (for example `props` or `settings`). This prints only its source
   entry points, documentation sections and test inventory. Do not read the entire
   catalog, development guide, architecture, memory tree or test directory.
4. Search MCP using a specific subsystem/feature term and `limit: 3`; retrieve
   relevant exact keys returned. Follow only references affecting this task.
   Do not expand into unrelated checkpoint history. Do not reread records already
   available in the session. If MCP fails, report it and use
   `memory/system/last_memory.md` plus relevant local records; mark updates pending
   until synchronization succeeds.
5. Read the selected guide section and owning source; use `rg -n` for symbols and
   bounded excerpts. Expand into callers/tests only for a concrete dependency,
   uncertainty or failure. Stop discovery once the behavior, owner, constraints
   and verification path are known. Briefly state that scope before editing.

## Choose verification by risk

- Follow [test selection and player handoffs](docs/testing.md). The topic catalog
  identifies existing coverage; run a relevant test without reading its whole
  implementation. Open it when extending it, diagnosing failure, or resolving
  unclear coverage/setup. Do not run every listed test for every task.
- Reuse/extend the closest harness. Add a test only for a named uncovered
  invariant or reproducible regression. Do not build automated gameplay sequences
  to judge subjective feel; prepare a short scenario for Erfan.
- Game script/asset changes require relevant headless Godot checks:
  `/Applications/Godot.app/Contents/MacOS/Godot --headless -s scripts/tools/<test>.gd`.
  Reimport changed GLB/texture/audio inputs with `--headless --editor --quit-after 100`.
  Documentation needs link/path, source-consistency and diff checks; Python/shell
  tooling needs its relevant tool checks. Inspect assertions and errors as well as
  exit status. A diagnostic that prints values is not an assertion test.
- Rendering changes require source GPU captures. Room/wall/opening/trim/ceiling
  changes **must** check coplanar or overlapping exposed faces, Z-fighting, texture
  joins, backsides and gaps, including vent/door reveals, jamb/lintel joins,
  recess edges and corner fillers. Remove covered faces or use proper thickness
  and nonoverlapping joins; preserve exposed closure and collision clearance.
  Extend focused geometry checks across affected ceiling heights and inspect
  close-up source GPU views from both accessible sides, oblique angles and small
  camera translations **before committing or building**. Headless success or a
  later player test cannot replace this gate. See the catalog's `surfaces` topic.
- Keep full logs/captures under ignored `captures/<task>/`. Report commands,
  assertion results, relevant errors and evidence paths; do not dump successful
  logs into context. Broaden/repeat tests only for changed code, failures or an
  identified dependent risk.

## End-of-session capture cleanup

- Before every final session handoff, inspect `captures/` disk usage and remove
  generated files no longer needed, including task scratch files, redundant
  captures and obsolete staged/rollback releases. This is standing authorization
  for scoped cleanup; do not ask again for routine removal of disposable output.
- After successful promotion, with no build or cleanup running, preview
  `python3 scripts/tools/clean_release_payloads.py`, then run it with `--apply`
  to prune obsolete release payloads (default `--keep 0`). Perform this after the
  final build so new staging copies do not accumulate. Never clean an active run;
  preserve recovery material for failed or incomplete promotions.
- Preserve `captures/.gdignore`, tracked `captures/visual/poses_1930.json` and
  `poses_1947.json`, player data, and evidence required for unresolved bugs,
  failed checks or pending player feedback. Retain useful final logs/captures
  referenced by the handoff or checkpoint; remove superseded intermediate output
  when no longer needed. Inspect unfamiliar files and symlinks before deciding;
  do not blanket-delete `captures/` or touch `build/` during capture cleanup.
- Report space reclaimed, remaining usage and why any substantial output remains.
  The owning [cleanup guide](docs/development.md#pruning-obsolete-release-payloads)
  defines release-tool scope and safety checks.

## Commit and preserve knowledge

- Every completed milestone, including documentation/research, needs validation,
  scoped diff review and a Conventional Commit. No changes means no empty commit.
  If blocked, report and checkpoint the unfinished state.
- After the commit, `memory_store` a `Checkpoint`, then `memory_update_last`.
  Record scope/status, changed files, actual tests/results, limitations, real
  commit hash (or pending/no-change state), related keys and next steps.
  Also checkpoint unfinished work before pausing or handing off.
- Keep latest memory a short handoff (target 150–250 words): active state,
  unresolved constraints, release/player-test status and pointers. Put detailed
  results in the topic checkpoint; do not copy whole docs or cumulative history.
  Search/retrieve before updating existing topic keys. Never store secrets.
- Current procedures live in their owning Git guide; memory holds decisions,
  constraints and continuity. Update the affected catalog entry when adding,
  renaming or changing a test's scope/setup; run
  `python3 scripts/tools/agent_context.py --check`.
- Review generated local memory files and commit task-owned tracked changes in
  a follow-up `docs(memory)` commit. Do not recursively checkpoint that commit.
  Verify `memory_get_last` before the final report.

## Runtime and release constraints

- Preserve the 3.0 m runtime grid/base walls and 1.50 × 0.75 m ceiling bays.
  Source-pack modules are 1.2 m with 3.6 m walls; a grid migration is separate work.
  Blender assets rest at Z=0, centered on XY; static glTF hulls use `-colonly`.
- Preserve immutable launch settings, room-local ambient behavior and player data.
  Keep `build/` for the current playable release, runtime files, settings, useful
  presets and user docs; retain `.gdignore`, saves, screenshots and bug reports.
  Staging, logs, test fixtures and rollback belong under `captures/`. Inspect
  unfamiliar files before cleanup. See [release builds](docs/development.md#release-builds).
- At task completion, run `./build.sh macos --promote` after source checks only
  when game code or runtime content changed (scripts, scenes, shaders, assets or
  runtime configuration), or Erfan explicitly requests a build. Documentation,
  rules, Markdown, memory, tests and development-tooling changes alone do not
  require a new build or release playtest; run only their relevant checks.
  Windows exports require an explicit request from Erfan; do not include them in
  routine development builds. This remains standing macOS build authorization when applicable. Promote only after
  successful export; preserve active settings and player data. A failed required
  check/build means the release remains unfinished.
- Erfan owns Windows verification and post-build macOS playtesting. Do not use
  `--verify`, launch/smoke-test exported packages, compare their hashes or otherwise
  re-verify them. Ask Erfan to play the prepared scenarios and report feedback;
  distinguish source checks passed, packages built and player verification pending.
