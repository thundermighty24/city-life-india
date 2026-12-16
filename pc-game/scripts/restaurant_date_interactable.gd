extends Node3D

@export var npc_id: String = "asha_marina"
@export var character_name: String = "Asha"
@export var meal_cost: int = 220
@export var relationship_requirement: int = 35

var outing_cooldown: Timer

func _ready() -> void:
	add_to_group("story_interactable")
	_build_restaurant_scene()
	outing_cooldown = Timer.new()
	outing_cooldown.name = "RestaurantOutingCooldown"
	outing_cooldown.one_shot = true
	outing_cooldown.wait_time = 240.0
	add_child(outing_cooldown)

func _material(color: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.88
	return material

func _box(size: Vector3, at: Vector3, color: Color) -> void:
	var item := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = size
	item.mesh = mesh
	item.position = at
	item.material_override = _material(color)
	add_child(item)

func _build_restaurant_scene() -> void:
	# A small outdoor Kerala cafe table with a canopy, chairs and warm lighting.
	_box(Vector3(3.2, 0.16, 2.0), Vector3(0, 0.82, 0), Color(0.42, 0.27, 0.16))
	_box(Vector3(3.5, 0.14, 2.2), Vector3(0, 2.65, 0), Color(0.66, 0.24, 0.15))
	for x in [-1.55, 1.55]:
		for z in [-0.92, 0.92]:
			_box(Vector3(0.12, 2.5, 0.12), Vector3(x, 1.25, z), Color(0.28, 0.20, 0.14))
	for x in [-1.9, 1.9]:
		_box(Vector3(0.72, 0.12, 0.72), Vector3(x, 0.55, 0.0), Color(0.34, 0.22, 0.14))
		_box(Vector3(0.12, 0.55, 0.12), Vector3(x, 0.28, 0.0), Color(0.28, 0.18, 0.12))
	var plate := MeshInstance3D.new()
	var plate_mesh := CylinderMesh.new()
	plate_mesh.top_radius = 0.36
	plate_mesh.bottom_radius = 0.36
	plate_mesh.height = 0.06
	plate.mesh = plate_mesh
	plate.position = Vector3(0, 0.94, 0)
	plate.material_override = _material(Color(0.88, 0.84, 0.72))
	add_child(plate)
	var lamp := OmniLight3D.new()
	lamp.position = Vector3(0, 2.35, 0)
	lamp.light_color = Color(1.0, 0.68, 0.38)
	lamp.light_energy = 0.85
	lamp.omni_range = 6.0
	add_child(lamp)
	var sign := Label3D.new()
	sign.text = "FERRY VIEW CAFE\\nDINNER & GOOD COMPANY"
	sign.position = Vector3(0, 3.15, -1.15)
	sign.font_size = 22
	sign.outline_size = 6
	sign.modulate = Color(1.0, 0.91, 0.72)
	add_child(sign)

func interact() -> void:
	var player := get_tree().get_first_node_in_group("city_player")
	var progression := get_tree().get_first_node_in_group("world_progression")
	var hud := get_tree().get_first_node_in_group("game_hud")
	if not is_instance_valid(player) or not is_instance_valid(progression):
		return
	if outing_cooldown.time_left > 0.0:
		if is_instance_valid(hud):
			hud.call("show_message", "You have just enjoyed dinner together. Come back another time.")
		return
	var relationship := int(progression.call("get_npc_relationship", npc_id))
	if relationship < relationship_requirement:
		if is_instance_valid(hud):
			hud.call("show_dialogue", "Ferry View Cafe", "Build a closer friendship with %s before inviting her for dinner. Neighbour friendship: %d / %d." % [character_name, relationship, relationship_requirement])
		return
	var balance := int(player.get("cash_balance"))
	if balance < meal_cost:
		if is_instance_valid(hud):
			hud.call("show_message", "Dinner for two costs ₹%d. Your wallet has ₹%d." % [meal_cost, balance])
		return
	player.set("cash_balance", balance - meal_cost)
	if player.has_method("save_now"):
		player.call("save_now")
	var stamina := minf(100.0, float(player.get("sprint_stamina")) + 15.0)
	player.set("sprint_stamina", stamina)
	var updated_relationship := int(progression.call("remember_npc", npc_id, 15))
	progression.call("add_reputation", 8)
	outing_cooldown.start()
	if is_instance_valid(hud):
		hud.call("set_stamina", stamina, false)
		hud.call("show_dialogue", character_name, "This cafe has such a lovely atmosphere, Arjun. The food was wonderful, and I enjoyed hearing about your day.\\n\\nDinner outing: ₹%d\\nRelationship with %s: %d / 100" % [meal_cost, character_name, updated_relationship])
