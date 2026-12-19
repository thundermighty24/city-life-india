extends Node3D
class_name HarbourFishAuction

@export var auction_name: String = "Harbour Fish Auction"
@export var catch_price: int = 85
@export var resale_price: int = 110
@export var cooldown_seconds: float = 2.0

var cooldown_remaining := 0.0

func _ready() -> void:
	add_to_group("story_interactable")
	_build_auction_stall()

func _process(delta: float) -> void:
	cooldown_remaining = maxf(0.0, cooldown_remaining - delta)

func _mat(color: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.86
	return material

func _box(parent: Node3D, size: Vector3, at: Vector3, color: Color) -> void:
	var mesh := MeshInstance3D.new()
	var shape := BoxMesh.new()
	shape.size = size
	mesh.mesh = shape
	mesh.position = at
	mesh.material_override = _mat(color)
	parent.add_child(mesh)

func _build_auction_stall() -> void:
	_box(self, Vector3(5.8, 0.22, 2.8), Vector3(0.0, 0.65, 0.0), Color(0.38, 0.25, 0.15))
	_box(self, Vector3(6.2, 0.16, 3.1), Vector3(0.0, 1.55, 0.0), Color(0.78, 0.72, 0.58))
	_box(self, Vector3(6.4, 0.2, 3.2), Vector3(0.0, 2.55, 0.0), Color(0.12, 0.34, 0.42))
	for x in [-2.8, 2.8]:
		_box(self, Vector3(0.14, 2.6, 0.14), Vector3(x, 1.3, 0.0), Color(0.24, 0.19, 0.14))
	for i in range(4):
		var fish := MeshInstance3D.new()
		var fish_mesh := SphereMesh.new()
		fish_mesh.radius = 0.24
		fish_mesh.height = 0.16
		fish.mesh = fish_mesh
		fish.scale = Vector3(1.6, 0.6, 0.8)
		fish.position = Vector3(-1.15 + float(i) * 0.72, 1.78, -0.2)
		fish.material_override = _mat([Color(0.58, 0.66, 0.66), Color(0.42, 0.54, 0.58)][i % 2])
		add_child(fish)
	_box(self, Vector3(0.9, 0.55, 0.9), Vector3(-2.1, 0.28, 1.7), Color(0.43, 0.29, 0.16))
	_box(self, Vector3(0.9, 0.55, 0.9), Vector3(-1.0, 0.28, 1.7), Color(0.43, 0.29, 0.16))
	var sign := Label3D.new()
	sign.text = "HARBOUR FISH AUCTION\\nBUY · SELL · SUPPORT LOCAL FISHERS"
	sign.position = Vector3(0.0, 3.05, -1.62)
	sign.font_size = 22
	sign.outline_size = 6
	sign.modulate = Color(1.0, 0.94, 0.78)
	add_child(sign)

func interact() -> void:
	var hud := get_tree().get_first_node_in_group("game_hud")
	var player := get_tree().get_first_node_in_group("city_player")
	var inventory := get_tree().get_first_node_in_group("world_inventory")
	if not is_instance_valid(hud) or not is_instance_valid(player) or not is_instance_valid(inventory):
		return
	if cooldown_remaining > 0.0:
		hud.show_message("The auctioneer is weighing the next catch. Please wait.")
		return
	var stock := int(inventory.call("get_quantity", "ingredient_fish"))
	if stock > 0:
		if not bool(inventory.call("consume", "ingredient_fish", 1)):
			return
		var balance := int(player.get("cash_balance")) + resale_price
		player.set("cash_balance", balance)
		if player.has_method("save_now"):
			player.call("save_now")
		var progression := get_tree().get_first_node_in_group("world_progression")
		if is_instance_valid(progression):
			progression.call("add_reputation", 2)
			progression.call("remember_npc", "suresh_fish_seller", 1)
		cooldown_remaining = cooldown_seconds
		hud.show_dialogue(auction_name, "Your fresh catch sold to the market for ₹%d. The local fish sellers thank you. Wallet: ₹%d." % [resale_price, balance])
		return
	if bool(inventory.call("purchase", "ingredient_fish", 1)):
		cooldown_remaining = cooldown_seconds
		hud.show_dialogue(auction_name, "You bought one fresh catch for ₹%d. Bring it back here to sell to the market for ₹%d." % [catch_price, resale_price])
