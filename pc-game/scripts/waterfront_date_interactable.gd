extends Node3D

@export var npc_id: String = "asha_marina"
@export var character_name: String = "Asha"
@export var date_cost: int = 150
@export var relationship_requirement: int = 25

var date_cooldown: Timer

func _ready() -> void:
	add_to_group("story_interactable")
	_build_waterfront_date_spot()
	date_cooldown = Timer.new()
	date_cooldown.name = "DateCooldown"
	date_cooldown.one_shot = true
	date_cooldown.wait_time = 180.0
	add_child(date_cooldown)

func _material(color: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.86
	return material

func _box(size: Vector3, at: Vector3, color: Color) -> void:
	var item := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = size
	item.mesh = mesh
	item.position = at
	item.material_override = _material(color)
	add_child(item)

func _build_waterfront_date_spot() -> void:
	_box(Vector3(4.8, 0.18, 1.5), Vector3(0, 0.12, 0), Color(0.38, 0.24, 0.15))
	_box(Vector3(4.8, 0.16, 0.22), Vector3(0, 0.72, -0.58), Color(0.45, 0.29, 0.18))
	for side in [-1.8, 1.8]:
		_box(Vector3(0.18, 0.68, 0.18), Vector3(side, 0.43, 0), Color(0.28, 0.19, 0.13))
		var lamp := OmniLight3D.new()
		lamp.position = Vector3(side, 2.0, -0.2)
		lamp.light_color = Color(1.0, 0.68, 0.36)
		lamp.light_energy = 0.7
		lamp.omni_range = 5.0
		add_child(lamp)
		var lantern := MeshInstance3D.new()
		var sphere := SphereMesh.new()
		sphere.radius = 0.16
		sphere.height = 0.32
		lantern.mesh = sphere
		lantern.position = Vector3(side, 2.0, -0.2)
		lantern.material_override = _material(Color(1.0, 0.72, 0.34))
		add_child(lantern)
	var sign := Label3D.new()
	sign.text = "MARINA WATERFRONT\\nA QUIET PLACE TO TALK"
	sign.position = Vector3(0, 2.4, -1.0)
	sign.font_size = 22
	sign.outline_size = 6
	sign.modulate = Color(1.0, 0.91, 0.72)
	add_child(sign)

func interact() -> void:
	var hud := get_tree().get_first_node_in_group("game_hud")
	var player := get_tree().get_first_node_in_group("city_player")
	var progression := get_tree().get_first_node_in_group("world_progression")
	if not is_instance_valid(player) or not is_instance_valid(progression):
		if is_instance_valid(hud):
			hud.call("show_message", "The waterfront is quiet right now. Please try again shortly.")
		return
	if date_cooldown.time_left > 0.0:
		if is_instance_valid(hud):
			hud.call("show_message", "You have already spent some quality time together. Come back a little later.")
		return
	var relationship := int(progression.call("get_npc_relationship", npc_id))
	if relationship < relationship_requirement:
		if is_instance_valid(hud):
			hud.call("show_dialogue", "A quiet invitation", "You and %s should get to know each other better first. Neighbour friendship needed: %d / %d." % [character_name, relationship, relationship_requirement])
		return
	var balance := int(player.get("cash_balance"))
	if balance < date_cost:
		if is_instance_valid(hud):
			hud.call("show_message", "A waterfront tea date costs ₹%d. You have ₹%d." % [date_cost, balance])
		return
	player.set("cash_balance", balance - date_cost)
	if player.has_method("save_now"):
		player.call("save_now")
	var updated_relationship := int(progression.call("remember_npc", npc_id, 12))
	progression.call("add_reputation", 5)
	date_cooldown.start()
	if is_instance_valid(hud):
		hud.call("show_dialogue", character_name, "The sea is beautiful this evening, Arjun. Thank you for taking the time to sit and talk.\\n\\nWaterfront date: ₹%d\\nRelationship with %s: %d / 100" % [date_cost, character_name, updated_relationship])
