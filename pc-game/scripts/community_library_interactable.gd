extends Node3D
class_name CommunityLibraryInteractable

@export var library_name := "East Harbour Community Library"
@export var stamina_recovery := 12.0
@export var visit_cooldown_seconds := 180.0

var _visit_available := true

func _ready() -> void:
	add_to_group("story_interactable")
	_build_reading_corner()

func _material(color: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.9
	return material

func _box(size: Vector3, at: Vector3, color: Color) -> void:
	var item := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = size
	item.mesh = mesh
	item.position = at
	item.material_override = _material(color)
	add_child(item)

func _build_reading_corner() -> void:
	# A quiet reading table, book stacks and a warm lamp inside the library.
	_box(Vector3(2.8, 0.16, 1.5), Vector3(0.0, 0.82, -1.45), Color(0.38, 0.24, 0.14))
	for x in [-1.0, 1.0]:
		for z in [-1.0, 1.0]:
			_box(Vector3(0.12, 0.78, 0.12), Vector3(x, 0.39, -1.45 + z * 0.48), Color(0.28, 0.18, 0.12))
	var book_colors: Array[Color] = [Color(0.62,0.18,0.14), Color(0.16,0.32,0.48), Color(0.72,0.55,0.2), Color(0.2,0.42,0.3)]
	for i in range(book_colors.size()):
		_box(Vector3(0.38, 0.12, 0.52), Vector3(-0.72 + float(i) * 0.43, 0.96, -1.45), book_colors[i])
	_box(Vector3(3.8, 1.7, 0.35), Vector3(-4.5, 0.85, -1.0), Color(0.38,0.25,0.16))
	for shelf_y in [0.35, 0.9, 1.45]:
		_box(Vector3(3.7, 0.08, 0.48), Vector3(-4.5, shelf_y, -0.72), Color(0.58,0.4,0.23))
	var sign := Label3D.new()
	sign.text = "COMMUNITY LIBRARY\nREAD · RELAX · LEARN"
	sign.position = Vector3(0.0, 2.35, -4.2)
	sign.font_size = 24
	sign.outline_size = 6
	sign.modulate = Color(0.95, 0.9, 0.72)
	add_child(sign)
	var lamp := OmniLight3D.new()
	lamp.position = Vector3(0.0, 2.3, -1.4)
	lamp.light_color = Color(1.0, 0.78, 0.5)
	lamp.light_energy = 0.35
	lamp.omni_range = 5.0
	add_child(lamp)

func interact() -> void:
	var player := get_tree().get_first_node_in_group("city_player")
	var progression := get_tree().get_first_node_in_group("world_progression")
	var hud := get_tree().get_first_node_in_group("game_hud")
	if not is_instance_valid(player) or not is_instance_valid(hud):
		return
	if not _visit_available:
		hud.call("show_message", "Enjoy the quiet reading room. You can take another short break soon.")
		return
	_visit_available = false
	var stamina := minf(100.0, float(player.get("sprint_stamina")) + stamina_recovery)
	player.set("sprint_stamina", stamina)
	if player.has_method("save_now"):
		player.call("save_now")
	if hud.has_method("set_stamina"):
		hud.call("set_stamina", stamina, false)
	if is_instance_valid(progression):
		progression.call("add_reputation", 1)
	hud.call("show_dialogue", library_name, "You spend a peaceful moment reading local stories and newspapers. A little break helps you feel refreshed.\n\nFree community visit · Stamina +%d" % int(stamina_recovery))
	await get_tree().create_timer(visit_cooldown_seconds).timeout
	_visit_available = true
