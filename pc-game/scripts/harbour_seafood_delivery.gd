extends Node3D
class_name HarbourSeafoodDelivery

@export var delivery_name: String = "Harbour Seafood Supply Depot"
@export var required_fish: int = 3
@export var delivery_reward: int = 390
@export var cooldown_seconds: float = 25.0

var cooldown_remaining := 0.0

func _ready() -> void:
	add_to_group("story_interactable")
	_build_depot()

func _process(delta: float) -> void:
	cooldown_remaining = maxf(0.0, cooldown_remaining - delta)

func _mat(color: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.9
	return material

func _box(parent: Node3D, size: Vector3, at: Vector3, color: Color) -> void:
	var mesh := MeshInstance3D.new()
	var shape := BoxMesh.new()
	shape.size = size
	mesh.mesh = shape
	mesh.position = at
	mesh.material_override = _mat(color)
	parent.add_child(mesh)

func _build_depot() -> void:
	_box(self, Vector3(5.8, 0.22, 3.2), Vector3(0.0, 0.12, 0.0), Color(0.38, 0.26, 0.16))
	_box(self, Vector3(6.2, 0.18, 3.5), Vector3(0.0, 1.75, 0.0), Color(0.12, 0.34, 0.42))
	for x in [-2.7, 2.7]:
		_box(self, Vector3(0.16, 2.8, 0.16), Vector3(x, 1.35, 0.0), Color(0.25, 0.19, 0.14))
	for crate_index in range(3):
		var x := -1.75 + float(crate_index) * 1.75
		_box(self, Vector3(1.25, 0.75, 1.15), Vector3(x, 0.62, 1.0), Color(0.48, 0.32, 0.18))
		_box(self, Vector3(1.3, 0.12, 1.2), Vector3(x, 1.05, 1.0), Color(0.72, 0.78, 0.73))
	var sign := Label3D.new()
	sign.text = "HARBOUR SEAFOOD SUPPLY\\nBULK ORDERS · LOCAL DELIVERY"
	sign.position = Vector3(0.0, 2.35, -1.72)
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
		hud.show_message("The next seafood order is being prepared. Try again in %d seconds." % ceili(cooldown_remaining))
		return
	var fish_owned := int(inventory.call("get_quantity", "ingredient_fish"))
	if fish_owned < required_fish:
		hud.show_dialogue(delivery_name, "A local restaurant needs %d fresh fish for its next seafood order. You have %d. Catch more at the Marina Fishing Jetty or buy fresh fish at the market." % [required_fish, fish_owned])
		return
	if not bool(inventory.call("consume", "ingredient_fish", required_fish)):
		hud.show_message("The seafood order could not be packed. Please check your inventory.")
		return
	var balance := int(player.get("cash_balance")) + delivery_reward
	player.set("cash_balance", balance)
	if player.has_method("save_now"):
		player.call("save_now")
	var progression := get_tree().get_first_node_in_group("world_progression")
	if is_instance_valid(progression):
		progression.call("add_reputation", 4)
		progression.call("remember_npc", "suresh_fish_seller", 1)
		progression.call("remember_npc", "anitha_kadal_cafe", 2)
	cooldown_remaining = cooldown_seconds
	hud.show_dialogue(delivery_name, "Seafood order delivered to Anitha's Kadal Cafe! You supplied %d fresh fish and earned ₹%d. Wallet balance: ₹%d. The local traders appreciate reliable deliveries." % [required_fish, delivery_reward, balance])
