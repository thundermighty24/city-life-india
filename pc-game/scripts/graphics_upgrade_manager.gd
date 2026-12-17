extends Node

var upgrade_applied := false
var facade_detail_count := 0
var street_detail_count := 0
var building_trim_count := 0
var road_surface_count := 0
var pavement_surface_count := 0
var _detail_materials: Dictionary = {}

func _ready() -> void:
	call_deferred("_apply_upgrade")

func _apply_upgrade() -> void:
	if upgrade_applied:
		return
	var city := get_parent() as Node3D
	if not is_instance_valid(city):
		return
	_upgrade_environment(city)
	_upgrade_main_building_facades(city)
	_upgrade_residential_facades(city)
	_upgrade_street_details(city)
	_upgrade_road_and_pavement_surfaces(city)
	_upgrade_greenery_and_street_furniture(city)
	upgrade_applied = facade_detail_count >= 50 and street_detail_count >= 28 and building_trim_count >= 100 and road_surface_count >= 4 and pavement_surface_count >= 4 and greenery_count >= 8 and street_furniture_count >= 8
	if upgrade_applied:
		add_to_group("graphics_upgrade_ready")

func _make_detail_box(parent: Node3D, node_name: String, size: Vector3, at: Vector3, color: Color) -> MeshInstance3D:
	var detail := MeshInstance3D.new()
	detail.name = node_name
	var mesh := BoxMesh.new()
	mesh.size = size
	detail.mesh = mesh
	detail.position = at
	var material_key := color.to_html(true)
	var material := _detail_materials.get(material_key) as StandardMaterial3D
	if not is_instance_valid(material):
		material = StandardMaterial3D.new()
		material.albedo_color = color
		material.roughness = 0.76
		_detail_materials[material_key] = material
	detail.material_override = material
	detail.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	detail.add_to_group("graphics_upgrade_detail")
	if node_name.begins_with("StreetTreePlanter_") or node_name.begins_with("StreetBench") or node_name.begins_with("StreetBin"):
		detail.add_to_group("street_environment_prop_upgrade")
	parent.add_child(detail)
	return detail

func _upgrade_environment(city: Node3D) -> void:
	var world_environment := city.find_child("WorldEnvironment", true, false) as WorldEnvironment
	var sun := city.get_node_or_null("DirectionalLight3D") as DirectionalLight3D
	if is_instance_valid(world_environment) and is_instance_valid(world_environment.environment):
		var environment := world_environment.environment
		environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC
		environment.tonemap_exposure = 1.05
		environment.glow_enabled = true
		environment.glow_intensity = 0.18
		environment.glow_strength = 0.38
		environment.glow_bloom = 0.06
		environment.adjustment_enabled = true
		environment.adjustment_contrast = 1.045
		environment.adjustment_saturation = 1.06
	if is_instance_valid(sun):
		sun.shadow_enabled = true
		sun.directional_shadow_max_distance = 120.0
		sun.shadow_bias = 0.035
		sun.shadow_normal_bias = 1.35

var greenery_count := 0
var street_furniture_count := 0

func _make_detail_shape(parent: Node3D, node_name: String, mesh: Mesh, at: Vector3, color: Color) -> MeshInstance3D:
	var detail := MeshInstance3D.new()
	detail.name = node_name
	detail.mesh = mesh
	detail.position = at
	var material_key := color.to_html(true)
	var material := _detail_materials.get(material_key) as StandardMaterial3D
	if not is_instance_valid(material):
		material = StandardMaterial3D.new()
		material.albedo_color = color
		material.roughness = 0.84
		_detail_materials[material_key] = material
	detail.material_override = material
	detail.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	detail.add_to_group("graphics_upgrade_detail")
	detail.add_to_group("street_environment_prop_upgrade")
	parent.add_child(detail)
	return detail

