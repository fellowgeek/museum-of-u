extends RefCounted
## Curated museum imports shared by the first draft and asset review.
const ASSETS: Array[Dictionary] = [
  {
    "id": "expressive_stone",
    "name": "Expressive Female Statue Aged Stone",
    "kind": "model",
    "runtime_path": "assets/models/museum/expressive_stone/expressive_stone.glb",
    "expected_height_m": 0.7
  },
  {
    "id": "guadeloupe_wood",
    "name": "Guadeloupe Woman Wood Statue",
    "kind": "model",
    "runtime_path": "assets/models/museum/guadeloupe_wood/guadeloupe_wood.glb",
    "expected_height_m": 1.3
  },
  {
    "id": "sad_woman",
    "name": "Sad woman statue",
    "kind": "model",
    "runtime_path": "assets/models/museum/sad_woman/sad_woman.glb",
    "expected_height_m": 1.8
  },
  {
    "id": "jungling",
    "name": "statue of Vs Jungling",
    "kind": "model",
    "runtime_path": "assets/models/museum/jungling/jungling.glb",
    "expected_height_m": 1.85
  },
  {
    "id": "tiki_stone",
    "name": "Tiki God Pineapple Top Statue Stone",
    "kind": "model",
    "runtime_path": "assets/models/museum/tiki_stone/tiki_stone.glb",
    "expected_height_m": 1.38
  },
  {
    "id": "salmacis",
    "name": "statue of Vs La Nymphe Salmacis",
    "kind": "model",
    "runtime_path": "assets/models/museum/salmacis/salmacis.glb",
    "expected_height_m": 1.28
  },
  {
    "id": "canova_naiad",
    "name": "Canova naiad statue",
    "kind": "model",
    "runtime_path": "assets/models/museum/canova_naiad/canova_naiad.glb",
    "expected_height_m": 0.78
  },
  {
    "id": "concrete_buddha",
    "name": "Buddha Concrete Statue",
    "kind": "model",
    "runtime_path": "assets/models/museum/concrete_buddha/concrete_buddha.glb",
    "expected_height_m": 1.3
  },
  {
    "id": "wooden_elephant",
    "name": "Carved Wooden Elephant",
    "kind": "model",
    "runtime_path": "assets/models/museum/wooden_elephant/wooden_elephant.glb",
    "expected_height_m": 0.86
  },
  {
    "id": "monstera_plant",
    "name": "Monstera plant",
    "kind": "model",
    "runtime_path": "assets/models/museum/monstera_plant/monstera_plant.glb",
    "expected_height_m": 1.5
  },
  {
    "id": "calathea_plant",
    "name": "Calathea plant",
    "kind": "model",
    "runtime_path": "assets/models/museum/calathea_plant/calathea_plant.glb",
    "expected_height_m": 1.1
  },
  {
    "id": "alba_ceramics",
    "name": "Alba Ceramic Sculptural Objects",
    "kind": "model",
    "runtime_path": "assets/models/museum/alba_ceramics/alba_ceramics.glb",
    "expected_height_m": 0.65
  },
  {
    "id": "taihu_stone",
    "name": "Taihu Stone Sculpture",
    "kind": "model",
    "runtime_path": "assets/models/museum/taihu_stone/taihu_stone.glb",
    "expected_height_m": 1.6
  },
  {
    "id": "female_bust",
    "name": "Female Bust Sculpture",
    "kind": "model",
    "runtime_path": "assets/models/museum/female_bust/female_bust.glb",
    "expected_height_m": 1.05
  },
  {
    "id": "seated_sculpture",
    "name": "Stone Seated Female Sculpture",
    "kind": "model",
    "runtime_path": "assets/models/museum/seated_sculpture/seated_sculpture.glb",
    "expected_height_m": 1.2
  },
  {
    "id": "bathing_goddess",
    "name": "Antique Bathing Goddess Statue White",
    "kind": "model",
    "runtime_path": "assets/models/museum/bathing_goddess/bathing_goddess.glb",
    "expected_height_m": 1.9
  },
  {
    "id": "venus_statue",
    "name": "Venus de Milo sculpture",
    "kind": "model",
    "runtime_path": "assets/models/museum/venus_statue/venus_statue.glb",
    "expected_height_m": 2.1
  },
  {
    "id": "horse_statue",
    "name": "Horse Statue 01",
    "kind": "model",
    "runtime_path": "assets/models/museum/horse_statue/horse_statue.glb",
    "expected_height_m": 1.8
  },
  {
    "id": "abstract_sculpture",
    "name": "Sculpture (Photoscanned)",
    "kind": "model",
    "runtime_path": "assets/models/museum/abstract_sculpture/abstract_sculpture.glb"
  },
  {
    "id": "bear_sculpture",
    "name": "Bear Sculpture (Photoscanned)",
    "kind": "model",
    "runtime_path": "assets/models/museum/bear_sculpture/bear_sculpture.glb"
  },
  {
    "id": "antique_ceramic_vase",
    "name": "Antique Ceramic Vase 01",
    "kind": "model",
    "runtime_path": "assets/models/museum/antique_ceramic_vase/antique_ceramic_vase.glb"
  },
  {
    "id": "ceramic_vase_02",
    "name": "Ceramic Vase 02",
    "kind": "model",
    "runtime_path": "assets/models/museum/ceramic_vase_02/ceramic_vase_02.glb"
  },
  {
    "id": "potted_plant_01",
    "name": "Potted Plant 01",
    "kind": "model",
    "runtime_path": "assets/models/museum/potted_plant_01/potted_plant_01.glb"
  },
  {
    "id": "potted_plant_04",
    "name": "Potted Plant 04",
    "kind": "model",
    "runtime_path": "assets/models/museum/potted_plant_04/potted_plant_04.glb"
  },
  {
    "id": "court_palm",
    "name": "Palm Tree Medium Dense",
    "kind": "model",
    "runtime_path": "assets/models/museum/court_palm/court_palm.glb"
  },
  {
    "id": "court_magnolia",
    "name": "Southern Magnolia",
    "kind": "model",
    "runtime_path": "assets/models/museum/court_magnolia/court_magnolia.glb"
  },
  {
    "id": "carved_bench",
    "name": "Painted Wooden Sofa",
    "kind": "model",
    "runtime_path": "assets/models/museum/carved_bench/carved_bench.glb"
  },
  {
    "id": "utility_ladder",
    "name": "Wooden Ladder",
    "kind": "model",
    "runtime_path": "assets/models/museum/utility_ladder/utility_ladder.glb"
  },
  {
    "id": "archive_box",
    "name": "Cardboard Box SQ01",
    "kind": "model",
    "runtime_path": "assets/models/museum/archive_box/archive_box.glb"
  },
  {
    "id": "watering_can",
    "name": "Watering Can Metal 01",
    "kind": "model",
    "runtime_path": "assets/models/museum/watering_can/watering_can.glb"
  },
  {
    "id": "Ground048",
    "name": "Ground 048",
    "kind": "material",
    "runtime_path": "assets/materials/museum/Ground048/material.tres"
  },
  {
    "id": "Concrete034",
    "name": "Concrete 034",
    "kind": "material",
    "runtime_path": "assets/materials/museum/Concrete034/material.tres"
  },
  {
    "id": "Marble012",
    "name": "Marble 012",
    "kind": "material",
    "runtime_path": "assets/materials/museum/Marble012/material.tres"
  },
  {
    "id": "PaintedPlaster017",
    "name": "Painted Plaster 017",
    "kind": "material",
    "runtime_path": "assets/materials/museum/PaintedPlaster017/material.tres"
  },
  {
    "id": "ceramic_vase_01",
    "name": "Ceramic Vase 01",
    "kind": "model",
    "runtime_path": "assets/models/museum/ceramic_vase_01/ceramic_vase_01.glb"
  },
  {
    "id": "garden_statue",
    "name": "Statue (Photoscanned)",
    "kind": "model",
    "runtime_path": "assets/models/museum/garden_statue/garden_statue.glb"
  },
  {
    "id": "kloofendal_48d_partly_cloudy_puresky",
    "name": "Kloofendal 48d Partly Cloudy (Pure Sky)",
    "kind": "sky",
    "runtime_path": "assets/textures/museum/partly_cloudy_2k.hdr"
  },
  {
    "id": "marble_bust_01",
    "name": "Marble Bust 01",
    "kind": "model",
    "runtime_path": "assets/models/museum/marble_bust_01/marble_bust_01.glb"
  },
  {
    "id": "planter_pot_clay",
    "name": "Planter Pot Clay",
    "kind": "model",
    "runtime_path": "assets/models/museum/planter_pot_clay/planter_pot_clay.glb"
  },
  {
    "id": "potted_plant_02",
    "name": "Potted Plant 02",
    "kind": "model",
    "runtime_path": "assets/models/museum/potted_plant_02/potted_plant_02.glb"
  },
  {
    "id": "archive_shelves",
    "name": "Steel Frame Shelves 01",
    "kind": "model",
    "runtime_path": "assets/models/museum/archive_shelves/archive_shelves.glb",
    "expected_height_m": 2.14
  },
  {
    "id": "drawer_cabinet",
    "name": "Drawer Cabinet",
    "kind": "model",
    "runtime_path": "assets/models/museum/drawer_cabinet/drawer_cabinet.glb",
    "expected_height_m": 1.88
  },
  {
    "id": "tool_cart",
    "name": "Tool Cart",
    "kind": "model",
    "runtime_path": "assets/models/museum/tool_cart/tool_cart.glb",
    "expected_height_m": 0.965
  },
  {
    "id": "storage_cart",
    "name": "Industrial Storage Cart",
    "kind": "model",
    "runtime_path": "assets/models/museum/storage_cart/storage_cart.glb",
    "expected_height_m": 1.377
  },
  {
    "id": "wooden_crate",
    "name": "Wooden Crate 01",
    "kind": "model",
    "runtime_path": "assets/models/museum/wooden_crate/wooden_crate.glb",
    "expected_height_m": 0.65
  },
  {
    "id": "preparation_table",
    "name": "Wooden Table 03",
    "kind": "model",
    "runtime_path": "assets/models/museum/preparation_table/preparation_table.glb",
    "expected_height_m": 0.95
  },
  {
    "id": "industrial_pendant",
    "name": "Hanging Industrial Lamp",
    "kind": "model",
    "runtime_path": "assets/models/museum/industrial_pendant/industrial_pendant.glb",
    "expected_height_m": 0.9
  },
  {
    "id": "industrial_wall_lamp",
    "name": "Industrial Wall Lamp",
    "kind": "model",
    "runtime_path": "assets/models/museum/industrial_wall_lamp/industrial_wall_lamp.glb",
    "expected_height_m": 0.55
  },
  {
    "id": "marina_bench",
    "name": "Marina Bench without Backrest",
    "kind": "model",
    "runtime_path": "assets/models/museum/marina_bench/marina_bench.glb",
    "expected_height_m": 0.520
  },
  {
    "id": "hardwood_park_bench",
    "name": "Park Bench",
    "kind": "model",
    "runtime_path": "assets/models/museum/hardwood_park_bench/hardwood_park_bench.glb",
    "expected_height_m": 0.8843
  },
  {
    "id": "sofa_03",
    "name": "Sofa 03",
    "kind": "model",
    "runtime_path": "assets/models/museum/sofa_03/sofa_03.glb",
    "expected_height_m": 0.93
  },
  {
    "id": "modern_arm_chair_01",
    "name": "Modern Arm Chair 01",
    "kind": "model",
    "runtime_path": "assets/models/museum/modern_arm_chair_01/modern_arm_chair_01.glb",
    "expected_height_m": 0.87
  },
  {
    "id": "vintage_video_camera",
    "name": "Vintage Video Camera",
    "kind": "model",
    "runtime_path": "assets/models/museum/vintage_video_camera/vintage_video_camera.glb",
    "expected_height_m": 0.31
  },
  {
    "id": "camera_01",
    "name": "Camera 01",
    "kind": "model",
    "runtime_path": "assets/models/museum/camera_01/camera_01.glb",
    "expected_height_m": 0.106
  },
  {
    "id": "industrial_wall_sconce",
    "name": "Industrial Wall Sconce",
    "kind": "model",
    "runtime_path": "assets/models/museum/industrial_wall_sconce/industrial_wall_sconce.glb",
    "expected_height_m": 0.37
  },
  {
    "id": "mantel_clock_01",
    "name": "Mantel Clock 01",
    "kind": "model",
    "runtime_path": "assets/models/museum/mantel_clock_01/mantel_clock_01.glb",
    "expected_height_m": 0.27
  }
]

## Bounds in the subject's local coordinates, also valid before entering the scene tree.
static func visual_bounds(node: Node3D) -> AABB:
	var result:=AABB()
	var first:=true
	for mesh: MeshInstance3D in node.find_children("*","MeshInstance3D",true,false):
		if mesh.mesh==null: continue
		var transform:=mesh.transform
		var parent:=mesh.get_parent()
		while parent!=node:
			if parent is Node3D: transform=parent.transform*transform
			parent=parent.get_parent()
		var bounds: AABB=transform*mesh.get_aabb()
		result=bounds if first else result.merge(bounds)
		first=false
	return result
