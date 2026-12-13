# Museum of U galleries

Oak lanterns cast bands of afternoon light into the galleries. Deep windows open onto an autumn park, and the sculpture hall and winter garden have distinct wall finishes. The [daylight catalog](assets/museum/daylight.md) documents the design references, in-game views and asset credits. Three [collection galleries and a new service loop](museum_annexes.md) extend the six original plans. The earlier galleries and service rooms build on the [November 14 collection](assets/museum/playtest-feedback.md), with [eight sourced backstage models](assets/museum/backstage.md).
The [original proposal](plans/photo_museum/proposal.md) and
[blueprint atlas](plans/photo_museum/photo-museum-blueprints.pdf) remain the wider roadmap.

![Sculpture Hall, captured from Godot](images/museum-draft/gallery.jpg)

Eight plinths host a different selection in each of three successive Sculpture Halls. The reclining Naiad, carved wood figures, patinated bronzes and returning favorites share the same viewing aisles. [Sculpture Hall collection and in-game views](assets/museum/sculpture-rotation.md).

## Start a visit and add photos

Open **Museum of U** and choose **New visit → Start**. Desktop, controller and OpenXR share the gallery. Use **E** at a service door on desktop to visit the Back Hall, Storage and Preparation rooms. [Visitor controls](controllers.md) · [VR controls](vr.md)

**Open photos folder** opens the library selected when the app started. The first matching row determines its location.

| When | Library |
| --- | --- |
| Explicit folder argument | `--photos /path/to/album` or `--photos=/path/to/album` |
| A home library exists | `~/Museum of U` on macOS and Linux or `%USERPROFILE%\Museum of U` on Windows |
| A portable library exists | `photos` or `Photos` beside the Mac app or desktop executable, or beside `project.godot` for source runs |
| Fresh installation | Create `Museum of U` in the visitor’s home folder |

An empty library receives 21 JPEGs copied byte-for-byte from the bundled originals in `sample/`. The app creates a **Sample** subfolder, or uses **Sample 2**, **Sample 3**, and so on if the name is already taken. An existing file with a supported extension anywhere in the library preserves the album as it is. If the selected directory is empty and the app cannot write there, it can display the bundled photographs directly.

