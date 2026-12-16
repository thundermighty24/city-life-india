extends Node

var upgrade_applied := false
var facade_detail_count := 0
var street_detail_count := 0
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
	upgrade_applied = facade_detail_count >= 50 and street_detail_count >= 28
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

func _upgrade_main_building_facades(city: Node3D) -> void:
	# Fine corner pilasters, roof cornices and base courses give the flat blocks
	# architectural depth while leaving their windows, collisions and entrances clear.
	for x in range(-72, 73, 24):
		for z in [-34, 34, 58]:
			var height := 9.0 + float(int(abs(x / 24.0)) % 3) * 3.0
			var face_z := float(z) - 8.10
			for side in [-1.0, 1.0]:
				_make_detail_box(city, "FacadePilaster_%d_%d_%d" % [x, z, int(side)], Vector3(0.22, height, 0.20), Vector3(float(x) + side * 7.35, height * 0.5, face_z), Color(0.82, 0.78, 0.67))
			_make_detail_box(city, "FacadeCornice_%d_%d" % [x, z], Vector3(15.5, 0.24, 0.32), Vector3(float(x), height - 0.06, face_z), Color(0.88, 0.83, 0.70))
			_make_detail_box(city, "FacadeBaseCourse_%d_%d" % [x, z], Vector3(15.1, 0.22, 0.26), Vector3(float(x), 0.25, face_z), Color(0.42, 0.45, 0.42))
			facade_detail_count += 4

func _upgrade_residential_facades(city: Node3D) -> void:
	for house in city.get_tree().get_nodes_in_group("residential_buildings"):
		if not house is Node3D:
			continue
		var home := house as Node3D
		_make_detail_box(home, "ResidentialRoofEdge", Vector3(12.7, 0.18, 0.18), Vector3(0.0, 4.48, 5.18), Color(0.84, 0.78, 0.65))
		_make_detail_box(home, "ResidentialEntryCanopy", Vector3(3.2, 0.16, 1.5), Vector3(0.0, 2.92, 5.62), Color(0.20, 0.30, 0.31))
		_make_detail_box(home, "ResidentialEntryStep", Vector3(2.8, 0.14, 0.72), Vector3(0.0, 0.12, 5.56), Color(0.56, 0.53, 0.46))
		facade_detail_count += 3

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
