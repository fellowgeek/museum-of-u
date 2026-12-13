# The outdoor courts

In the first Garden Lounge, follow the wall with the park window to the open stone arch. A short level passage leads to **Reflection Court**. The Marina bench looks across a shallow pool toward a maple. A small bronze spout breaks the surface at the near end. A slender bronze rail follows the coping so visitors can look into the water from the edge.

![The bench, inlet and trees around Reflection Court in Godot](../../images/museum-draft/reflection-court.jpg)

Stand at the rail near the inlet to see the spray, bubbles and overlapping rings. From the opposite end, the gallery windows reflect across the slate bed. A darker strip of damp stone marks the waterline.

![A stream from the bronze lip meets the water above the slate bed](../../images/museum-draft/pool-inlet.jpg)

Either gravel path leads through the trees to **Woodland Court**, a circular clearing with two hardwood benches facing a low stone plinth. Each garden displays a bear, horse or carved wooden elephant. The visit seed selects the work and returning to that garden restores it. Continue around the loop to return to the pool. The path between its two ends measures 71.6 m. The garden appears in the first wing and every third wing after it.

![Gravel path through the ferns and trees, captured from the visitor's eye height](../../images/museum-draft/forest-walk.jpg)

![The hardwood benches facing a carved elephant in the woodland clearing](../../images/museum-draft/woodland-seating.jpg)

Beyond the clearing, step off the gravel into the **Deep Woods**. An additional 32 × 35 m of gently rolling forest floor is open for wandering. Fir saplings and fern colonies grow between mature trees, with two sunlit pockets where the canopy opens. Turn back toward the benches to find the loop again. A visit saved among the trees resumes there.

Look for fallen logs and stumps between clumps of fescue and young maples. Gold and green leaves catch the light above the gravel. With shadows enabled, sunlight strengthens along the walk and returns to gallery brightness as you come back through the arch.

With fog enabled, the more distant trunks gradually soften as you walk from the pool into the woods. On High and Balanced desktop settings the sun lights shallow banks of mist beneath the canopy, leaving nearby leaves clear. Low and VR use distance haze. The effect fades on the walk back to the galleries.

![Ferns and leaf litter beneath the canopy in the Deep Woods](../../images/museum-draft/deep-woods.jpg)

## Sound

The music fades out over three seconds as you cross the arch and returns to your selected volume as you go indoors. The playlist keeps its place. The spout has its own quiet loop that falls away along the path. Three stereo bird recordings supplied by Erfan play as a continuous 60.5-second outdoor loop. Each recording blends into the next, including at the repeat.

To replace the bundled birds or add an insect layer, put `birds.ogg` and/or `insects.ogg` in `third_party_assets/` and start a new visit. WAV and MP3 also work. With several formats for a layer, the game tries Ogg, WAV, then MP3. The two layers loop independently and respond to the master volume. Seamless recordings sound best.

- In this checkout and its promoted macOS build, use the project’s existing `third_party_assets/` folder.
- For a standalone installation, use a folder called `third_party_assets` beside the outer Mac app or the desktop executable.

## Models and materials

| Asset | Artist | Where it appears |
| --- | --- | --- |
| Ahorn tree | Blendkit Community | Spreading maples at the pool and clearing |
| Fir Tree 01 and Fern 02 | Poly Haven via Blendkit | Layered fir canopy and fern clusters along the path |
| High grass clump | Slinc_HD Janzen | Blades along the gravel edges |
| Rock Mossy Ground | PBRPX | Low outcrops among the ferns |
| European White Birch Bark | 3d-render.nl | Photographed bark on the generated silver birches |
| Marina Bench without Backrest | FortaMesh Moezi | Poolside seat |
| Park Bench | Grab3D | Cast-iron arms, bolted hardwood slats and a backrest on both clearing benches |
| Forest Leaves 02 | Rob Tuytel | Forest floor color and surface relief |
| Gravelly Sand | Dario Barresi | Color and surface relief along the curved trail |
| Leafy Grass | Charlotte Baglioni | Color and surface relief at the trail margins, moss on bark |
| [Dead Tree Trunk](https://polyhaven.com/a/dead_tree_trunk) and [Tree Stump 01](https://polyhaven.com/a/tree_stump_01) | Rob Tuytel | Fallen wood on the banks and beyond the clearing |

All thirteen sourced works listed here are CC0 and permit commercial game use. Each Blendkit entry was checked for both free access and its exact license. The manifest pins the sources, versions, downloaded files, modifications and runtime checksums. [Woodland manifest](woodland.json) · [Blendkit terms](https://www.blendkit.com/docs/licenses/) · [Poly Haven license](https://polyhaven.com/license)

Erfan selected the cast-iron and hardwood Park Bench from the three sourced models below. The other two are Nik Kottmann’s Stone Bench and Kirill Sannikov’s Painted Wooden Bench for Poly Haven. [Park Bench](https://grab3d.com/models/city/park-bench/) · [Stone Bench](https://www.blendkit.com/asset-gallery-detail/cc063c39-00d9-4d56-bdcf-cc8663826ade/) · [Painted Wooden Bench](https://polyhaven.com/a/painted_wooden_bench)

![Three detailed model alternatives rendered in Blender, with Erfan’s selected cast-iron seat at left](images/woodland-bench-options.jpg)

The silver birches were grown in Blender 5.2 with Sapling Tree Gen 1.0.0. Two seeds of the Silver Birch preset give the grove different branching silhouettes. The firs and maples retain their artists’ trunk and branch forms. Their smaller sprays use masked textures baked from the source models. The outer leaves and needles move a few centimeters in a shared breeze, with the trunks anchored. [Sapling Tree Gen](https://extensions.blender.org/add-ons/sapling-tree-gen/)

The [ground cover generator](../../../scripts/museum/woodland_cover.gd) builds the fescue, curled leaves and young shoots. Each garden has its own shade map based on plant and rock positions. The [Blender conversion script](../../../scripts/tools/import_woodland_assets.py) accepts `--deadwood` after Blender’s `--` separator to simplify and center the two scans. The pieces sit low in the soil, clear of the trail and paved courts. They are decorative and have no collision.

The pool coping, spill, ripples and water sound were made for the garden. Refraction, surface displacement and highlights follow the same wave field. Desktop High and Balanced settings add screen-space reflections near the pool. A [court panorama captured in Godot](../../../scripts/tools/bake_garden_reflection.gd) supplies the offscreen reflection and the stereo fallback. It depicts the first garden at seed 1930, so details in the reflection can differ in other layouts.