func _upgrade_greenery_and_street_furniture(city: Node3D) -> void:
	# Low-poly tropical shade trees in raised planters soften the hard street grid.
	# They sit in the building-side verge, clear of the road, crossings and utility poles.
	var tree_positions: Array[Vector2] = [
		Vector2(-66.0, 20.5), Vector2(-18.0, 20.5), Vector2(18.0, 20.5), Vector2(66.0, 20.5),
		Vector2(-66.0, -20.5), Vector2(-18.0, -20.5), Vector2(18.0, -20.5), Vector2(66.0, -20.5)
	]
	for index in range(tree_positions.size()):
		var tree_at: Vector2 = tree_positions[index]
		var suffix := "%02d" % index
		_make_detail_box(city, "StreetTreePlanter_" + suffix, Vector3(2.8, 0.42, 2.0), Vector3(tree_at.x, 0.22, tree_at.y), Color(0.34, 0.32, 0.27))
		var trunk_mesh := CylinderMesh.new()
		trunk_mesh.top_radius = 0.18
		trunk_mesh.bottom_radius = 0.27
		trunk_mesh.height = 2.9
		_make_detail_shape(city, "StreetTreeTrunk_" + suffix, trunk_mesh, Vector3(tree_at.x, 1.85, tree_at.y), Color(0.30, 0.19, 0.12))
		var crown_mesh := SphereMesh.new()
		crown_mesh.radius = 1.22
		crown_mesh.height = 2.2
		_make_detail_shape(city, "StreetTreeCrown_" + suffix, crown_mesh, Vector3(tree_at.x, 3.65, tree_at.y), Color(0.16, 0.34, 0.19))
		var crown_left := SphereMesh.new()
		crown_left.radius = 0.78
		crown_left.height = 1.45
		_make_detail_shape(city, "StreetTreeCrownLeft_" + suffix, crown_left, Vector3(tree_at.x - 0.72, 3.35, tree_at.y - 0.12), Color(0.20, 0.40, 0.22))
		var crown_right := SphereMesh.new()
		crown_right.radius = 0.78
		crown_right.height = 1.45
		_make_detail_shape(city, "StreetTreeCrownRight_" + suffix, crown_right, Vector3(tree_at.x + 0.72, 3.35, tree_at.y + 0.12), Color(0.13, 0.29, 0.17))
		greenery_count += 1

	# Four durable public benches create believable waiting/rest points on the
	# wide pedestrian verges without blocking the existing bus shelter or crossings.
	for index in range(4):
		var bench_x := -48.0 if index % 2 == 0 else 48.0
		var bench_z := 18.0 if index < 2 else -18.0
		var suffix := "%02d" % index
		_make_detail_box(city, "StreetBenchSeat_" + suffix, Vector3(2.0, 0.14, 0.58), Vector3(bench_x, 0.58, bench_z), Color(0.42, 0.25, 0.14))
		_make_detail_box(city, "StreetBenchBack_" + suffix, Vector3(2.0, 0.72, 0.14), Vector3(bench_x, 0.98, bench_z + 0.22), Color(0.36, 0.21, 0.13))
		for leg_side in [-1.0, 1.0]:
			_make_detail_box(city, "StreetBenchLeg_%s_%d" % [suffix, int(leg_side)], Vector3(0.13, 0.55, 0.14), Vector3(bench_x + leg_side * 0.78, 0.28, bench_z), Color(0.12, 0.16, 0.16))
		street_furniture_count += 1

	# Covered municipal waste bins add small-scale street life. Their compact
	# footprints keep them on the building-side verge, away from pedestrian paths.
	for index in range(4):
		var bin_x := -84.0 if index % 2 == 0 else 84.0
		var bin_z := 16.0 if index < 2 else -16.0
		var suffix := "%02d" % index
		_make_detail_box(city, "StreetBinBody_" + suffix, Vector3(0.62, 0.92, 0.62), Vector3(bin_x, 0.50, bin_z), Color(0.16, 0.31, 0.25))
		_make_detail_box(city, "StreetBinLid_" + suffix, Vector3(0.72, 0.12, 0.72), Vector3(bin_x, 1.02, bin_z), Color(0.11, 0.20, 0.18))
		_make_detail_box(city, "StreetBinLabel_" + suffix, Vector3(0.32, 0.20, 0.025), Vector3(bin_x, 0.62, bin_z - 0.325), Color(0.86, 0.78, 0.50))
		street_furniture_count += 1

	# Short safety bollards define the edges of the busy bus-stop waiting area.
	for index in range(6):
		var bollard_x := 29.0 + float(index) * 2.8
		var bollard_mesh := CylinderMesh.new()
		bollard_mesh.top_radius = 0.11
		bollard_mesh.bottom_radius = 0.14
		bollard_mesh.height = 0.82
		_make_detail_shape(city, "BusStopSafetyBollard_%02d" % index, bollard_mesh, Vector3(bollard_x, 0.41, 14.4), Color(0.20, 0.24, 0.23))
		street_furniture_count += 1

