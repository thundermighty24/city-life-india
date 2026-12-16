extends Node3D
class_name MarinaBeachCleanup

@export var cleanup_name := "Marina Beach Cleanup"
@export var cooldown_seconds := 300.0
@export var stamina_cost := 5.0

var _cleanup_available := true
var _litter_nodes: Array[MeshInstance3D] = []

func _ready() -> void:
	add_to_group("story_interactable")
	_build_cleanup_area()

func _material(color: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.96
	return material

func _build_cleanup_area() -> void:
	# Small, visible litter props beside a marked public beach-care point.
	var marker := MeshInstance3D.new()
	var marker_mesh := CylinderMesh.new()
	marker_mesh.top_radius = 2.3
	marker_mesh.bottom_radius = 2.3
	marker_mesh.height = 0.08
	marker.mesh = marker_mesh
	marker.position = Vector3(0.0, 0.04, 0.0)
	marker.material_override = _material(Color(0.72, 0.66, 0.46))
	add_child(marker)
	for i in range(5):
		var litter := MeshInstance3D.new()
		var litter_mesh := BoxMesh.new()
		litter_mesh.size = Vector3(0.28, 0.08, 0.18)
		litter.mesh = litter_mesh
		litter.position = Vector3(-1.4 + float(i) * 0.7, 0.13, [-0.7,0.4,0.8,-0.3,0.2][i])
		litter.rotation.y = float(i) * 0.7
		litter.material_override = _material([Color(0.68,0.62,0.5), Color(0.18,0.42,0.62), Color(0.72,0.72,0.68)][i % 3])
		add_child(litter)
		_litter_nodes.append(litter)
	var bin := MeshInstance3D.new()
	var bin_mesh := CylinderMesh.new()
	bin_mesh.top_radius = 0.32
	bin_mesh.bottom_radius = 0.25
	bin_mesh.height = 0.85
	bin.mesh = bin_mesh
	bin.position = Vector3(2.8, 0.43, -0.6)
	bin.material_override = _material(Color(0.16, 0.38, 0.25))
	add_child(bin)
	var sign := Label3D.new()
	sign.text = "KEEP MARINA CLEAN\nCOMMUNITY BEACH CARE"
	sign.position = Vector3(0.0, 2.2, -2.0)
	sign.font_size = 24
	sign.outline_size = 6
	sign.modulate = Color(0.96, 0.94, 0.78)
	add_child(sign)

func interact() -> void:
	var player := get_tree().get_first_node_in_group("city_player")
	var progression := get_tree().get_first_node_in_group("world_progression")
	var hud := get_tree().get_first_node_in_group("game_hud")
	if not is_instance_valid(player) or not is_instance_valid(hud):
		return
	if not _cleanup_available:
		hud.call("show_message", "The next beach-care round will be ready in a few minutes.")
		return
	_cleanup_available = false
	for litter in _litter_nodes:
		if is_instance_valid(litter):
			litter.visible = false
	var stamina := maxf(0.0, float(player.get("sprint_stamina")) - stamina_cost)
	player.set("sprint_stamina", stamina)
	if player.has_method("save_now"):
		player.call("save_now")
	if hud.has_method("set_stamina"):
		hud.call("set_stamina", stamina, false)
	if is_instance_valid(progression):
		progression.call("add_reputation", 3)
		progression.call("remember_npc", "asha_marina", 1)
	hud.call("show_dialogue", cleanup_name, "You collect the litter and leave the shoreline cleaner for everyone. Small acts of care make Marina a better place.\n\nBeach cleaned · Reputation +3")
	await get_tree().create_timer(cooldown_seconds).timeout
	for litter in _litter_nodes:
		if is_instance_valid(litter):
			litter.visible = true
	_cleanup_available = true
