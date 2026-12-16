extends Node3D

@export var property_id: String = "marina_room"
@export var property_name: String = "Marina Quarter Starter Apartment"
@export var home_center: Vector3 = Vector3.ZERO

const PALETTES: Array[Dictionary] = [
	{"wall": Color(0.72, 0.78, 0.75), "furniture": Color(0.12, 0.38, 0.43), "wood": Color(0.48, 0.34, 0.23), "floor": Color(0.42, 0.39, 0.32)},
	{"wall": Color(0.82, 0.72, 0.57), "furniture": Color(0.55, 0.25, 0.15), "wood": Color(0.30, 0.18, 0.11), "floor": Color(0.48, 0.34, 0.22)},
	{"wall": Color(0.67, 0.71, 0.75), "furniture": Color(0.22, 0.27, 0.34), "wood": Color(0.34, 0.38, 0.41), "floor": Color(0.34, 0.37, 0.40)}
]

func _ready() -> void:
	add_to_group("story_interactable")
	var progression := get_tree().get_first_node_in_group("world_progression")
	if is_instance_valid(progression) and progression.has_method("get_home_theme"):
		call_deferred("apply_theme", int(progression.call("get_home_theme", property_id)))

func interact() -> void:
	var progression := get_tree().get_first_node_in_group("world_progression")
	if not is_instance_valid(progression) or not progression.call("owns_property", property_id):
		var locked_hud := get_tree().get_first_node_in_group("game_hud")
		if is_instance_valid(locked_hud):
			locked_hud.show_message("Purchase this home before customising it.")
		return
	var hud := get_tree().get_first_node_in_group("game_hud")
	if is_instance_valid(hud) and hud.has_method("open_home_customizer"):
		hud.call("open_home_customizer", self)

func apply_theme(theme_id: int) -> void:
	var chosen := clampi(theme_id, 0, PALETTES.size() - 1)
	var palette: Dictionary = PALETTES[chosen]
	var progression := get_tree().get_first_node_in_group("world_progression")
	if is_instance_valid(progression):
		progression.call("set_home_theme", property_id, chosen)
	for node in get_tree().get_nodes_in_group("home_style_mesh"):
		if not node is MeshInstance3D:
			continue
		var mesh_node := node as MeshInstance3D
		if mesh_node.global_position.distance_to(home_center) > 8.5:
			continue
		var material := StandardMaterial3D.new()
		var node_name := mesh_node.name.to_lower()
		if "floor" in node_name:
			material.albedo_color = palette.floor
		elif "wall" in node_name or "roof" in node_name:
			material.albedo_color = palette.wall
		elif "wood" in node_name or "wardrobe" in node_name or "table" in node_name:
			material.albedo_color = palette.wood
		else:
			material.albedo_color = palette.furniture
		material.roughness = 0.88
		mesh_node.material_override = material


func set_as_home() -> void:
	var progression := get_tree().get_first_node_in_group("world_progression")
	if not is_instance_valid(progression) or not progression.call("owns_property", property_id):
		return
	var spawn := home_center + Vector3(0.0, 0.95, 3.7)
	progression.call("set_current_home", property_id, spawn)
	var hud := get_tree().get_first_node_in_group("game_hud")
	if is_instance_valid(hud):
		hud.show_message("%s is now your saved home starting location." % property_name)
