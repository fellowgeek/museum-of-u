# Photo Museum: architecture and refactoring proposal

**Original design proposal, November 2026.** This document preserves the room studies, capacity targets and photo-handling ideas considered under the working title *Photo Museum*. For the implemented layout, library selection and streaming limits, see the [playable galleries](../../museum_draft.md) and [collection rooms](../../museum_annexes.md). A fresh installation now creates a home photo library and supplies 21 sample photographs. [Current visitor quick start](../../../README.md#take-your-first-walk)

The dimensioned atlas illustrates the proposed rooms in meters. Capacities and performance figures below are original design targets. [Blueprint atlas](photo-museum-blueprints.pdf) · [Blueprint drawing source](draw_blueprints.py)

## 1. What the experience should be

Place a `Photos` folder beside the application, launch, and walk into a museum arranged around that collection. A few images receive intimate, deliberate presentation; thousands receive numbered exhibitions distributed through linked wings. Every accepted image has an address and appears in the first exhibition cycle. Further wings can repeat the collection in new arrangements, without ever suggesting that repeated pictures are new photographs.

The defining scene is a large, calm gallery: a tall white ceiling broken by a roof lantern, blue sky with soft clouds overhead, pale marble below, beautiful framed photos at comfortable viewing height, and a sculpture or indoor tree beyond the next opening. The architecture is generous but easy to read. The visitor should spend time looking at pictures, not finding a way out.

### Proposed visitor flow

1. Open the app. It finds the sibling folder and restores the last museum visit when compatible.
2. Enter a furnished arrival room while the collection index is prepared. Display a clear count and progress without blocking head tracking in VR.
3. Follow the first exhibition. Folder groups become collection names; numbering helps locate particular photographs.
4. Wander through large galleries and local loops. Pause at benches, sculpture, plants, and sky-lit courts.
5. Open a simple collection directory to jump to a photo or exhibition, or return to the entrance. Use an explicit fade/loading transition for travel.
6. On the next launch, detect changed files and offer to apply collection updates. A manual Refresh command can do this during a visit.

No threats, combat, chasing, health, injuries, objectives, currency, puzzles, surprise relocation, flickering fixtures, scary photos, or hidden audio events. Benches, statues, plants, and frames are static display objects by default. Existing optional interaction infrastructure can remain behind a museum-neutral interface; physics toys are not part of the first release.

### Small collections and the meaning of infinite

The building can extend indefinitely; the supplied collection is finite. Those facts need separate policies.

| Valid photos | Initial presentation | Continuation |
|---|---|---|
| 0 | Arrival room, seating, sky view, folder instructions | No empty maze; stay in arrival space |
| 1-12 | One Cabinet Gallery; use fewer, larger-spaced hanging positions | A calm return loop; additional exhibition cycle available |
| 13-60 | Cabinet + Long Gallery or a lightly populated Court | Finish the collection before repeating |
| 61-250 | One composed wing using 3-6 galleries | Overflow gets additional gallery rooms, not denser walls |
| 251-2,000 | Several numbered wings with local loops | Directory travel and stable return positions |
| 2,001-10,000+ | Same architecture with more catalog entries and wings | Resident room and image budgets stay bounded |

Recommend **Endless Walk enabled** for the intended infinite experience: after all unique collection assignments have been allocated, the continuation is labeled "Collection repeats from here" and begins the next exhibition cycle. A **Collection Walk** option closes the last wing into a lounge/return loop. Do not duplicate a photo within the first cycle merely to fill unused wall slots. With very few images, a repeated cycle stays compact. The thresholds are planning bands; actual packing depends on aspect ratios, selected scale, and room choice.

## 2. Museum foundation

The museum has its own wing streamer, photo library and gallery builder. The shared player supplies desktop, controller and OpenXR navigation. See the [architecture](../../architecture.md) for current source owners.

## 3. Architectural language and dimensional rules

### Palette

- Walls: warm-neutral white plaster or fine mineral paint; nearly flat at viewing distance, subtle texture close up. Avoid heavy dirt, cracks and repeating blotches.
- Main floor: honed pale white marble with gentle gray veining and visible but understated joints. Use matte or satin reflection so the photos dominate.
- Secondary floor: pale limestone or light concrete in connectors/courts, limited to roughly one material transition per room.
- Trim: white reveals and narrow shadow gaps. Brushed metal appears in small amounts at frames and occasional signage.
- Sky: rich but natural blue, soft white clouds, coherent sun direction, no storm/lightning or day/night cycle in the first version.
- Greenery: a few intentional indoor trees in courts, smaller plants near seating, seasonal flowers only as optional restrained accents.

### Grid, wall and opening contract

Keep the **3.0 m runtime planning grid and 3.0 m base wall course**, and the **1.50 x 0.75 m ceiling bay system**. Higher rooms add upper wall courses and roof structures; this is not a change to the base grid or existing source-pack units. Imported 1.2 m source modules require deliberate fitting or replacement; never globally scale the world around them.

Atlas room dimensions are between **wall centerlines**, not clear floor dimensions. Proposed walls are 0.20 m thick. A nominal 12 x 18 m room therefore has approximately 11.8 x 17.8 m clear internal dimensions before trim. Divider walls are 0.20 m thick with closed ends. Shared boundaries have one owner. A floor-to-floor transition has no step or threshold lip.

| Element | Proposed standard |
|---|---|
| P3 portal | 3 m planning span, 2.8 m finished clear width, 3 m clear height |
| P6 portal | 6 m planning span, 5.8 m finished clear width, 4.5 m clear height |
| Normal connector | 6 m nominal width; about 5.8 m clear |
| Optional short narrow connector | 3 m nominal / 2.8 m clear; no side props |
| Main route through a gallery | At least 3 m clear; 5.8-6 m preferred in large halls |
| Secondary route around display objects | At least 1.8 m clear as a design target, verified with actual collision |
| Display viewing apron | Usually 2.0-3.0 m deep; 4-6 m for panoramas |
| Typical image center | 1.50 m above floor, adjusted for tall images and seated viewing |
| Ceiling heights | 4.5 m intimate rooms/connectors; 6 m standard large galleries; 9 m Grand Hall and Sky Court |
| Display rail below roof zone | Artwork primarily below 3 m; upper walls provide calm daylight surfaces |

Arched profiles preserve the full-width minimum headroom in the table; the curved crown is additional height. They are defined below.

These are virtual-space design targets, not a claim of building-code compliance. Keep all first-version circulation on one level. Taller ceilings, roof lanterns, wide openings and changing room proportions provide variety without stairs, crawl spaces or ramps.

### Arches as a recurring architectural feature

Use **arched entryways as the normal public gallery transition**. A repeated profile gives the building continuity; a larger arch marks a major hall. Keep white, restrained surrounds rather than ornate historical detailing. Flat portals remain deliberate variants for quiet contemporary rooms, wide panorama walls and service access. Do not add an arch where it sacrifices a key photograph or narrows the walking route.

| Profile | Nominal socket | Finished opening | Spring line / crown | Required host ceiling | Use |
|---|---|---|---|---|---|
| A3 | P3, 3 m bay | 2.8 m wide; at least 3 m headroom across the full width | 3.0 / 3.9 m | 4.5 m or higher | Arrival, galleries, normal connectors |
| A6 | P6, 6 m bay | 5.8 m wide; at least 4.5 m headroom across the full width | 4.5 / 5.6 m | 6 m or higher on BOTH sides | Grand Hall and major transitions |
| G7 arcade bay | 6 m pier spacing | 4.8 m clear between 1.2 m piers | 3.0 / 5.4 m | 6 m | Semicircular internal arcade |
| D1.2 | Dedicated service socket within a 3 m bay | 1.2 m clear width x 2.4 m height | Flat lintel | 3 m | Storage/utility doors |

A3 and A6 use circular segmental arches; the G7 bay is semicircular. The socket records the **whole profile**, not just width and maximum height. Keep a nominal 0.20 m reveal/ring; the host must contain its outer crown without clipping the ceiling. A 4.5 m connector cannot sit directly behind A6: use the 6 m-high A6-to-A3 adapter, then lower the roof beyond A3. Floor level stays unchanged.

Author curved openings as closed meshes with actual intrados, jambs, spandrels and matching collision. Do not use a transparent arch decal over a rectangular collider. One owner creates the shared reveal; adjacent shells must not duplicate caps or leave a hollow backside. Use stable trim UVs, smooth curved normals and enough segments for close headset viewing, with LOD only after silhouette review. This is a geometry acceptance requirement, not a promise that the current generator already supports the profiles.

## 4. Room library and blueprints

The 18-page atlas contains individual plans, a connected wing, small/medium/large collection layouts, a skylight section, frame/connector details, an Arcade Gallery, arch elevations and two service-space sheets. Sheets 15-18 cover this revision. Filled green bars mark eligible hanging runs, not a guaranteed frame count. Blue dashed rectangles mark overhead skylights. Warm filled rectangles mark seating; circular markers represent sculpture or planting. Every open socket is either connected to another module or closed with a complete wall in realization.

| ID | Room | Grid footprint | Ceiling | Working photo capacity | Purpose |
|---|---|---|---|---|---|
| A0 | Arrival Hall | 12 x 12 m | 6 m | 0-8 | Welcome, collection directory, orientation |
| G1 | Cabinet Gallery | 12 x 18 m | 4.5 m | 12-20 | Small collections, portraits, quiet sequence |
| G2 | Long Gallery | 12 x 30 m | 6 m | 24-40 | Strong photo sequence and long hanging runs |
| G3 | Grand Skylight Hall | 24 x 36 m | 9 m | 56-80 | Main spacious room; double-sided display fins |
| G4 | Sky Court | 18 x 18 m | 9 m | 16-28 | Blue-sky landmark, sculpture/tree, loop junction |
| G5 | Sculpture Gallery | 18 x 24 m | 6 m | 20-32 | Photography around a restrained object collection |
| G6 | Panorama Gallery | 12 x 24 m | 6 m | 8-16 | Large landscapes and very wide pictures |
| G7 | Arcade Gallery | 18 x 30 m | 6 m | 36-52 | Longitudinal arches with flat perimeter photo walls |
| J0 | Junction / Rest Hall | 9 x 9 m | 4.5 m | 0-4 | Optional wayfinding and seating |

Capacities assume mostly medium pictures, reserved portal/corner clearances, and a single comfortable hanging row. They are estimates, not counts generated from the drawings. Large frames lower the capacity; extreme panoramas may need their own wall. An actual packing pass provides the final count. The original wing diagram still contains G1-G6; G7 is an alternate requiring its own fitted wing layout, not an automatic swap into G2's smaller footprint. A wing containing one of G1-G6 has a nominal range of **136-216 photos** before arrival art; use roughly **150 per wing** only for early planning. Ten thousand photos could mean roughly 67 such wings, with substantial variation by collection shape. Do not create all those wings as scene nodes.

### A0 - Arrival Hall

A 12 m square with a 6 m ceiling, a central 6 x 6 m skylight, one entrance and one onward opening. Place the directory on a side wall with clear approach space, two short benches off the centerline, and at most one pedestal or plant. Avoid displaying arbitrary duplicate photos here: arrival art must consume real first-cycle assignments. The empty-folder state still feels finished.

### G1 - Cabinet Gallery

A simple 12 x 18 m rectangle with end portals and optional side connection. Main hanging runs sit along the long walls; a pair of benches stays near the center without blocking the longitudinal route. A closed ceiling with a small roof-light option creates softer contrast after the taller court. Twelve photographs can look deliberate here; do not instantiate twenty empty frames for a twelve-image collection. One-image collections use a single hero wall and seating.

### G2 - Long Gallery

A 12 x 30 m room with centered end openings and optional midpoint side portals for loops. Two long walls support sequences; benches face the walls from the center band. A 3 x 18 m clerestory/roof-light strip admits sky overhead, with opaque ceiling bands for stable wall lighting. Break long runs into hanging groups, never architectural clutter. Reserve a clear cross-aisle at any side portal. The baseline uses arched entryways only. An optional G2-A treatment adds restrained pilasters and shallow transverse upper arches between hanging groups; reserve the supports first and reduce the working capacity to roughly 20-34 photos, then measure actual packing. Do not place piers across the midpoint route.

### G3 - Grand Skylight Hall

A 24 x 36 m volume with a 9 m ceiling. Two 6 x 9 m roof lantern openings provide sky views. Four detached, 9 m-long, 3 m-high display fins create additional hanging area without turning the hall into a maze. Locate fins at x=6 and x=18 m, spanning z=6-15 and z=21-30 m. This leaves approximately 11.8 m between the two fin lines and 5.8 m between fin ends at the central cross-aisle, before furniture.

North/south P6 portals maintain the broad central route; optional east/west P3 portals join at the central cross-aisle. End zones and the center must remain legible from the entry. A small sculpture or tree can occupy a deliberately offset bay; never place it on the entry-to-exit axis. Omit fins for tiny exhibitions; use a finite set of validated fin arrangements for variation.

### G4 - Sky Court

An 18 x 18 m, 9 m-tall room around a 9 x 9 m skylight. This is the recurring landmark: a framed piece of blue sky with clouds above a sculpture, or a 3-4 m indoor tree in a large planter. Keep the focal object offset from the main route and leave perimeter walls available for photos. Four optional portals permit a local loop; closed variants have complete wall sections. Low seating sits at the edge of the central area, not in front of pictures.

Use one tree OR one major sculpture per court in the first art pass. A restrained botanical court and a sculpture court can share the same structural plan. This creates useful variety without adding another room family.

### G5 - Sculpture Gallery

An 18 x 24 m room with a 6 m ceiling, wide perimeter photo viewing zones, two or three pedestal islands, and an unobstructed axial/cross route. Statues are actual still exhibits, with no mannequin animation or encounter code. Two 3 x 6 m skylights illuminate object bays; photo walls retain broad neutral fill. Keep vases and small sculptures on safe fixed plinths rather than scattering them on floors. An optional G5-A variant places arches above selected perimeter display bays or between object bays; photo planes stay flat. Reserve each pier/return before photo packing and use an initial reduced capacity envelope of 16-26 photos. Avoid a busy arch around every picture.

### G6 - Panorama Gallery

A 12 x 24 m room for landscape sequences and long panoramas. The two long walls remain uninterrupted except for optional loop portals. No central display fins: the open floor supplies viewing distance. Broad benches face opposite walls. A 3 x 12 m roof light sits along the center, away from the main picture surfaces. Extreme aspect ratios retain their shape and get a longer dedicated run; a panorama is not wrapped around a corner or split unless the user explicitly chooses it.

### G7 - Arcade Gallery

An 18 x 30 m gallery with a 6 m ceiling and two longitudinal arcade lines at x=6 and x=12 m. Their 1.2 m square piers sit at z=0/6/12/18/24/30 m; end pilasters merge into the room boundary. Each internal arch spans 4.8 m, springs at 3 m and reaches 5.4 m. The central aisle remains 4.8 m clear; outer aisles contain wall viewing aprons and occasional narrow benches. The side-to-side cross-axis at z=15 lies between the z=12 and z=18 piers, not through a column.

A 3 x 24 m skylight runs over the central aisle. Keep the long outer walls as primary photo surfaces; no frames on the arch soffits, skinny piers or curved stone. Bench locations sit in the outer aisles after preserving 2 m picture aprons and 1.8 m secondary paths. Use the architecture to frame long views of pictures, with one distant sculpture optional in a separately reserved end bay. Estimated capacity is 36-52 medium photographs, subject to actual frame packing. G7 is an occasional feature gallery, not the only room repeated throughout the museum.

### J0 and connector kit

Use 6 x 6 m transition modules, 6 x 12 m straight connectors, a 9 x 9 m elbow or junction, and a 6 x 6 m P6-to-P3 transition. All are level. Most have no photographs; occasional art is allowed only when it does not reduce portal clearance or viewing comfort. A short turn can hide streaming and limit long sightlines. Avoid an uninterrupted sequence of more than two connector modules without a room or visible landmark; treat longer illustrated links as candidates for an intermediate rest bay.

### S1-S4 - Discreet support spaces

The museum should feel like a functioning building with quiet infrastructure behind its public rooms. Add occasional storage closets, cleaner cupboards, utility rooms and exhibit-preparation areas. They are **optional side discoveries**, tucked behind a short return, an offset vestibule or a secondary connector. A visitor sees a modest labelled door when approaching; there are no secret wall triggers, keys, puzzles, monsters or frightening reveals. Do not turn the service circulation into another Backrooms maze.

| ID | Nominal footprint / ceiling | Contents and finish | Clearance / purpose |
|---|---|---|---|
| S1 - General/frame store | 3 x 6 m / 3 m | Shelves, spare blank frames, packing cases, folded display hardware | 0.45 m shelves on opposing walls leave about 1.9 m clear; never place required collection photos here |
| S2 - Cleaner closet | 3 x 3 m / 3 m | Utility sink, enclosed supplies cupboard, restrained cleaning cart/broom | Keep a 1.5 m turning area and door sweep free; avoid loose clutter |
| S3 - Building utility | 6 x 6 m / 3 m | Electrical cabinets, air-handling box, ducts, pipe runs and simple data cabinet | Decorative infrastructure, steady light, protected access aisle; no electrical hazards or gameplay machinery |
| S4 - Exhibit preparation | 6 x 9 m / 3 m | Fixed worktable, frame/material racks, crates and closed tool storage | At least 1.8 m around the working route; occasional larger support room |

Use clean white paint, pale concrete or durable light tile, plain metal cabinets and steady neutral lighting. Public gallery doors are arched; these functional service doors can remain rectangular. A D1.2 doorway has 1.2 m clear width, 2.4 m clear height and a flush threshold. Reserve a 1.5 m approach/turning area where possible and a full inward door sweep toward a blank wall. The existing desktop/VR door interaction can later be adapted; no forced interaction is required to continue the public route. Door state must survive a normal revisit.

Lower service ceilings are closed volumes, including their tops where visible from taller neighbors. Route ducts/pipes through authored penetrations with sleeves and closed backs; keep them outside head/controller and door-swing envelopes. Any mechanical hum is optional, quiet and room-local; silence is a valid baseline. No flicker, leaking-water scares, unsettling writing or darkness. Stored frames use neutral backing or covers rather than treating personal photographs as discarded props.

Service shelves, cabinets, carts, ducts and sinks are an asset/modeling wishlist. They have not been acquired or implemented by this proposal revision; the new shopping pass focuses on trees, vases and sculptures.

## 5. How the rooms stitch together

### Start with authored templates, generate their composition

Each room descriptor supplies a footprint, wall/roof heights, public/service role, portal sockets, local display runs, viewing aprons, prop reservations and lighting zones. Each socket records position, outward normal, P3/P6/D1.2 class, A3/A6/flat profile, floor height, minimum full-width headroom, crown height, and adjacency permissions. Service sockets are explicit optional branches; gallery display sockets cannot silently become service doors. Rotate rooms by 90-degree steps; mirror only validated variants because signage, UV direction and hanging order must remain correct.

Separate these concerns:

1. **Museum plan:** decide which rooms and links exist, before building nodes.
2. **Display plan:** assign photographs and reserve wall spans before placing decorative objects.
3. **Realization:** build currently needed shell sections, frames, lighting and props.

The planner validates overlap, portal compatibility and graph connectivity. A room only connects through declared sockets. Never cut a new doorway through assigned photos or put a frame across a chunk boundary without a stable owner. Unused sockets become solid wall plus eligible display space on the next layout revision.

### Infinite composition recommendation

For version one, use **indexed wings along a continuous spine, with loops inside each wing**. This is spatially endless and easier to navigate and test than unrestricted two-dimensional room growth. Each wing has a compatible entry and exit. Choose from several prevalidated wing arrangements, alternate orientations and room order, and vary gallery contents, fin arrangement, materials and court focal objects. Do not rotate whole wings in a way that moves their reserved entry/exit sockets.

The atlas's large wing occupies a 108 x 108 m planning envelope. It includes all six galleries, two loops and a continuous entry-to-next-wing path. It is a demonstrator, not the only permitted wing or a promise that every collection uses a giant footprint. Small-collection layouts use much smaller envelopes. Reserve corridor routes before room packing; reject overlaps rather than patching paths after the fact.

The spine expands in the forward direction from the arrival hall. Reversal returns to the same wings, pictures and room state. An optional later bidirectional extension can allocate negative wing indices; negative world coordinates must already be handled correctly by geometry, chunk mapping and tests. Do not promise arbitrary-direction expansion for the initial implementation.

### Random service placement with stable revisits

Randomness selects from **predeclared service pockets**, rather than carving arbitrary holes after the museum has been furnished. First solve the public gallery/connector graph and reserve exits, skylights, hanging runs and viewing aprons. Next evaluate eligible side sockets and candidate support footprints, then finalize photo packing around any selected service boundary. Keep public route connectivity independent of the service graph.

Proposed initial tuning, all subject to visual review:

- Give each eligible side socket a seeded 25% candidacy chance. This is an input probability, not a promised observed encounter rate after spacing/fit rejection.
- Aim for roughly 4-8 public rooms between service entrances; cap at two service pockets in a large wing. A pocket contains one small room or a rare cluster of up to three rooms.
- Suggested room-type weights: S1 40%, S2 25%, S3 25%, S4 10%. Reweight only across variants that physically fit; do not enlarge a pocket into reserved public space.
- Limit the total service floor area, including dedicated vestibules/passages, to 8% of planned public floor area. Small collections receive zero or one modest store; infrastructure does not expand merely to create an empty maze.
- A branch must attach to a reachable public connector or secondary junction. Place the door away from the arrival hero view, major photo walls, skylight axes and gallery exit approaches. Recessing the door behind a short return can hide it from distant views while keeping the approach readable.
- Reject any overlap with gallery shells, photo aprons, sky openings, neighboring service branches or wing seams. If a candidate fails, omit it and close its socket with a complete wall; never distort the public route to force it in.

Derive selection from a dedicated architecture stream using stable wing ID, socket ID and variant version. It must not depend on photo count/order, load order, frame seed or whether another room is already resident. Persist the selected room/door state with the wing. Service branches share the owning wing's streaming lifecycle and bounded prop/light budgets. A later service shortcut between two public rooms is allowed only as a validated variant; no first-version service connection crosses a wing boundary.

The wing sheet shows two small example pockets. Sheet 18 shows the rarer multi-room cluster in detail. These drawings explain attachment and clearance; they do not require every wing to contain all support-room types.

### Allocation and determinism

Persist a library manifest with stable photo IDs and an exhibition revision. Allocate photos through a deterministic ordered list into stable `(wing, room, wall-run, ordinal)` slots; maintain the inverse photo-to-location index for the directory. Do not use `hash(slot) modulo photo_count`: that skips some pictures, repeats others, and reshuffles everything when the count changes.

Separate the architecture seed from collection order and frame style seed. Default first import: natural relative-path order, subfolder groups, configurable seeded shuffle as a later simple option. Keep first-cycle assignments unique and complete. Repeats in subsequent cycles are explicit. Ratio-aware packing may defer an image to a compatible run, but cannot silently drop it; every deferred image is either placed in an overflow gallery or reported as unsupported.

Updates append new items to future allocation by default; retain visited placements. A changed photo can keep its ID if its path is unchanged, with a content revision. Deletions preserve a reserved slot until a deliberate rehang; remove the empty frame on safe application of the update. A separate **Rehang collection** action can rebuild all assignments and resets old spatial bookmarks with clear notice. Do not rehang the room while a visitor is looking at it.

## 6. Skylights, skyboxes and bright lighting

The sky is a required architectural feature, not a painted white ceiling. Use one world-space sky shared by all rooms, visible through genuinely open roof geometry. Start with a high-quality static pure-sky panorama or a restrained procedural blue sky plus a cloud layer. A pure-sky image avoids terrain/buildings appearing through roof openings. Clouds are static initially; very slow drift is optional only after stereo review.

The baseline rendering design separates **visible sky**, **ambient illumination**, **direct sun**, and **gallery wall fill**. A sky background alone does not guarantee attractive interior lighting. Prototype the renderer-specific combination before choosing the final light rig. The current amber fixture palette, fog and dim-room state logic should not drive museum illumination.

### Roof geometry

Use thick, opaque roof slabs, properly closed opening reveals and a low white parapet/roof curb. Above the ceiling, shallow sloped reveals can open the view to the sky. Keep beams sparse and on the existing ceiling-bay rhythm. Optional clear glazing is a later high-quality feature; the first version can use an unobtrusive opening with no expensive transparent pane. The entire room remains indoors for navigation; no roof access or outdoor gameplay is needed.

Provide complete outer roof surfaces for any geometry visible through adjacent skylights. A skybox appears at infinity and does not conceal exposed neighboring geometry. Check views from eye height, seated height, near an opening and across tall-to-low room transitions. Use roof collars or higher parapets where required. Stream all shadow-casting roof/wall geometry needed by the visible aperture, not just the camera's current room.

### Lighting recommendation

- Fixed daylight direction and time of day; one coherent sun direction matches the sky image when used.
- Neutral soft interior fill, with the existing principle of room-local material/ambient behavior retained. Do not globally change exposure when crossing a doorway.
- Limited wall-wash lights by wall run, not a shadow-casting spotlight on every photo.
- Matte white walls and honed marble as the default. Restrained reflection probes after measurement; no mandatory real-time planar floor reflections.
- Photographs use a controlled print material. Compare neutral lit and lightly compensated variants with real reference images; avoid glowing emissive billboards and avoid washed-out whites.
- Shadows from roof edges may move across floors, but avoid strong moving glare or sun streaks directly over most photographs. Coordinate openings and sun direction in the source scene.
- Keep separate desktop and VR quality policies. Expensive GI, screen-space reflections, glass and volumetric clouds are enhancements, not baseline dependencies.

The 9 m rooms must still feel bright down at artwork height. If direct sun shadows are too expensive or cause leaks in streamed rooms, the baseline can use sky visibility plus carefully bounded local fill/wash lighting. Evaluate that alternative in a paired source GPU capture; do not silently drop the visible blue-sky requirement.

## 7. External photo library

### Location and file contract

On macOS, `Photos` is beside `Photo Museum.app`, not inside `Contents/MacOS`. On Windows it is beside the `.exe`. Source development uses an explicitly configured local fixture folder. The existing settings loader already distinguishes the `.app` parent and is a useful reference, but factor the path rule into a shared resolver rather than duplicate ad hoc string logic.

```text
Museum/
  Photo Museum.app          # macOS; Windows has the executable here
  Photos/
    Family/
      001.jpg
      002.png
    Travel/
      coastline.webp
  photo-museum.settings.json   # optional advanced configuration
```

The source folder is read-only to the museum. Thumbnails, normalized derivatives, manifests, visit state and logs go into the new museum user-data directory. Never rewrite, rotate in place, rename, delete or upload original photos. Do not bundle Erfan's photos into an export. If the sibling path cannot be read, offer a folder choice; do not require the binary directory to be writable. Resolve macOS application relocation/translocation and Unicode paths in the platform path spike.

### Supported input: make the first contract explicit

First version: static JPEG/JPG, PNG and WebP, with case-insensitive extensions. Recursively scan subfolders, skip hidden files/temporary files, and do not follow directory symlinks by default. Ignore unsupported files and summarize them. Treat animated images, GIF, TIFF, HEIC/HEIF, RAW, HDR/EXR and video as unsupported initially; HEIC is a likely next priority if phone photos dominate. Accepting a filename extension is not proof the file decodes.

Godot documents runtime `Image` loading for user-provided files, with format-specific JPEG, PNG and WebP loaders. These should be separate from imported project resources. [Godot runtime file loading](https://docs.godotengine.org/en/stable/tutorials/io/runtime_file_loading_and_saving.html).

**Required early spike:** EXIF orientation, ICC/color profiles and oversized decode behavior on local Godot 4.7.2. Do not assume those behaviors from generic `Image.load` support. Test all eight orientation cases, including mirrored variants. If built-in loading does not normalize them, implement bounded metadata handling and pixel transforms or evaluate a small packaged image-decoder extension. Do not rely on Python or external command-line image tools being installed on the visitor's machine. HEIC and broad color management may justify a codec dependency; keep that decision explicit.

V1 color target is SDR sRGB. Convert tagged wider-gamut inputs correctly when a validated converter exists; otherwise report the limitation and offer an sRGB export workflow rather than claim exact color. Grayscale and alpha PNGs need explicit tests. Composite transparency over the chosen mat/background, never accidental black.

### Catalog, updates and errors

Store a generated photo ID, normalized relative path, byte size, modification time, decoded/oriented dimensions, format, fingerprint state, optional title and subfolder collection. Initial IDs are persisted; do not derive permanent identity solely from a path that can be renamed. On a likely rename, a content fingerprint can reconcile identity. Hashing all source bytes must run progressively and must not block first entry.

Scan metadata before decoding full images. Present progress and cancel safely. Check partially copied files through size/time stability before decode; use atomic cache writes and retry transient read failures on refresh. Detect changes at startup and via manual refresh first. A future background watcher should debounce, not rescan thousands of files each frame. Build an immutable candidate manifest, validate it, then activate it at a safe transition. Missing/inaccessible folders retain visit state and give a recoverable message.

Bad or oversized files receive a clear issue entry, not a crash or infinite retry. One corrupt photo does not invalidate the entire library. Identical copies can remain separate items by default; an optional deduplicate action can collapse them later. Do not expose EXIF GPS or other private metadata in captions by default. Titles are optional; filenames remain available in the directory even when wall labels are hidden.

## 8. Correct ratios and beautiful frame families

The visible image uses its orientation-corrected aspect ratio. Never stretch a frame scene including its artwork to fill a wall cell. Generate picture plane, mat opening and frame rails separately. Scale rail length while keeping the profile width/depth and corner construction consistent.

For oriented pixel dimensions `w, h`, outer slot limits `Bw, Bh`, mat margin `m` and rail face width `f`:

```text
available_w = Bw - 2 * (m + f)
available_h = Bh - 2 * (m + f)
s = min(available_w / w, available_h / h)
image_w = w * s
image_h = h * s
outer_w = image_w + 2 * (m + f)
outer_h = image_h + 2 * (m + f)
```

The outer frame fits inside the slot and follows the image ratio plus borders. It does not require every photo to share one outer rectangle. Reject non-positive dimensions. Use oriented dimensions before fitting, and keep texture UVs at the full image extent. Default is **fit, no crop**. Any future crop option must be explicit and reversible.

Example: a 6000 x 4000 landscape in a 2.0 x 1.5 m outer envelope, with 0.08 m mat and 0.04 m rails, gets a 1.76 x 1.173 m picture and about a 2.0 x 1.413 m outer frame. A portrait receives a taller suitable slot instead of being squashed into this landscape envelope.

| Family | Proposed use | Construction |
|---|---|---|
| Thin black metal | Crisp photographic collections | 15-25 mm face, shallow profile; off-white mat |
| White gallery frame | Default airy white rooms | 25-40 mm face, subtle depth/shadow, white mat |
| Pale oak | Warm family/landscape collections | 25-45 mm face, quiet grain, neutral mat |
| Brushed champagne metal | Occasional formal exhibition | 15-25 mm face; restrained highlights |
| Deep shadow-box | Selected hero images | 50-80 mm overall depth; controlled inset |
| Float mount / frameless panel | Panorama or contemporary sequence | Thin rigid panel with finished edges and small wall standoff |

Start with white, black and oak. Additional types are later variants, not six bespoke imported models per photograph. Keep one dominant frame family per room or folder group. Variation should look curated, not randomly shuffled on every wall.

Working image long-edge bands: small 0.5-0.8 m, medium 1.0-1.4 m, large 1.6-2.2 m, hero 2.4-3.0 m; panoramas may reach 4.8 m on reserved runs. These are adjustable design ranges, not rigid aspect-ratio categories. Low-resolution sources should avoid oversized presentation or show a quality notice in the directory. Preserve the original image; downscale only derived display textures.

### Wall-run packing

Compute eligible wall intervals after subtracting doors, corners, switches/signage, structural joins and prop/viewing exclusions. Reserve at least 0.6 m from portal edges and 0.45 m from inside corners as initial visual targets. Separate outer frames by roughly 0.35-0.6 m according to scale. Hang a single row by default with consistent centers; tall prints may shift up to keep their bottom around 0.45 m or higher. Validate the actual frame bottom/top, mat and label bounds, not just a center point.

Assign photos first, then place benches and decorative assets in the remaining reservations. Frames never appear on transparent glass, curved fragments too narrow to support them, or inaccessible walls. A double-sided fin has distinct face IDs and two independent hanging runs; each frame is owned once even if the fin spans several chunks. The photograph sits in front of its backing with intentional physical separation. Do not stack coplanar photo, mat, glass and wall surfaces.

## 9. Thousands of photographs without thousands of textures

The important scale is resident decoded pixels, not file count. A 2048 x 2048 RGBA8 image costs 16 MiB before mipmaps, about 21.3 MiB with a full chain. One hundred such textures already approach 2.1 GiB, before architecture, shadow maps and stereo render targets. JPEG disk size is not a GPU-memory estimate. These are arithmetic estimates, not measurements on this game.

### Proposed pipeline and ownership

`scan -> catalog -> exhibition assignment -> nearby requests -> decode/normalize -> derivative cache -> budgeted texture upload -> visible frame`

- The catalog holds metadata for the whole collection; inactive rooms do not hold texture references.
- Workers own CPU file-read/decode/resize jobs and return immutable results. Bound concurrency and peak pixels; start with one decoder and only increase after measurement.
- The main thread owns scene mutation and staged GPU texture creation. Godot explicitly cautions against active scene-tree changes and direct GPU operations from worker threads. [Godot thread-safe APIs](https://docs.godotengine.org/en/stable/tutorials/performance/thread_safe_apis.html).
- Each request carries a photo revision and world-generation token; ignore stale results after a refresh, unload or travel.
- Cache levels might use 256/512 px previews, 1024 px room images, 2048 px near-view images, and an optional 4096 px tier for a small number of close hero pictures. Use aspect-preserving dimensions rather than square padding.
- Prioritize projected image size and distance, including both eyes in VR. Apply hysteresis to avoid repeated resolution swaps. Share one resident texture across repeated uses of the same photo/revision/size.
- Load shells and collision before visitors can enter. Frames may first show a neutral mat or thumbnail, then become sharp. Never expose an unfinished floor while waiting for an image.
- Maintain a byte-counted LRU with explicit pins for visible/nearby artwork and a hard emergency downgrade path. Disconnect frame references on unload so cache eviction actually releases textures.

### Initial tuning envelopes, not guarantees

| Resource | Initial proposal | Measurement / fallback |
|---|---|---|
| Photo GPU pool, desktop | 512 MiB | Lower resolutions if pool pressure persists |
| Photo GPU pool, VR | 256 MiB | Protect head tracking and frame delivery before print sharpness |
| In-flight decode memory | 256 MiB provisional | Preflight dimensions, one large job, reject or use reduced decode before allocation |
| Generated image disk cache | 2 GiB configurable | Evict derived files; never originals |
| Texture upload slice | Aim around 1 ms / frame, typically one bounded upload | An indivisible upload may exceed it; profile actual stalls |
| Room visibility | Current room, portals and required neighbor shells | Visibility/occlusion plus room ownership; no fixed promise of exactly three rooms |

These budgets are additive to the rest of the renderer. For example, a 6000 x 4000 RGBA decode is about 91.6 MiB; keeping an original, rotated copy and resample buffer concurrently can exceed 256 MiB. Preflight and admission control must account for scratch allocations, not just final thumbnails. Initial fallback: skip files beyond the validated decode envelope with a helpful message. Supporting extremely large panoramas can require reduced-resolution decoding or tiled derivatives; this is an early technical decision, not a hidden assumption.

Do not build one enormous texture atlas for the full library. Keep unique photo planes straightforward first; combine or instance repeated frame geometry separately where useful. Distinct photo textures still have draw/material cost. Measure visible artwork counts before adopting texture arrays or atlases, which complicate refreshes, format support and eviction.

Room geometry streaming and photo streaming are distinct budgets. The current 3 ms VR inter-chunk target does not interrupt a single expensive chunk build. Large gallery realization must therefore be divided into independently scheduled shell, collision, display and decoration work, or prepared incrementally before entry. Retaining an entire 36 m hall must not force one large synchronous frame-construction job.

Long-distance precision also matters. Store logical wing IDs and local room coordinates independently from scene position. Plan origin rebasing at a controlled wing boundary before coordinates become large; update physics, XR rig anchors, queued jobs, audio and diagnostics together. Do not claim literal unbounded travel with ever-growing floating-point transforms or an unbounded list of visited nodes.

## 10. VR and desktop behavior

Preserve working full-game VR behavior: tracked head/hands, grounded locomotion, 30-degree snap turning, seated/standing collision handling, head-through-wall protection, controller menus, focus/loss recovery, readable loading feedback and desktop fallback. Existing source enables OpenXR on Windows; do not infer macOS headset support from the macOS desktop build. Physical headset verification remains Erfan's responsibility.

The museum can simplify visible controls without discarding the underlying VR support. Retain screenshot/report actions and menu navigation. Make flashlight/prop grabbing optional tools if desired later; remove their mandatory dependency from basic locomotion. Keep right-trigger aiming available for a photo information action. Statues and frames should not become accidentally grabbable objects.

Teleport locomotion is a possible comfort addition, not something verified in the current adapter. Treat it as a separate choice after the preserved smooth movement and snap turn are stable. Do not add automatic camera tours or force head motion. Directory travel uses an explicit user action and a short fade while preserving tracked head orientation.

Proposed VR performance objective: meet the actual target headset refresh budget under an agreed hardware/quality profile (for example, 11.1 ms at 90 Hz). The current project and this planning milestone establish no such performance result. Track CPU/GPU frame times, missed frames, upload stalls, resident memory and reversal behavior. Test bright marble specular aliasing, thin frame edges and foliage alpha in stereo; good desktop screenshots alone are insufficient.

## 11. Asset acquisition and art pipeline

See the [museum collection catalog](../../assets/museum/catalog.md) for the selected assets and acquisition records. Erfan chooses final assets. All assets must be free to obtain and permitted for commercial game use. Prefer verified CC0 candidates, including the installed BlenderKit catalog; exclude paid/subscription assets and entries with unresolved distribution conditions.

Start with a coherent small set: two pale floor materials, one white wall material, one subtle concrete, one sky, three frame finishes, one bench, two plinth forms, one bust, one freestanding sculpture, one indoor tree, two small plants, two pots and two vases. A completed visual slice should decide which additional free-commercial variants actually help.

Prefer reusable materials and individual exhibit objects over a complete prebuilt museum environment. Most architecture, frame profiles, plinths and simple pots can be authored to our dimensions. Complex foliage and sculpture are the strongest candidates for sourcing.

### Import acceptance checklist

- Exact source URL, author, license/version and redistribution terms recorded with the asset. "Free download" alone is insufficient.
- Editable source plus portable PBR textures; GLB/glTF preferred for runtime conversion. Verify named material slots and a modest texture/material count.
- Blender ground at Z=0, center on XY, correct scale and forward axis; museum runtime uses meters. Static collision uses simple hulls or `-colonly` where appropriate.
- Separate display mesh from collision. Frames are fixed; tree collision usually includes planter/trunk, not every leaf. Statues use a simple stable display-volume collision.
- Working LOD targets: hero statue roughly 30-80k triangles near, medium 10-25k, far 2-8k; smaller decorative objects lower. These are starting budgets, not approval thresholds independent of visible count.
- Leaves favor alpha scissor/hash with a tested stereo result; avoid large stacked blended cards and wind motion until measured. One or two trees per court, no accidental forest in a gallery.
- Texture starting point: 2K most materials/props, selective 4K hero objects or close floor samples; no blanket 8K imports. Inspect normal-map convention and channel packing.
- Reimport changed inputs, inspect neutral front/back/side views, then inspect actual daylight rooms. Scans may contain baked shadows that look wrong under new lights.

## 12. Implementation milestones and acceptance gates

The sequence is intentionally reviewable. Each implementation milestone receives source checks, scoped diff review and a Conventional Commit. Runtime changes then require the authorized macOS promotion workflow; Windows exports only when requested. Agents do not launch/re-verify exported packages. No new release or player test is required for this proposal alone.

| Phase | Deliverable | Gate before moving on |
|---|---|---|
| 0. Direction review | This proposal, blueprints, asset shortlist, fresh museum memory | Erfan chooses architectural direction, initial assets and first implementation scope |
| 1. Technical proof | Isolated photo/EXIF/color/large-file fixture; one tall sky-lit white room; neutral VR service boundary | Correct orientation/ratio; known color/codec limits; headset lifecycle still source-tested; sky and print response reviewed |
| 2. Museum vertical slice | A0 + G1 + G4, A3 portal, one optional S1 prototype, 20-40 supplied photos, three frame finishes, one statue/tree candidate | End-to-end folder discovery, assignment, traversal, bright source GPU captures, prepared player review |
| 3. Complete photo pipeline | Catalog revisions, refresh, cache, large collection indexing, directory lookup | 1/12/100/1,000/10,000-photo fixtures; every accepted photo reachable; bounded residency and stale-job rejection |
| 4. Museum generation | G2-G7, A3/A6 connector kit, sparse S1-S4 pockets, loops and wing continuation | No overlaps/gaps, matched arch profiles, public connectivity independent of services, service budget/spacing, deterministic revisit, correct photo allocation and bounded realization |
| 5. Art and daylight | Chosen marble/wall/sky/foliage/sculpture assets; final room lighting | Source GPU inspection at 4.5/6/9 m, both-side joins and roof sightlines, representative stereo/player review |
| 6. Product cleanup | Museum settings/menus/saves/branding; remove unused horror assets and tests | No remaining reachable horror dependencies; old player data preserved; package inclusion audited |
| 7. Scale and release | Long-travel memory/origin-rebase work, quality tuning, final source checks and macOS build | Source results + package built clearly distinguished from Erfan's pending platform/headset verification |

Phase 1 should resolve the highest-risk uncertainties before adapting a large asset collection or refactoring every room. Do not estimate calendar dates until its codec, lighting and VR measurements exist. Geometry and photo pipeline work can be developed as separate interfaces, but each integration needs a shared stable test fixture.

### Proposed technical ownership

Names below are intended modules, not existing files:

| Module | Responsibility |
|---|---|
| PhotoLibrary | Discover files, metadata, stable IDs and immutable collection revisions |
| PhotoDecodeService | Bounded CPU jobs, orientation/color normalization and derivative creation |
| PhotoTextureCache | Main-thread uploads, byte budgets, residency/pins, cancellation and shared textures |
| ExhibitionPlanner | Collection order, compatible slots, unique coverage, photo-to-location directory |
| MuseumLayout | Room graph, sockets, wing templates, seed and logical coordinates |
| GalleryBuilder | Shell surfaces, collision, roof openings, display runs and ownership |
| FrameFactory | Ratio-correct plane, mat, rails, material variants and physical bounds |
| MuseumPresentation | Sky, room fill, wall wash and static decoration reservations |
| MuseumVisit | Position/bookmarks, exhibition revision, settings identity and safe restoration |

Avoid replacing the current large generator with a single equally large museum script. Data-only planning must be separable from node realization and image I/O. This enables deterministic layout tests without decoding photographs or opening a headset.

## 13. Verification plan

### Reuse the existing harnesses where their invariant survives


| Risk | Required assertion or evidence |
|---|---|
| Photo loss/repetition | Every accepted ID gets a first-cycle slot; no duplicate assignments; inverse lookup resolves correctly |
| Ratios/orientation | Landscape/portrait/square/extreme panorama; all eight EXIF cases; no stretch/crop; source files unchanged |
| Bad input | Empty/missing/read-only folder, Unicode and nested names, symlink policy, corrupt/partial/huge files, unsupported formats |
| Updates | Add/remove/rename/replace while idle and during load; stable visited placement; no stale texture applied to a reused frame |
| Cache | Rapid forward/reverse travel, repeated same photo, revision changes, eviction, canceled jobs and bounded byte peaks |
| Room assembly | Nonoverlap, connected graph, matched portals, complete roof/wall closure, collision clearance and display run validity |
| Long travel | Revisit identity, bounded active nodes/caches, safe logical-to-local mapping and origin shift recovery |
| VR preservation | Controls, menus, pause/focus/disconnect, desktop fallback, loading feedback and collision with synthetic source poses |
| Visual quality | GPU views plus Erfan's perception: sky/cloud stereo, frame rails, photo color, marble reflections, foliage and room brightness |

Additional architecture checks: prove arch crown/ring fit on both neighbors at 4.5/6/9 m, full-width head clearance and no box collider through the curve. Check G7 cross-aisles against piers. For services, test no-service/forced-service/area-cap fixtures, deterministic load order, failed-fit closure, door swings, sealed lower ceilings, and unchanged public/photo reachability.

Every architectural change requires close source GPU views from both accessible sides, oblique angles and small camera translations. Cover roof reveals, jamb/lintel joins, tall-to-low transitions, fin caps, wall/floor corners and portal trims at the affected heights. Check overlapping/coplanar exposed faces, Z-fighting, texture joins, backsides and gaps. Headless success cannot replace this gate.

Performance fixtures should report hardware, renderer, quality, visible photos, input dimensions, cold/warm state and concurrent jobs. Measure startup time to a usable arrival room, catalog progress, worst stalls, p95/p99 frame times and peak CPU/GPU/cache residency. Do not infer headset performance from headless timings or claim a budget is met merely because its limit was configured.

### Prepared future player scenarios

1. **Architecture and sky:** enter the court, look upward near each edge, walk to the tall hall and back; assess spaciousness, brightness, cloud appearance and any roof gaps.
2. **Photo presentation:** compare a portrait, landscape, panorama and phone-orientation sample; approach closely, sit/stand in VR, check sharpness and color against the supplied source.
3. **Large collection:** walk through three wings, turn back quickly, use the directory to a distant photo, then return; report stalls, late images and incorrect reassignment.
4. **Comfort:** walk, snap turn, pause and recover focus; review floor glare, edge shimmer and tall-room scale on the actual headset.

These are future review cards. Exact seed, fixture, launch command and build commit must be supplied after implementation and source verification, not invented now.

## 14. Decisions for the proposal review

Recommended starting choices are explicit so the first implementation can remain small:

1. **Architecture:** modern white museum with restrained classical sculpture; Grand Hall and Sky Court are the signature rooms. Use arched public entryways, with an occasional Arcade Gallery and discreet support rooms. Keep the floor level throughout v1.
2. **Sky:** fixed blue sky with soft clouds, actual skylights, optional glass later. Approve 9 m ceilings for G3/G4 and 6 m for most other galleries.
3. **Collection behavior:** show every accepted photo once before repeats; endless continuation remains clearly labeled. Folder-based grouping and natural filename order first.
4. **Frame styles:** white, black and pale oak first; no automatic cropping; glass off in the baseline.
5. **Images:** JPEG/PNG/WebP first, with orientation support required. Determine whether HEIC and color-profile conversion are launch requirements after inspecting Erfan's sample set.
6. **Assets:** select the first floor, wall, sky, statue, tree/plant and pot from the shortlist or supply alternatives. Use only free-commercial assets. Ten CC0 assets are already imported; review the expanded illustrated BlenderKit candidates before further conversion.
7. **First playable scope:** A0 + G1 + G4, one A3 doorway and an optional S1 closet with 20-40 representative supplied photographs, preserving VR and containing no horror behavior.


## 15. Research and limits

Current source is authoritative for inherited behavior. Referenced public Godot documentation describes APIs and cautions; it is not evidence that this exact 4.7.2 build already handles every image/renderer case. The source review found the direct VR-to-SoundDirector and dummy-motion dependencies, the fixed frame catalog, `.app` parent-path handling and bounded chunk queues; these justify the staged refactor.