The game reads JPEG, PNG and still WebP images recursively and sorts them naturally by relative path. Start a new visit to rescan after adding or removing pictures. Frames preserve image proportions and display without captions. [Image sizes and supported metadata](#streaming-and-limits)

## Bring your own music

Open the active library with **Open photos folder** on the title screen. Put MP3 files directly inside a `Music` or `music` subfolder. Each time a visit loads, the museum checks those folders and queues tracks in natural filename order (`2.mp3` before `10.mp3`). On a case-sensitive drive with both folders present, `Music` plays first. The museum skips unreadable tracks. It uses its two bundled tracks when there are no playable MP3s.

The playlist repeats, including while paused, at 0.95× speed. Music starts at 20% (about −14 dB). Desktop **Settings → Audio → Music** and **VR Settings → Music** adjust the saved gain or mute setting. Crossing the garden threshold fades the gallery soundtrack over three seconds. Returning restores it at the current point in the playlist.

## Rooms and collection

Behind the starting position, new visits have a permanent [Exposure Wing](exposure_wing.md) with two basement levels, a sky lounge and the upper Lantern Cinema. Each repeating wing occupies 42 m along the streaming axis. The original route bends through four public rooms. Enter the Sculpture Hall through a wall arch, turn into the Garden Lounge,
then turn again into the return gallery. Alternate wings rotate 180 degrees,
reversing the sequence and side of travel. Six deterministic plan combinations
provide L, cross, stepped and broad-room footprints on the retained 3 m grid.
New visits also open a second route through the planted lounge to a rotating exhibition. A green door there leads back to Back Hall. The first Garden Lounge and every third wing thereafter also have an open arch beside the park window. It leads to a reflecting pool, a 72 m gravel walk and a second court beneath the trees. Behind the court, visitors can wander another 32 m into the woods on leaf litter. [Outdoor courts and woodland assets](assets/museum/woodland.md)

| Space | Features |
|---|---|
| Arrival Gallery | 6 m oak-boarded ceiling and curved daylight lantern, sculpture, detailed bench and double-sided display wall |
| Sculpture Hall | Terracotta exterior walls, deep park window and eight sculptures on honed stone plinths with bronze bases |
| Garden Lounge | Sage walls, 9 m lantern, oak screen, deep park window, a magnolia or palm and four tree-facing benches |
| Cross Gallery | Side alcove, double-sided display wall, bust, sculpture and a storage branch |
| Back Hall | Turning 3 m wide service hallway with sourced pendants and wall lights; animated sage/slate doors |
| Storage / Preparation | Three plan combinations with 72–81 m² per room: rectangular or L-shaped storage/preparation, sourced shelving, drawer cabinets, carts, crates and worktables |

The two original galleries retain **28 picture positions**, including eight on two
double-sided display walls. Each new exhibition adds **eight positions** and a
seventh bench. The original rooms hold twelve or thirteen sculptures, three
ceramic displays, six carved benches, fifteen potted plants and one court tree. The
sculpture-only hall and planted lounge provide different experiences between the
picture galleries. Figurative pieces align to 90-degree directions toward their
viewing areas. Tree root flares remain buried in larger-scale dirt.

Seats face a sculpture, picture or the central tree. Each has at least 1.25 m
between its visual footprint and other furnishings, with a checked walking loop
around it. All exhibit plinths and both gallery partitions also have checked
walking loops. The two contrasting teal partitions are shorter, leaving clear
passages at their ends and distinct viewing space on either side.

![Additional gallery bay](images/museum-draft/gallery-bay.jpg)

The larger gallery bays add a focal figure sculpture. Every furnishing footprint stays within its room plan.

Pictures occupy one row centered 1.75 m above the floor, without photo captions.
Their full frames leave at least 0.60 m to wall corners and openings, 0.50 m to
partition ends, and 0.40 m between neighboring partition frames. Wall images fit
within 2.2 × 1.75 m and shrink further on narrow wall sections; partition images
fit within 1.66 × 1.5 m. Every image preserves its aspect ratio. Positions spread
across at least three wall directions in each picture gallery. Frames rest against their supporting surfaces. Each position reserves a standing area 2.4 m in front of the image and clear views to its lower corners, center and upper corners; plants and plinths cannot occupy that viewing area.

Arches match the dark brown baseboard trim, with a contrasting surround and a deeper reveal, visible without the
flashlight; the original openings have 2.8 m of clear width. The smaller arch off the garden is 2.25 m wide. Baseboards terminate against
opening casings. Stepped cornices follow each room's outline and ceiling height,
with closed inside/outside corners and no extensions into neighboring rooms. A darker stone tone keeps the upper profile visible on differently lit walls.
The oak ribs and window reveals cast directional shadows. A narrow illuminated
cornice lights the ceiling edge, and the photo lights aim at the facing walls.
The foliage panorama, sun and modeled grasses share a consistent direction.
Max Frames uses a softer sun and a projection of the lantern on each public floor,
so the rhythm of the openings survives with shadow maps disabled.

![Sourced storage furniture](images/museum-draft/storage.jpg)

The Marina bench stands at the pool. Grab3D’s hardwood Park Benches face a seeded selection of animal sculpture in the forest clearing. The slotted vase, Dali bench and old static service door belong to earlier installations.

![Winter garden and park window](images/museum-draft/sky-court.jpg)

![Buried root flare and larger-scale dirt texture](images/museum-draft/soil.jpg)

The [eleven new BlenderKit imports](assets/museum/playtest-expansion.md) were
individually verified free and CC0. The catalog includes actual Godot previews,
creators, dimensions, mesh budgets and exact provenance. Retained earlier
[materials](assets/museum/materials.md) and [service furnishings](assets/museum/refinement.md)
complete the collection. The new service furnishings are all free CC0 BlenderKit imports; no replacement shelf or workbench model was fabricated. The latest [eight bookmarked models](assets/museum/playtest-feedback.md)
are free under BlenderKit Royalty Free; public distribution protection remains
unresolved under its game conditions. The selected John Martin door retains its
authored hinge and handle animation. No paid upgrade was needed. Plinths, partitions, window frames, casings and picture
frames are project-authored geometry.

Every slot is filled when any
accepted images exist, using `(logical_wing × public_positions + slot) % photo_count`.
New visits use 36 public positions and earlier saved visits retain 28. Two additional
framed prints in Storage share images already hanging in the same wing. An empty catalog still generates the architecture.

## Streaming and limits

At most three wings reside. Expanded visits contain up to 114 frames and 108
distinct photo textures. Earlier saves retain their 84-frame limit.
The physical origin shifts in 42 m increments beyond 168 m; saves store the
integer wing origin and local pose. The top-level VR origin follows these shifts.
Display copies use a maximum 1,024-pixel long edge and mipmaps. The conservative
square-image texture bound is approximately 576 MiB for expanded visits, excluding models, sky,
render targets, temporary decoded originals and engine overhead.

Image decoding uses one CPU worker; GPU textures are created on the main thread.
Files over 64 MiB, dimensions above 16,384 pixels or images above 64 megapixels
are skipped. Header scans are bounded to 1 MiB. Hidden files and symlinks are
excluded. JPEG EXIF orientation is honored. HEIC, RAW, animated WebP, ICC
conversion, PNG/WebP orientation metadata and live folder watching are unsupported.
Use sRGB JPEG/PNG exports. Inserting/removing files can change hanging order.

The wing at the next doorway is already walkable. Crossing starts preparation of its next neighbor. A CPU worker clips the walls, calculates photo positions and places woodland vegetation. The main thread installs collision shapes and meshes in small batches, then attaches the finished wing. Turning back discards unwanted work. Loading a saved position waits for the floor at the destination. Prop scenes are reused throughout the visit.

The source fixture records frame intervals across six gallery crossings with `MUSEUM_STREAM_REVIEW=1`. The 10,000-entry fixture checks the bounds on photo residency. Headset frame pacing and comfort require device testing.

## Validation and cleanup

`test_museum_draft.gd` covers all six plans in both orientations and the repeated first plan after the initial entrance, actual turning
capsule routes, both sides of the tree island, flush frame backing/spacing and unobstructed viewing areas, sculpture
cardinal alignment, pedestal support, buried trunk cores, density, bench spacing and viewing targets, sculpture/seat/partition walking loops, picture-free room roles, single-row hanging, full-frame edge margins, portrait/panorama fitting, absence of physical wall text, trim containment/corner continuity, local shadow bounds, exposed-face overlap, windows, arch jambs/crowns, rounded roofs at
3/4.5/6/9 m, glazing and mullion contacts, light-rib supports, inter-wing joins, animated service doors, backstage round-trip, tiny/empty/10k photo catalogs,
logical wing 100,000, VR rebasing and immutable launch settings. Source GPU views
cover room overviews, both-sided oblique/translated joins and asset fronts.
`MUSEUM_REPORT_REVIEW=1` additionally uses the seed and saved camera coordinates
of reports 010–016 as source regression fixtures; this does not bypass replay
version checks or claim a matching historical replay. `MUSEUM_REPORT_REVIEW=17` uses reports 017–022 and seed -29149105. `MUSEUM_REPORT_REVIEW=25` checks the sculpture light and storage ladder at the saved poses for 025 and 026. `MUSEUM_ALL_ANNEXES=1` checks all 36 exhibition, footprint and orientation combinations. The general checks also cover the first repeated plan, where the entrance meets a resident neighbor.
Use `MUSEUM_OUTDOOR_REVIEW=1` with seeds 1930 and 1931 to cover the six garden layouts. The harness sweeps the trail and both courts, checks connected off-trail ground with the player capsule, restores a Deep Woods save and exercises the audio transition. It checks all visible fence members against each other and the entrance masonry. A graphical source run captures the entrance from both sides, including close oblique views with small camera shifts. Seed 1277263287 reproduces the exterior plaster wall and both fence ends from reports 037–039. The asset harness additionally checks the horse's exact baked 1.8 m height.
Menu/save/load and synthetic VR menu checks exercise application integration.
Each wing supplies the finish facing its own room at a streamed boundary. Source checks compare the meshes of both resident wings and inspect the arches, taller garden end walls and the recorded camera positions in reports 028 and 029. [Test catalog](agent_catalog.md).

## Player review

Start a new visit and look at one of your photographs from the first gallery bench.
Step through the arch into the sculpture hall, then walk to the winter garden and
look back toward its park window. Compare the light on a bright photograph and
a dark one, and listen to the music while walking and standing still. In VR, look
along the window reveal and across the roof ribs on your usual quality setting.
Use B to record a specific visual snag. Broad feedback on the room you lingered
in, photo readability and the volume of the music helps guide the next pass.
