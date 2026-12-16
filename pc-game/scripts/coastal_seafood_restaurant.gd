extends Node3D
class_name CoastalSeafoodRestaurant

@export var restaurant_name: String = "Anitha's Coastal Kitchen"
@export var serving_reward: int = 175
@export var cooldown_seconds: float = 5.0

var cooldown_remaining := 0.0

func _ready() -> void:
	add_to_group("story_interactable")
	_build_restaurant()

func _process(delta: float) -> void:
	cooldown_remaining = maxf(0.0, cooldown_remaining - delta)

func _mat(color: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.88
	return material

func _box(parent: Node3D, size: Vector3, at: Vector3, color: Color) -> void:
	var mesh := MeshInstance3D.new()
	var shape := BoxMesh.new()
	shape.size = size
	mesh.mesh = shape
	mesh.position = at
	mesh.material_override = _mat(color)
	parent.add_child(mesh)

func _build_restaurant() -> void:
	# Open-front coastal kitchen with tiled counter, cooking range, tables and seating.
	_box(self, Vector3(9.0, 0.22, 5.0), Vector3(0.0, 0.12, 0.0), Color(0.43, 0.3, 0.2))
	_box(self, Vector3(9.4, 0.2, 5.4), Vector3(0.0, 3.45, 0.0), Color(0.12, 0.34, 0.42))
	for x in [-4.2, 4.2]:
		for z in [-2.2, 2.2]:
			_box(self, Vector3(0.2, 3.3, 0.2), Vector3(x, 1.65, z), Color(0.28, 0.2, 0.14))
	_box(self, Vector3(4.8, 1.0, 1.0), Vector3(0.0, 0.72, -1.55), Color(0.36, 0.24, 0.16))
	_box(self, Vector3(5.0, 0.16, 1.15), Vector3(0.0, 1.3, -1.55), Color(0.78, 0.74, 0.64))
	_box(self, Vector3(1.2, 0.22, 0.9), Vector3(-1.35, 1.5, -1.55), Color(0.18, 0.2, 0.21))
	_box(self, Vector3(1.2, 0.22, 0.9), Vector3(1.35, 1.5, -1.55), Color(0.18, 0.2, 0.21))
	# Dining tables and benches.
	for table_x in [-2.7, 2.7]:
		_box(self, Vector3(1.8, 0.16, 1.2), Vector3(table_x, 1.05, 2.8), Color(0.52, 0.34, 0.2))
		_box(self, Vector3(0.14, 1.0, 0.14), Vector3(table_x, 0.5, 2.8), Color(0.28, 0.2, 0.14))
		for seat_x in [-0.8, 0.8]:
			_box(self, Vector3(0.65, 0.16, 0.65), Vector3(table_x + seat_x, 0.48, 3.8), Color(0.42, 0.29, 0.17))
	var sign := Label3D.new()
	sign.text = "ANITHA'S COASTAL KITCHEN\\nKERALA SEAFOOD · COOK & SERVE"
	sign.position = Vector3(0.0, 2.85, -2.72)
	sign.font_size = 24
	sign.outline_size = 7
	sign.modulate = Color(1.0, 0.94, 0.78)
	add_child(sign)

func interact() -> void:
	var hud := get_tree().get_first_node_in_group("game_hud")
	var player := get_tree().get_first_node_in_group("city_player")
	var inventory := get_tree().get_first_node_in_group("world_inventory")
	if not is_instance_valid(hud) or not is_instance_valid(player) or not is_instance_valid(inventory):
		return
	if cooldown_remaining > 0.0:
		hud.show_message("The kitchen is preparing the next table order. Please wait.")
		return
	var prepared_meals := int(inventory.call("get_quantity", "meal_fish_curry"))
	if prepared_meals > 0:
		if not bool(inventory.call("consume", "meal_fish_curry", 1)):
			return
		var balance := int(player.get("cash_balance")) + serving_reward
		player.set("cash_balance", balance)
		if player.has_method("save_now"):
			player.call("save_now")
		var progression := get_tree().get_first_node_in_group("world_progression")
		if is_instance_valid(progression):
			progression.call("add_reputation", 3)
			progression.call("remember_npc", "anitha_kadal_cafe", 2)
		cooldown_remaining = cooldown_seconds
		hud.show_dialogue(restaurant_name, "A customer enjoyed your Kerala seafood meal! You earned ₹%d. Wallet balance: ₹%d. Anitha appreciates your service." % [serving_reward, balance])
		return
	if not bool(inventory.call("craft_home_meal")):
		hud.show_dialogue(restaurant_name, "Today's special is Kerala fish curry with rice. Bring 1 fresh fish, 1 rice pack, 1 pack of Kerala curry spices and 1 coconut milk. Prepare the meal here, then interact again to serve a customer for ₹%d." % serving_reward)
		return
	hud.show_dialogue(restaurant_name, "Your Kerala fish curry meal is ready! Interact again to serve the waiting customer and collect ₹%d." % serving_reward)
