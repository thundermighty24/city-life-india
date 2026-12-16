extends Node3D

@export var event_id: String = "marina_seaside_family_picnic"
@export var picnic_cost: int = 160

func _ready() -> void:
	add_to_group("story_interactable")
	_build_picnic_spot()

func _material(color: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.92
	return material

func _box(size: Vector3, at: Vector3, color: Color) -> void:
	var item := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = size
	item.mesh = mesh
	item.position = at
	item.material_override = _material(color)
	add_child(item)

func _build_picnic_spot() -> void:
	# A relaxed coastal park corner with a picnic cloth, basket and shaded bench.
	_box(Vector3(5.2, 0.08, 4.0), Vector3(0.0, 0.05, 0.0), Color(0.32, 0.48, 0.31))
	_box(Vector3(2.2, 0.06, 1.65), Vector3(0.0, 0.12, 0.15), Color(0.78, 0.62, 0.36))
	for x in [-0.72, -0.24, 0.24, 0.72]:
		_box(Vector3(0.12, 0.025, 1.65), Vector3(x, 0.16, 0.15), Color(0.76, 0.28, 0.18))
	_box(Vector3(1.8, 0.16, 0.42), Vector3(0.0, 0.62, -1.45), Color(0.42, 0.25, 0.14))
	for x in [-0.72, 0.72]:
		_box(Vector3(0.14, 0.62, 0.14), Vector3(x, 0.31, -1.45), Color(0.30, 0.19, 0.12))
	_box(Vector3(0.55, 0.42, 0.48), Vector3(0.82, 0.38, 0.38), Color(0.55, 0.31, 0.15))
	var sign := Label3D.new()
	sign.text = "MARINA SEASIDE\nFAMILY PICNIC"
	sign.position = Vector3(0.0, 2.1, -1.95)
	sign.font_size = 25
	sign.outline_size = 6
	sign.modulate = Color(1.0, 0.91, 0.69)
	add_child(sign)
	var lamp := OmniLight3D.new()
	lamp.position = Vector3(0.0, 2.0, 0.0)
	lamp.light_color = Color(1.0, 0.72, 0.44)
	lamp.light_energy = 0.45
	lamp.omni_range = 6.0
	add_child(lamp)

func interact() -> void:
	var player := get_tree().get_first_node_in_group("city_player")
	var progression := get_tree().get_first_node_in_group("world_progression")
	var hud := get_tree().get_first_node_in_group("game_hud")
	if not is_instance_valid(player) or not is_instance_valid(progression):
		return
	if progression.call("get_world_flag", "marina_picnic_completed", false):
		if is_instance_valid(hud):
			hud.call("show_message", "The family picnic is already part of your favourite Marina memories. Come back and enjoy the sea breeze anytime.")
		return
	var balance := int(player.get("cash_balance"))
	if balance < picnic_cost:
		if is_instance_valid(hud):
			hud.call("show_message", "The family picnic costs ₹%d. Your wallet has ₹%d." % [picnic_cost, balance])
		return
	player.set("cash_balance", balance - picnic_cost)
	if player.has_method("save_now"):
		player.call("save_now")
	progression.call("set_world_flag", "marina_picnic_completed", true)
	progression.call("record_city_event", event_id)
	progression.call("add_reputation", 10)
	for npc_id in ["asha_marina", "manu_east_harbour", "fathima_old_town", "anitha_kadal_cafe"]:
		progression.call("remember_npc", npc_id, 4)
	var stamina := minf(100.0, float(player.get("sprint_stamina")) + 20.0)
	player.set("sprint_stamina", stamina)
	if is_instance_valid(hud):
		hud.call("set_stamina", stamina, false)
		hud.call("show_dialogue", "Marina Family Picnic", "A lovely afternoon by the sea! You shared snacks, stories and a little time away from the busy streets.\n\nPicnic: ₹%d\nNeighbour friendships and city reputation increased." % picnic_cost)
