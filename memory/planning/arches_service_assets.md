---
type: Checkpoint
title: Arched gallery, service pockets and illustrated BlenderKit expansion
key: planning/arches_service_assets
namespace: default
description: Proposal v2 and 18-page atlas complete; 16 more free CC0 asset candidates
  cataloged, with no runtime changes.
tags: []
status: stable
generated:
  by: mcp-memory/0.2.0
  at: '2026-11-12T14:54:19Z'
created_at: '2026-11-12T14:54:19Z'
updated_at: '2026-11-12T14:54:19Z'
---

Completed 2026-11-12 on codex/photo-museum-proposal; commit 2262a7cf2ee422f1fe2d5858d76e5bab8ef84aae. User requested discreet random storage/utility spaces, arched entryways/gallery architecture and more BlenderKit trees/vases/statues. This pass is planning/research only; main museum implementation still awaits scope review. Earlier runtime cleanup and 10-asset starter imports remain unchanged.

Updated docs/plans/photo_museum/proposal.md to v2; expanded draw_blueprints.py from 14 to 18 A3 landscape pages and regenerated matching docs/plans/photo_museum/photo-museum-blueprints.pdf and output/pdf/photo-museum-blueprints.pdf. Sheets 15-18: G7 Arcade Gallery, A3/A6/internal arch profiles, S1-S4 service kit, optional support cluster. G7 is 18x30x6m with two 1.2m-pier arcades at 6m stations, 4.8m bays and clear midpoint cross-aisle. G7 needs a fitted wing variant, not substitution into G2's smaller footprint. Public arches retain minimum full-width headroom; A6 needs a 6m host on BOTH sides. Arch profiles and join/collision inspection are future implementation gates.

S1 frame/general store, S2 cleaner closet, S3 utility/electrical, S4 exhibit preparation. Service branches are optional, clean/bright, hidden from main sightlines but readable on approach. Proposed 25% eligible-socket candidacy; spacing target 4-8 public rooms; cap two pockets per large wing, up to three rooms per pocket, <=8% public floor area including service passages. Stable architecture seed/wing/socket independent of photos/load order; reject overlaps, preserve public connectivity, persist doors. These are proposed settings, not measured gameplay.

Added blenderkit-expansion.md/.json plus 16 credited previews (6 trees, 4 vases, 6 sculptures). Exact public API records verified isFree=true and license=cc_zero; IDs/versions/dimensions/faces/download endpoints/preview hashes recorded. No new model downloaded/imported or Godot performance claims. Recommended review: Island Tree 02, white Pair of decorative vases, Horse Statue 01, Generic Sculpture; Magnolia requires substantial optimization. Preview/metadata/license mirror plus selected public API records saved under ignored third_party_assets/museum/research/2026-11-12-expansion/. Updated shopping/root/doc links. .gitattributes marks PDFs binary to avoid treating standard xref whitespace as source whitespace.

Validation: bundled Python generator and built-in geometry assertions pass (gallery/arcade bounds, service props/non-overlap, arch host fit, central aisle). All 18 pages rendered with pdftoppm and contact reviewed; sheets 15-18 reviewed separately at 110dpi. Pypdf verifies 18 A3 pages and v2 footers; docs/output bytes match. All 16 records matched saved API source; hashes/decode/mirror pass; 111 local links/images resolve. python3 scripts/tools/agent_context.py --check: 13 topics, 84 tests; python3 scripts/tools/test_agent_context.py: 5 pass. git diff --cached --check passes. Poppler emitted missing default Fontconfig config warning, exited 0; visual review found no missing glyphs. Evidence captures/museum-arches/{validation.txt,atlas-contact.jpg,pdf/,candidates-contact.jpg}.

Cleanup removed 5,955,922 logical bytes (6,000,640 allocated), retained ~112.4MiB logical / 115.3MiB allocated captures for current QA, earlier runtime/VR pending feedback and memory recovery; cleanup.json records scope. No runtime changes, no source game tests or new build needed. Four pre-existing sample/ deletions remain unstaged. Related: planning/museum_proposal, prior starter commit 80eab50. Next: Erfan reviews v2 architecture and pictured candidates; selected assets may be acquired/converted under existing free-commercial authorization, with appropriate source checks if runtime content changes.