func _upgrade_main_building_facades(city: Node3D) -> void:
	# Cornices and piers define each block, while window sills and lintels
	# create a layered facade without changing the original building collision.
	for x in range(-72, 73, 24):
		for z in [-34, 34, 58]:
			var height := 9.0 + float(int(abs(x / 24.0)) % 3) * 3.0
			var face_z := float(z) - 8.10
			var levels := int(height / 2.4)
			for side in [-1.0, 1.0]:
				_make_detail_box(city, "FacadePilaster_%d_%d_%d" % [x, z, int(side)], Vector3(0.22, height, 0.20), Vector3(float(x) + side * 7.35, height * 0.5, face_z), Color(0.82, 0.78, 0.67))
			_make_detail_box(city, "FacadeCornice_%d_%d" % [x, z], Vector3(15.5, 0.24, 0.32), Vector3(float(x), height - 0.06, face_z), Color(0.88, 0.83, 0.70))
			_make_detail_box(city, "FacadeBaseCourse_%d_%d" % [x, z], Vector3(15.1, 0.22, 0.26), Vector3(float(x), 0.25, face_z), Color(0.42, 0.45, 0.42))
			facade_detail_count += 4
			for level in range(levels):
				var window_y := 1.6 + float(level) * 2.4
				for col in range(3):
					var window_x := float(x) - 4.5 + float(col) * 4.5
					# Detail the active street-facing elevation. The rear elevations
					# retain the original surfaces to avoid doubling static trim meshes.
					for face_side in [-1.0]:
						var face_offset: float = 8.22 * float(face_side)
						var side_label := "Front"
						_make_detail_box(city, "WindowSill_%s_%d_%d_%d" % [side_label, x, z, level * 3 + col], Vector3(1.88, 0.075, 0.22), Vector3(window_x, window_y - 0.60, float(z) + face_offset), Color(0.83, 0.79, 0.69))
						_make_detail_box(city, "WindowLintel_%s_%d_%d_%d" % [side_label, x, z, level * 3 + col], Vector3(1.88, 0.075, 0.22), Vector3(window_x, window_y + 0.60, float(z) + face_offset), Color(0.91, 0.86, 0.75))
						building_trim_count += 2
					# Fine floor bands and small balcony under-edges add a stronger
					# architectural rhythm without covering the glass or shop signs.
				if level > 0:
					_make_detail_box(city, "FacadeFloorBand_%d_%d_%d" % [x, z, level], Vector3(14.7, 0.075, 0.18), Vector3(float(x), window_y - 1.05, face_z - 0.12), Color(0.74, 0.70, 0.61))
					building_trim_count += 1

func _upgrade_residential_facades(city: Node3D) -> void:
	for house in city.get_tree().get_nodes_in_group("residential_buildings"):
		if not house is Node3D:
			continue
		var home := house as Node3D
		_make_detail_box(home, "ResidentialRoofEdge", Vector3(12.7, 0.18, 0.18), Vector3(0.0, 4.48, 5.18), Color(0.84, 0.78, 0.65))
		_make_detail_box(home, "ResidentialEntryCanopy", Vector3(3.2, 0.16, 1.5), Vector3(0.0, 2.92, 5.62), Color(0.20, 0.30, 0.31))
		_make_detail_box(home, "ResidentialEntryStep", Vector3(2.8, 0.14, 0.72), Vector3(0.0, 0.12, 5.56), Color(0.56, 0.53, 0.46))
		facade_detail_count += 3

func _make_procedural_surface(parent: Node3D, node_name: String, surface_size: Vector2, at: Vector3, base_tone: Color, roughness_factor: float) -> MeshInstance3D:
	var surface := MeshInstance3D.new()
	surface.name = node_name
	var mesh := PlaneMesh.new()
	mesh.size = surface_size
	surface.mesh = mesh
	var shader := Shader.new()
	shader.code = """
shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;
uniform vec3 base_tone = vec3(0.12, 0.14, 0.15);
uniform float roughness_factor = 0.9;
uniform float wetness_amount = 0.0;
varying vec3 world_position;
float hash21(vec2 p) {
	p = fract(p * vec2(123.34, 345.45));
	p += dot(p, p + 34.345);
	return fract(p.x * p.y);
}
void vertex() {
	world_position = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}
void fragment() {
	vec2 p = world_position.xz;
	float broad = hash21(floor(p * 0.42)) - 0.5;
	float grain = hash21(floor(p * 3.8)) - 0.5;
	float fine_grain = hash21(floor(p * 22.0)) - 0.5;
	float variation = broad * 0.075 + grain * 0.095 + fine_grain * 0.12;
	vec3 dry_surface = max(base_tone + vec3(variation), vec3(0.0));
	ALBEDO = dry_surface * mix(1.0, 0.72, wetness_amount);
	ROUGHNESS = mix(clamp(roughness_factor + fine_grain * 0.035, 0.0, 1.0), 0.16, wetness_amount);
	METALLIC = mix(0.0, 0.18, wetness_amount);
	SPECULAR = mix(0.5, 0.92, wetness_amount);
}
"""
	var material := ShaderMaterial.new()
	material.shader = shader
	material.set_shader_parameter("base_tone", base_tone)
	material.set_shader_parameter("roughness_factor", roughness_factor)
	material.set_shader_parameter("wetness_amount", 0.0)
	surface.material_override = material
	surface.add_to_group("weather_response_surface")
	surface.position = at
	surface.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	surface.add_to_group("environment_surface_upgrade")
	parent.add_child(surface)
	return surface

