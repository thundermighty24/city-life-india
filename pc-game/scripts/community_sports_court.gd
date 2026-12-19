extends Node3D

@export var session_cooldown: float = 180.0

var cooldown_timer: Timer

func _ready() -> void:
	add_to_group("story_interactable")
	cooldown_timer = Timer.new()
	cooldown_timer.name = "SportsSessionCooldown"
	cooldown_timer.one_shot = true
	cooldown_timer.wait_time = session_cooldown
	add_child(cooldown_timer)
	_build_court()

func _material(color: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.9
	return material

func _box(size: Vector3, at: Vector3, color: Color) -> MeshInstance3D:
	var item := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = size
	item.mesh = mesh
	item.position = at
	item.material_override = _material(color)
	add_child(item)
	return item

func _build_court() -> void:
	# A compact, open-air multi-use court with painted boundaries and two hoops.
	_box(Vector3(18.0, 0.12, 12.0), Vector3(0.0, 0.02, 0.0), Color(0.18, 0.34, 0.31))
	_box(Vector3(17.2, 0.035, 0.08), Vector3(0.0, 0.105, -5.2), Color(0.92, 0.88, 0.72))
	_box(Vector3(17.2, 0.035, 0.08), Vector3(0.0, 0.105, 5.2), Color(0.92, 0.88, 0.72))
	_box(Vector3(0.08, 0.035, 10.4), Vector3(-8.55, 0.105, 0.0), Color(0.92, 0.88, 0.72))
	_box(Vector3(0.08, 0.035, 10.4), Vector3(8.55, 0.105, 0.0), Color(0.92, 0.88, 0.72))
	_box(Vector3(0.08, 0.035, 10.4), Vector3(0.0, 0.105, 0.0), Color(0.92, 0.88, 0.72))
	for side in [-1.0, 1.0]:
		var hoop_x: float = side * 7.3
		_box(Vector3(0.16, 3.0, 0.16), Vector3(hoop_x, 1.6, 0.0), Color(0.28, 0.25, 0.2))
		_box(Vector3(0.12, 0.12, 1.2), Vector3(hoop_x - side * 0.48, 3.05, 0.0), Color(0.82, 0.84, 0.8))
		_box(Vector3(0.08, 0.65, 0.08), Vector3(hoop_x - side * 0.95, 2.72, 0.0), Color(0.86, 0.42, 0.12))
	var ball := MeshInstance3D.new()
	var ball_mesh := SphereMesh.new()
	ball_mesh.radius = 0.28
	ball_mesh.height = 0.56
	ball.mesh = ball_mesh
	ball.position = Vector3(1.6, 0.42, 1.0)
	ball.material_override = _material(Color(0.9, 0.38, 0.12))
	add_child(ball)
	var sign := Label3D.new()
	sign.text = "MARINA COMMUNITY\nSPORTS COURT"
	sign.position = Vector3(0.0, 3.0, -6.2)
	sign.font_size = 27
	sign.outline_size = 7
	sign.modulate = Color(1.0, 0.91, 0.69)
	add_child(sign)

func interact() -> void:
	var player := get_tree().get_first_node_in_group("city_player")
	var progression := get_tree().get_first_node_in_group("world_progression")
	var hud := get_tree().get_first_node_in_group("game_hud")
	if not is_instance_valid(player) or not is_instance_valid(progression):
		return
	if cooldown_timer.time_left > 0.0:
		if is_instance_valid(hud):
			hud.call("show_message", "You have already played a session. Take a breather and return in a little while.")
		return
	var stamina := minf(100.0, float(player.get("sprint_stamina")) + 25.0)
	player.set("sprint_stamina", stamina)
	progression.call("add_reputation", 2)
	for npc_id in ["asha_marina", "manu_east_harbour", "fathima_old_town"]:
		progression.call("remember_npc", npc_id, 1)
	cooldown_timer.start()
	if is_instance_valid(hud):
		hud.call("set_stamina", stamina, false)
		hud.call("show_message", "Community sports session complete! You enjoyed a friendly game, restored stamina and met more neighbours. Public court access is free.")
