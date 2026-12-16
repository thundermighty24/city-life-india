extends Node3D
class_name MarinaCommunityGarden

@export var garden_name := "Marina Community Garden"
@export var activity_cooldown_seconds := 240.0
@export var stamina_recovery := 8.0

var _activity_available := true

func _ready() -> void:
	add_to_group("story_interactable")
	_build_garden()

func _material(color: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.94
	return material

func _box(size: Vector3, at: Vector3, color: Color) -> void:
	var item := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = size
	item.mesh = mesh
	item.position = at
	item.material_override = _material(color)
	add_child(item)

func _build_garden() -> void:
	# Four raised planting beds with varied crops and a shared seating corner.
	_box(Vector3(13.0, 0.08, 10.0), Vector3(0.0, 0.04, 0.0), Color(0.28, 0.43, 0.25))
	for bed_x in [-3.6, 3.6]:
		for bed_z in [-2.0, 2.0]:
			_box(Vector3(3.1, 0.42, 2.0), Vector3(bed_x, 0.28, bed_z), Color(0.42, 0.27, 0.15))
			_box(Vector3(2.75, 0.12, 1.65), Vector3(bed_x, 0.54, bed_z), Color(0.28, 0.19, 0.12))
			for plant_x in [-0.8, 0.0, 0.8]:
				var stem := MeshInstance3D.new()
				var stem_mesh := CylinderMesh.new()
				stem_mesh.top_radius = 0.035
				stem_mesh.bottom_radius = 0.055
				stem_mesh.height = 0.58
				stem.mesh = stem_mesh
				stem.position = Vector3(bed_x + plant_x, 0.88, bed_z)
				stem.material_override = _material(Color(0.18, 0.38, 0.17))
				add_child(stem)
				var leaf := MeshInstance3D.new()
				var leaf_mesh := SphereMesh.new()
				leaf_mesh.radius = 0.22
				leaf_mesh.height = 0.32
				leaf.mesh = leaf_mesh
				leaf.scale = Vector3(1.0, 0.65, 1.35)
				leaf.position = Vector3(bed_x + plant_x, 1.18, bed_z)
				leaf.material_override = _material(Color(0.25, 0.52, 0.2))
				add_child(leaf)
	_box(Vector3(2.8, 0.16, 0.55), Vector3(0.0, 0.58, 4.0), Color(0.38, 0.24, 0.14))
	for leg_x in [-1.1, 1.1]:
		_box(Vector3(0.14, 0.58, 0.14), Vector3(leg_x, 0.29, 4.0), Color(0.27, 0.18, 0.12))
	var sign := Label3D.new()
	sign.text = "MARINA COMMUNITY GARDEN\nGROW TOGETHER"
	sign.position = Vector3(0.0, 2.6, -4.4)
	sign.font_size = 25
	sign.outline_size = 6
	sign.modulate = Color(0.94, 1.0, 0.82)
	add_child(sign)
	var lamp := OmniLight3D.new()
	lamp.position = Vector3(0.0, 2.5, 0.0)
	lamp.light_color = Color(1.0, 0.78, 0.48)
	lamp.light_energy = 0.28
	lamp.omni_range = 6.0
	add_child(lamp)

func interact() -> void:
	var player := get_tree().get_first_node_in_group("city_player")
	var progression := get_tree().get_first_node_in_group("world_progression")
	var hud := get_tree().get_first_node_in_group("game_hud")
	if not is_instance_valid(player) or not is_instance_valid(hud):
		return
	if not _activity_available:
		hud.call("show_message", "The garden is resting between care sessions. Come back in a little while.")
		return
	_activity_available = false
	var stamina := minf(100.0, float(player.get("sprint_stamina")) + stamina_recovery)
	player.set("sprint_stamina", stamina)
	if player.has_method("save_now"):
		player.call("save_now")
	if hud.has_method("set_stamina"):
		hud.call("set_stamina", stamina, false)
	if is_instance_valid(progression):
		progression.call("add_reputation", 1)
	hud.call("show_dialogue", garden_name, "You water the vegetable beds and tidy the shared garden. Neighbours keep this little green space thriving together.\n\nFree community activity · Stamina +%d · Reputation +1" % int(stamina_recovery))
	await get_tree().create_timer(activity_cooldown_seconds).timeout
	_activity_available = true