func _upgrade_road_and_pavement_surfaces(city: Node3D) -> void:
	# Subtle world-space aggregate gives the broad asphalt and concrete planes
	# a material texture without relying on external downloads or large assets.
	_make_procedural_surface(city, "MarinaRoad_Asphalt_EastWest", Vector2(180.0, 15.0), Vector3(0.0, 0.064, 0.0), Color(0.105, 0.12, 0.13), 0.94)
	_make_procedural_surface(city, "MarinaRoad_Asphalt_NorthSouth", Vector2(15.0, 180.0), Vector3(0.0, 0.066, 0.0), Color(0.105, 0.12, 0.13), 0.94)
	road_surface_count += 2
	_make_procedural_surface(city, "EastHarbourRoad_Asphalt_EastWest", Vector2(44.0, 10.0), Vector3(94.0, 0.092, 82.0), Color(0.105, 0.12, 0.13), 0.94)
	_make_procedural_surface(city, "EastHarbourRoad_Asphalt_NorthSouth", Vector2(10.0, 48.0), Vector3(99.0, 0.092, 88.0), Color(0.105, 0.12, 0.13), 0.94)
	road_surface_count += 2

	var concrete_tone := Color(0.43, 0.42, 0.38)
	for side in [-1.0, 1.0]:
		_make_procedural_surface(city, "MarinaPavement_EastWest_%d" % int(side), Vector2(180.0, 2.4), Vector3(0.0, 0.172, side * 9.6), concrete_tone, 0.98)
		_make_procedural_surface(city, "MarinaPavement_NorthSouth_%d" % int(side), Vector2(2.4, 180.0), Vector3(side * 9.6, 0.172, 0.0), concrete_tone, 0.98)
		pavement_surface_count += 2
		# Expansion joints at regular slab intervals make the footpath read as
		# individual poured-concrete sections, not one uninterrupted flat strip.
		for x in range(-84, 85, 6):
			_make_detail_box(city, "PavementJointX_%d_%d" % [x, int(side)], Vector3(0.025, 0.012, 2.25), Vector3(float(x), 0.181, side * 9.6), Color(0.31, 0.31, 0.29))
			street_detail_count += 1
		for z in range(-84, 85, 6):
			_make_detail_box(city, "PavementJointZ_%d_%d" % [z, int(side)], Vector3(2.25, 0.012, 0.025), Vector3(side * 9.6, 0.181, float(z)), Color(0.31, 0.31, 0.29))
			street_detail_count += 1

	# A handful of repaired asphalt patches add believable maintenance variation
	# while staying clear of the painted lane dashes and pedestrian crossings.
	for patch in range(8):
		var patch_x := -66.0 + float(patch) * 18.0
		var patch_z := 5.15 if patch % 2 == 0 else -5.15
		_make_detail_box(city, "AsphaltRepairPatch_%02d" % patch, Vector3(4.8, 0.012, 0.92), Vector3(patch_x, 0.073, patch_z), Color(0.085, 0.095, 0.102))
		street_detail_count += 1

func _upgrade_street_details(city: Node3D) -> void:
	# Drain grates, reflective lane studs and tactile crossing pads make the road
	# read like a finished public street rather than a bare grey plane.
	for x in range(-72, 73, 24):
		for side in [-1.0, 1.0]:
			_make_detail_box(city, "KerbDrain_%d_%d" % [x, int(side)], Vector3(1.45, 0.035, 0.30), Vector3(float(x), 0.19, side * 8.55), Color(0.12, 0.16, 0.17))
			_make_detail_box(city, "DrainSlotA_%d_%d" % [x, int(side)], Vector3(0.06, 0.018, 0.22), Vector3(float(x) - 0.38, 0.215, side * 8.55), Color(0.52, 0.56, 0.53))
			_make_detail_box(city, "DrainSlotB_%d_%d" % [x, int(side)], Vector3(0.06, 0.018, 0.22), Vector3(float(x), 0.215, side * 8.55), Color(0.52, 0.56, 0.53))
			_make_detail_box(city, "DrainSlotC_%d_%d" % [x, int(side)], Vector3(0.06, 0.018, 0.22), Vector3(float(x) + 0.38, 0.215, side * 8.55), Color(0.52, 0.56, 0.53))
			street_detail_count += 4
	for x in range(-80, 81, 8):
		_make_detail_box(city, "RoadReflector_%d" % x, Vector3(0.22, 0.035, 0.11), Vector3(float(x), 0.105, 0.0), Color(0.88, 0.78, 0.48))
		street_detail_count += 1
	for side in [-1.0, 1.0]:
		for z in [-13.0, 13.0]:
			_make_detail_box(city, "CrossingTactile_%d_%d" % [int(side), int(z)], Vector3(3.2, 0.055, 0.62), Vector3(side * 13.0, 0.14, z), Color(0.72, 0.55, 0.25))
			street_detail_count += 1
